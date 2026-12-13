# การเซ็ตระบบของ Arch linux
### OKKKKKKKK 

# หลังลง Arch ใหม่ (รันหลัง first boot ด้วย user ปกติ ไม่ใช่ใน arch-chroot)
```bash
sudo pacman -S --needed git
git clone https://github.com/Devkun-1/dot.git ~/.dots
cd ~/.dots
./install.sh
```
หรือใช้ bootstrap ให้ clone/update แล้วติดตั้งต่อ:
```bash
curl -fsSL https://raw.githubusercontent.com/Devkun-1/dot/main/bootstrap.sh | bash
```

# การเปิดใช้งานระบบเสียง
```bash
 systemctl --user enable --now pipewire pipewire-pulse wireplumber
```
# แก้การแชร์หน้าจอใน discord 
```bash
 systemctl --user status xdg-desktop-portal xdg-desktop-portal-wlr

```

