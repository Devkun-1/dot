# Arch Linux Dot Files Setup

## สำหหรับผมนะครับ

### BTW T_T

## เครื่องมือที่ใช้ใน dotfiles นี้

| หมวด                | เครื่องมือ                                  | ไฟล์ config                           |
| ------------------- | ---------------------------------------- | ------------------------------------ |
| OS                  | Arch Linux                               | -                                    |
| Display server      | Wayland                                  | -                                    |
| Window manager (WM) | **niri**                                 | `.config/niri/config.kdl`            |
| Terminal            | Alacritty                                | `.config/alacritty/alacritty.toml`   |
| Shell               | Zsh                                      | -                                    |
| Multiplexer         | tmux                                     | `.config/tmux/tmux.conf`             |
| Editor              | Neovim (vim.pack)                        | `.config/nvim/`                      |
| App launcher        | wmenu (`wmenu-run`)                      | `.config/niri/configs/binds.kdl`     |
| Notifications       | dunst                                    | `.config/dunst/dunstrc`              |
| Wallpaper           | swaybg                                   | `.config/niri/config.kdl`            |
| Screenshot          | grim + slurp + wl-clipboard              | `.config/niri/scripts/screenshot.sh` |
| Screen lock         | swaylock                                 | `.config/niri/configs/binds.kdl`     |
| Audio               | PipeWire + WirePlumber (`wpctl`)         | `.config/niri/scripts/volume.sh`     |
| Brightness          | brightnessctl                            | `.config/niri/scripts/brightness.sh` |
| Media keys          | playerctl                                | `.config/niri/configs/binds.kdl`     |
| File manager        | Thunar (GUI), yazi / vifm (CLI)          | -                                    |
| Font                | MartianMono Nerd Font + Noto fonts       | `.config/alacritty/alacritty.toml`   |
| Package manager     | pacman, yay (AUR), Flatpak               | -                                    |
| Dotfiles            | symlink เข้า `~/.config` ด้วย `install.sh` | -                                    |

# ติดตั้งอัตโนมัติ (แนะนำ)

## ขั้นตอนตอนลง Arch ใหม่

1. ลง Arch Linux ให้เสร็จก่อน (ใช้ `archinstall` หรือ manual ก็ได้) และสร้าง user ปกติ
2. ตรวจว่ามี `sudo` และเชื่อมต่ออินเทอร์เน็ตได้แล้ว
3. **login เป็น user ปกติ** แล้วรันสคริปต์ — ห้ามรันเป็น root และห้ามรันใน `arch-chroot`
   เพราะ `makepkg`/`yay` ไม่ยอมรันเป็น root และ symlink จะไปลงที่ `/root` แทน
4. ติดตั้ง `git` ถ้ายังไม่มี แล้ว clone + รัน:

```bash
sudo pacman -S --needed git
git clone https://github.com/Devkun-1/dot.git ~/.dots
cd ~/.dots
./install.sh
```

หรือใช้ `bootstrap.sh` ให้ clone/update แล้วเรียก `install.sh` ต่อให้ในคำสั่งเดียว
(ต้องมี `git` และ `curl` ก่อน):

```bash
curl -fsSL https://raw.githubusercontent.com/Devkun-1/dot/main/bootstrap.sh | bash
```

5. หลังติดตั้งให้ reboot หรือ logout/login ใหม่ แล้วสั่ง `niri` เพื่อเข้า desktop
6. เปิด `nvim` หนึ่งครั้งเพื่อให้ติดตั้ง plugin ให้เสร็จ

สคริปต์จะทำให้ทั้งหมดนี้:

- ติดตั้งแพ็กเกจ pacman (desktop, Wayland, เสียง, ฟอนต์, dev tools)
- ติดตั้ง `niri` และแพ็กเกจ Wayland จาก pacman
- ติดตั้ง `yay` ถ้ายังไม่มี แล้วติดตั้งแพ็กเกจ AUR (`vesktop-bin`, `brave-bin`)
- ติดตั้ง Flatpak (`io.mrarm.mcpelauncher`) และเพิ่ม remote `flathub`
- เปิดใช้งาน PipeWire และ Bluetooth
- symlink ไฟล์ใน `.config/` ไปที่ `~/.config/` (ไฟล์เดิมจะถูกย้ายไป `~/.dots-backup-<วันที่>`)
- ให้สิทธิ์ executable กับสคริปต์ของ niri

ตัวเลือกที่ใช้ได้:

```bash
./install.sh --help          # ดูตัวเลือกทั้งหมด
./install.sh --no-update     # ไม่ต้องอัปเดตระบบทั้งเครื่อง (pacman -Syu)
./install.sh --link-only     # แค่ symlink dotfiles
./install.sh --packages-only # แค่ติดตั้งแพ็กเกจ
./install.sh --with-x11      # ติดตั้งแพ็กเกจ X11 เพิ่มด้วย
./install.sh --sync-nvim     # ให้ nvim ดึง plugin หลังติดตั้ง
```

หมายเหตุ:

- `niri` อยู่ใน official repo จึงติดตั้งผ่าน pacman ไม่ต้องใช้ AUR
- เปลี่ยน path wallpaper ใน `.config/niri/config.kdl` ให้ตรงกับเครื่องใหม่ (ค่าเริ่มต้นชี้ไปที่ `~/Pictures/Wallpapers/cozy-rainy-night-desk-by-the-window-er-1366x768.jpg`)
- ถ้าใช้ GRUB หลังลง `linux-zen` ควรสั่ง `sudo grub-mkconfig -o /boot/grub/grub.cfg`

# 1 Install Packages ติดตั้งแพคเกจพื้นฐานสำหรับระบบ สำหรับกู

```bash
 sudo pacman -S adobe-source-code-pro-fonts alacritty arduino-cli base base-devel bluez bluez-utils brightnessctl bun cmake cups cups-pk-helper discord dunst efibootmgr fd ffmpegthumbnailer flatpak fzf git grub gst-plugin-pipewire gvfs htop intel-ucode iwd lazygit libpulse linux-firmware linux-zen mpv neovim nodejs noto-fonts noto-fonts-cjk noto-fonts-emoji npm otf-font-awesome pipewire pipewire-alsa pipewire-jack pipewire-pulse rust sudo system-config-printer thunar thunar-archive-plugin thunar-volman tmux tree-sitter-cli ttf-dejavu ttf-droid ttf-fantasque-nerd ttf-fira-code ttf-jetbrains-mono ttf-jetbrains-mono-nerd ttf-liberation tumbler ufw unzip usbutils vifm vim wireplumber xarchiver xdg-desktop-portal-gtk yazi yt-dlp zram-generator zsh
```

# Example เพื่มเติมสำหรับ Display Server

### Install Wayland Packages

```bash
 sudo pacman -S niri swaybg swaylock grim slurp wf-recorder wmenu xdg-desktop-portal-wlr xorg-xwayland
```

### Install X11 Packages

```bash
 sudo pacman -S dmenu i3-wm i3lock i3status xorg-server xorg-xinit
```

# ติดตั้ง yay Install yay

```bash
 git clone https://aur.archlinux.org/yay.git
 cd yay
 makepkg -si
```

## ติดตั้งแพคเกจ ที่ต้องติดตั้งผ่าน yay

```bash
 yay -S  vesktop-bin brave-bin
```

## เพิ่มเติมติดตั้งเกม minecraft bedrock

```bash
 flatpak install flathub
 io.mrarm.mcpelauncher
```

# คำสั่งในการเปิดใช้งานระบบ

## เสียง
