# Arch Linux Dot Files Setup

## สำหหรับผมนะครับ

### BTW T_T

## เครื่องมือที่ใช้ใน dotfiles นี้

| หมวด                | เครื่องมือ                                  | ไฟล์ config                           |
| ------------------- | ---------------------------------------- | ------------------------------------ |
| OS                  | Arch Linux                               | -                                    |
| Display server      | Wayland                                  | -                                    |
| Window manager (WM) | **dwl**                                  | `.config/dwl/config.h`               |
| Terminal            | Alacritty                                | `.config/alacritty/alacritty.toml`   |
| Shell               | Zsh                                      | `~/.zshrc                            |
| Multiplexer         | tmux                                     | `.config/tmux/tmux.conf`             |
| Editor              | Neovim (vim.pack)                        | `.config/nvim/`                      |
| App launcher        | wmenu (`wmenu-run`)                      |                                      |
| Notifications       | dunst                                    | `.config/dunst/dunstrc`              |
| Wallpaper           | swaybg                                   |                                      |
| Screenshot          | grim + slurp + wl-clipboard              |                                      |
| Screen lock         | swaylock                                 |                                      |
| Audio               | PipeWire + WirePlumber (`wpctl`)         |                                      |
| Brightness          | brightnessctl                            |                                      |
| Media keys          | playerctl                                |                                      |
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

5. หลังติดตั้งให้ reboot หรือ logout/login ใหม่ แล้วสั่ง `dwl` เพื่อเข้า desktop
6. เปิด `nvim` หนึ่งครั้งเพื่อให้ติดตั้ง plugin ให้เสร็จ

สคริปต์จะทำให้ทั้งหมดนี้:

- ติดตั้งแพ็กเกจ pacman (desktop, Wayland, เสียง, ฟอนต์, dev tools)
- ติดตั้ง `dwl` และแพ็กเกจ Wayland จาก pacman
- ติดตั้ง `yay` ถ้ายังไม่มี แล้วติดตั้งแพ็กเกจ AUR (`vesktop-bin`, `brave-bin`)
- ติดตั้ง Flatpak (`io.mrarm.mcpelauncher`) และเพิ่ม remote `flathub`
- เปิดใช้งาน PipeWire และ Bluetooth
- symlink ไฟล์ใน `.config/` ไปที่ `~/.config/` (ไฟล์เดิมจะถูกย้ายไป `~/.dots-backup-<วันที่>`)
- ให้สิทธิ์ executable กับสคริปต์ของ dwl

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

- `dwl` อยู่ใน official repo จึงติดตั้งผ่าน pacman ไม่ต้องใช้ AUR
- เปลี่ยน path wallpaper ใน `.config/dwl/config.kdl` ให้ตรงกับเครื่องใหม่ (ค่าเริ่มต้นชี้ไปที่ `~/Pictures/Wallpapers/cozy-rainy-night-desk-by-the-window-er-1366x768.jpg`)
- ถ้าใช้ GRUB หลังลง `linux-zen` ควรสั่ง `sudo grub-mkconfig -o /boot/grub/grub.cfg`


