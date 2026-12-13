#!/usr/bin/env bash
#
# install.sh - Arch Linux dotfiles installer
#
# Installs packages, AUR packages, Flatpak apps, enables user services and
# symlinks the dotfiles in this repository into $HOME.
#
# Usage:
#   ./install.sh                 # install everything and link configs
#   ./install.sh --link-only     # only create the symlinks
#   ./install.sh --packages-only # only install packages/services
#   ./install.sh --help
#
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dots-backup-$(date +%Y%m%d-%H%M%S)"

# ---------------------------------------------------------------------------
# Packages
# ---------------------------------------------------------------------------

# Base system, CLI tools, desktop, audio, fonts and development tools.
PACMAN_PACKAGES=(
	# core / build
	base base-devel sudo git curl wget unzip
	# shell / terminal / editors
	zsh tmux vim neovim alacritty tree-sitter-cli
	# CLI tools
	fzf fd ripgrep htop tree lazygit yazi ffmpegthumbnailer vifm
	# media
	mpv yt-dlp
	# file manager
	thunar thunar-archive-plugin thunar-volman tumbler gvfs xarchiver
	# audio
	pipewire pipewire-alsa pipewire-jack pipewire-pulse wireplumber gst-plugin-pipewire
	# wayland / desktop
	polkit xdg-desktop-portal xdg-desktop-portal-gtk xdg-desktop-portal-wlr
	xdg-utils xorg-xwayland swaybg grim slurp wf-recorder wmenu
	dunst brightnessctl playerctl wl-clipboard xclip
	# hardware / system
	bluez bluez-utils cups cups-pk-helper system-config-printer usbutils
	iwd ufw zram-generator efibootmgr grub intel-ucode linux-firmware linux-zen
	# development
	arduino-cli bun cmake make nodejs npm rust
	# applications
	discord flatpak
	# fonts
	adobe-source-code-pro-fonts noto-fonts noto-fonts-cjk noto-fonts-emoji
	otf-font-awesome ttf-dejavu ttf-droid ttf-fantasque-nerd ttf-fira-code
	ttf-jetbrains-mono ttf-jetbrains-mono-nerd ttf-liberation ttf-martian-mono-nerd
)

# Optional X11 session in addition to Wayland.
X11_PACKAGES=(
	dmenu i3-wm i3lock i3status xorg-server xorg-xinit
)

# Packages that are only available in the AUR.
AUR_PACKAGES=(
	swayfx
	vesktop-bin
	brave-bin
)

# Flatpak applications.
FLATPAK_APPS=(
	io.mrarm.mcpelauncher
)

# ---------------------------------------------------------------------------
# Options
# ---------------------------------------------------------------------------

DO_PACKAGES=1
DO_LINK=1
DO_AUR=1
DO_FLATPAK=1
DO_SERVICES=1
DO_UPDATE=1
WITH_X11=0
SYNC_NVIM=0
FORCE=0

AUR_HELPER=""
TMP_DIRS=()

usage() {
	cat <<'EOF'
Arch Linux dotfiles installer

Usage: ./install.sh [options]

Options:
  --packages-only   Install packages/services, do not link dotfiles
  --link-only       Only link dotfiles, do not install packages
  --no-aur          Skip AUR packages (swayfx, vesktop-bin, brave-bin)
  --no-flatpak      Skip Flatpak installation
  --no-update       Do not run a full system upgrade (pacman -Syu)
  --with-x11        Also install the optional X11 packages
  --sync-nvim       Run Neovim headless after install to fetch plugins
  --force           Continue on a non-Arch system (not recommended)
  -h, --help        Show this help

Examples:
  ./install.sh
  ./install.sh --no-update
  ./install.sh --link-only
EOF
}

while (($#)); do
	case "$1" in
		--packages-only) DO_LINK=0 ;;
		--link-only)
			DO_PACKAGES=0
			DO_AUR=0
			DO_FLATPAK=0
			DO_SERVICES=0
			SYNC_NVIM=0
			;;
		--no-aur) DO_AUR=0 ;;
		--no-flatpak) DO_FLATPAK=0 ;;
		--no-update) DO_UPDATE=0 ;;
		--with-x11) WITH_X11=1 ;;
		--sync-nvim) SYNC_NVIM=1 ;;
		--force) FORCE=1 ;;
		-h | --help)
			usage
			exit 0
			;;
		*)
			printf 'Unknown option: %s\n\n' "$1" >&2
			usage >&2
			exit 1
			;;
	esac
	shift
