#!/usr/bin/env bash
#
# bootstrap.sh - clone/update this dotfiles repository and run install.sh
#
# Use this after a fresh Arch Linux installation, logged in as your normal user
# (not root, and not inside arch-chroot).
#
# Usage:
#   ./bootstrap.sh [install.sh options]
#
# Or remotely:
#   curl -fsSL https://raw.githubusercontent.com/Devkun-1/dot/main/bootstrap.sh | bash
#
set -euo pipefail

REPO_URL="${DOTS_REPO:-https://github.com/Devkun-1/dot.git}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || true)"

# When run from inside the repo, use that checkout. Otherwise use ~/.dots.
if [[ -n $SCRIPT_DIR && -f "$SCRIPT_DIR/install.sh" && -d "$SCRIPT_DIR/.git" ]]; then
	DOTS_DIR="${DOTS_DIR:-$SCRIPT_DIR}"
else
	DOTS_DIR="${DOTS_DIR:-$HOME/.dots}"
fi

warn() { printf 'warn %s\n' "$*" >&2; }
die() {
	printf 'error %s\n' "$*" >&2
	exit 1
}

[[ $EUID -ne 0 ]] || die "Do not run this as root. Run it as your normal user after the first boot."
[[ -f /etc/arch-release ]] || die "This bootstrap is for Arch Linux."

if ! command -v git >/dev/null; then
	if command -v sudo >/dev/null; then
		echo "==> Installing git..."
		sudo pacman -S --needed --noconfirm git
	else
		die "git and sudo are missing. Run: su -c 'pacman -S --needed git sudo'"
	fi
fi

if [[ -d $DOTS_DIR/.git ]]; then
	echo "==> Using existing checkout: $DOTS_DIR"
	if [[ -z "$(git -C "$DOTS_DIR" status --porcelain)" ]]; then
		git -C "$DOTS_DIR" pull --ff-only || warn "Could not update the repository, using the local checkout."
	else
		warn "Local changes found in $DOTS_DIR, skipping git pull."
	fi
elif [[ -e $DOTS_DIR ]]; then
	die "$DOTS_DIR already exists but is not a git repository."
else
	echo "==> Cloning dotfiles into $DOTS_DIR..."
	git clone "$REPO_URL" "$DOTS_DIR"
fi

# Hand over to the main installer, passing through any options.
exec "$DOTS_DIR/install.sh" "$@"