done

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------

if [[ -t 1 ]]; then
	C_RESET=$'\033[0m'
	C_BLUE=$'\033[1;34m'
	C_GREEN=$'\033[1;32m'
	C_YELLOW=$'\033[1;33m'
	C_RED=$'\033[1;31m'
else
	C_RESET="" C_BLUE="" C_GREEN="" C_YELLOW="" C_RED=""
fi

log() { printf '%b==>%b %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok() { printf '%b  ok%b %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '%b warn%b %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
die() {
	printf '%berror%b %s\n' "$C_RED" "$C_RESET" "$*" >&2
	exit 1
}

cleanup() {
	local dir
	for dir in "${TMP_DIRS[@]}"; do
		rm -rf -- "$dir"
	done
}
trap cleanup EXIT

# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------

check_environment() {
	[[ $EUID -ne 0 ]] || die "Do not run this script as root. Run it as your normal user (makepkg refuses to run as root)."

	if [[ ! -f /etc/arch-release && $FORCE -eq 0 ]]; then
		die "This script is made for Arch Linux. Use --force to try anyway."
	fi

	if ((DO_PACKAGES)); then
		command -v pacman >/dev/null || die "pacman not found."
		command -v sudo >/dev/null || die "sudo not found. Install it first: pacman -S sudo"
		sudo -v || die "sudo authentication failed."
	fi

	mkdir -p "$HOME/.config"
}

# ---------------------------------------------------------------------------
# Package installation
# ---------------------------------------------------------------------------

install_pacman_packages() {
	local packages=("${PACMAN_PACKAGES[@]}")
	local args=(-S --needed --noconfirm)

	if ((WITH_X11)); then
		packages+=("${X11_PACKAGES[@]}")
	fi

	if ((DO_UPDATE)); then
		args=(-Syu --needed --noconfirm)
		log "Updating the system and installing pacman packages..."
	else
		log "Installing pacman packages (without a full upgrade)..."
	fi

	sudo pacman "${args[@]}" "${packages[@]}" || die "pacman failed. Fix the error above and re-run the script."

	# Refresh the font cache so newly installed fonts are picked up.
	if command -v fc-cache >/dev/null; then
		fc-cache -f >/dev/null 2>&1 || true
	fi
	ok "pacman packages installed"
}

ensure_aur_helper() {
	if command -v yay >/dev/null; then
		AUR_HELPER="yay"
		return
	fi
	if command -v paru >/dev/null; then
		AUR_HELPER="paru"
		return
	fi

	log "Installing yay (AUR helper)..."
	command -v makepkg >/dev/null || die "makepkg not found. Install base-devel first."

	local tmp
	tmp="$(mktemp -d)"
	TMP_DIRS+=("$tmp")

	git clone --depth 1 https://aur.archlinux.org/yay.git "$tmp/yay" ||
		die "Could not clone the yay repository."

	(cd -- "$tmp/yay" && makepkg -si --noconfirm) ||
		die "Building yay failed."

	command -v yay >/dev/null || die "yay was not installed correctly."
	AUR_HELPER="yay"
	ok "yay installed"
}

install_aur_packages() {
	ensure_aur_helper
	log "Installing AUR packages with $AUR_HELPER..."
	warn "swayfx conflicts with sway; $AUR_HELPER may ask to replace it."
	"$AUR_HELPER" -S --needed --noconfirm "${AUR_PACKAGES[@]}" ||
		die "AUR installation failed. Check the output above."
	ok "AUR packages installed"
}

install_flatpak_apps() {
	command -v flatpak >/dev/null || {
		warn "flatpak not installed, skipping Flatpak apps."
		return
	}

	log "Installing Flatpak applications..."
	flatpak remote-add --if-not-exists --user flathub \
		https://flathub.org/repo/flathub.flatpakrepo ||
		warn "Could not add the flathub remote."

	flatpak install --user -y flathub "${FLATPAK_APPS[@]}" ||
		warn "Some Flatpak applications could not be installed."

	ok "Flatpak applications processed"
}

enable_services() {
	log "Enabling services..."

	if systemctl --user list-unit-files pipewire.service >/dev/null 2>&1; then
		systemctl --user enable --now pipewire pipewire-pulse wireplumber ||
			warn "Could not enable the PipeWire user services (are you in a user session?)."
		ok "PipeWire user services enabled"
	else
		warn "PipeWire user services not found, skipping."
	fi

	if systemctl list-unit-files bluetooth.service >/dev/null 2>&1; then
		sudo systemctl enable --now bluetooth.service ||
			warn "Could not enable bluetooth.service."
		ok "Bluetooth service enabled"
	fi
}

# ---------------------------------------------------------------------------
# Dotfile linking
# ---------------------------------------------------------------------------

link_one() {
	local src="$1" dst="$2" rel

	if [[ -L $dst ]] && [[ "$(readlink -f -- "$dst")" == "$(readlink -f -- "$src")" ]]; then
		ok "already linked: $dst"
		return
	fi

	if [[ -e $dst || -L $dst ]]; then
		rel="${dst#"$HOME"/}"
		mkdir -p -- "$BACKUP_DIR/$(dirname -- "$rel")"
		mv -- "$dst" "$BACKUP_DIR/$rel"
		warn "backed up: $dst -> $BACKUP_DIR/$rel"
	fi

	ln -s -- "$src" "$dst"
	ok "linked: $dst -> $src"
}

link_dotfiles() {
	local src name

	log "Linking dotfiles into $HOME..."

	mkdir -p "$HOME/.config"

	shopt -s nullglob
	for src in "$DOTFILES_DIR"/.config/*; do
		link_one "$src" "$HOME/.config/$(basename -- "$src")"
	done

	# Also link top-level dotfiles (.zshrc, .gitconfig, ...) if they are added later.
	for src in "$DOTFILES_DIR"/.[!.]*; do
		name="$(basename -- "$src")"
		[[ $name == .git* || $name == .config ]] && continue
		[[ -f $src ]] || continue
		link_one "$src" "$HOME/$name"
	done
	shopt -u nullglob

	# Scripts must be executable to work from Sway shortcuts.
	find "$DOTFILES_DIR/.config" -type f -name '*.sh' -exec chmod +x {} +

	# Directories used by the Sway scripts.
	mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers"

	ok "dotfiles linked"
}

# ---------------------------------------------------------------------------
# Neovim
# ---------------------------------------------------------------------------

sync_nvim() {
	command -v nvim >/dev/null || {
		warn "nvim not found, skipping plugin sync."
		return
	}

	log "Fetching Neovim plugins (this can take a while)..."
	if timeout 300 nvim --headless "+qa" </dev/null; then
		ok "Neovim plugins synced"
	else
		warn "Neovim plugin sync did not finish. Open nvim once to continue."
	fi
}

post_install_notes() {
	local wallpaper="$HOME/Pictures/Wallpapers/cozy-rainy-night-desk-by-the-window-er-1366x768.jpg"

	if ((DO_PACKAGES)) && ! command -v sway >/dev/null 2>&1; then
		warn "No Wayland compositor found. Install swayfx (AUR) or sway before starting the desktop."
	fi

	if ((DO_LINK)) && [[ ! -f $wallpaper ]]; then
		warn "Wallpaper not found: $wallpaper"
		warn "Edit the 'output * bg ...' line in ~/.config/sway/config."
	fi

	if [[ -f /boot/grub/grub.cfg ]] && command -v grub-mkconfig >/dev/null 2>&1; then
		warn "Regenerate the GRUB menu so the new linux-zen entry appears:"
		warn "  sudo grub-mkconfig -o /boot/grub/grub.cfg"
	fi
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main() {
	check_environment

	if ((DO_PACKAGES)); then
		install_pacman_packages
		if ((DO_AUR)); then
			install_aur_packages
		fi
		if ((DO_FLATPAK)); then
			install_flatpak_apps
		fi
		if ((DO_SERVICES)); then
			enable_services
		fi
	fi

	if ((DO_LINK)); then
		link_dotfiles
	fi

	if ((SYNC_NVIM)); then
		sync_nvim
	fi

	post_install_notes

	echo
	log "Done."
	echo "  Log out and back in (or reboot) before starting Sway."
	echo "  Start Sway with: sway"
	echo "  Open nvim once to finish installing plugins."
	if [[ -d $BACKUP_DIR ]]; then
		echo "  Your previous configs were backed up to: $BACKUP_DIR"
	fi
}

main "$@"
