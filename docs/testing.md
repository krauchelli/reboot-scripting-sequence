# Panduan uji manual

Script mengubah boot state, jadi uji dilakukan manual di mesin nyata. Catat hasilnya di
[verification.md](./verification.md). Pada mesin referensi, Windows berada di depan ubuntu pada `BootOrder`, sehingga
uji Linux -> Windows saja tidak membedakan BootNext dari default (lihat catatan diskriminatif di bawah).

## Linux -> Windows (`linux/reboot-to-windows.sh`)

```bash
git switch main && git pull
efibootmgr > ~/efi-before.txt                        # kondisi awal (di home, /tmp bisa terhapus)
linux/reboot-to-windows.sh --dry-run                 # hanya cetak
linux/reboot-to-windows.sh                           # jawab N: tidak boleh ada perubahan
efibootmgr | diff - ~/efi-before.txt && echo "TIDAK BERUBAH"
linux/reboot-to-windows.sh                           # jawab y: reboot ke Windows
```

Setelah di Windows: Restart biasa dari Start Menu. Kembali ke Linux lewat menu boot firmware, lalu:

```bash
efibootmgr | diff - ~/efi-before.txt   # hanya BootCurrent yang boleh beda
```

Uji diskriminatif (opsional, mengubah `BootOrder` sementara; kembalikan sesudahnya):

```bash
sudo efibootmgr -o 0000,0004,2001,2002,2003   # ubuntu dulu
# jalankan uji di atas; boot ke Windows hanya bisa karena BootNext
sudo efibootmgr -o 0004,0000,2001,2002,2003   # kembalikan
```

Uji tulis-hapus tanpa reboot (sudah lolos 2026-12-01): `sudo efibootmgr -n 0004`, cek `BootNext`, `sudo efibootmgr -N`.

## Windows -> Linux (`windows/reboot-to-linux.ps1`)

PowerShell sebagai Administrator. Selalu jalankan dry-run dulu; dry-run hanya membaca `bcdedit /enum firmware` dan
tidak mengubah apa pun. Script butuh Administrator, termasuk untuk dry-run.

```powershell
cd C:\reboot-scripting-sequence
bcdedit /enum firmware /v > $env:USERPROFILE\bcd-firmware-before.txt
powershell -NoProfile -ExecutionPolicy Bypass -File windows\reboot-to-linux.ps1 -DryRun   # hanya cetak target
powershell -NoProfile -ExecutionPolicy Bypass -File windows\reboot-to-linux.ps1           # jawab N: tidak boleh ada perubahan
bcdedit /enum firmware /v > $env:USERPROFILE\bcd-firmware-after-n.txt
fc.exe $env:USERPROFILE\bcd-firmware-before.txt $env:USERPROFILE\bcd-firmware-after-n.txt  # harus identik (di PowerShell `fc` = Format-Custom, pakai fc.exe)
powershell -NoProfile -ExecutionPolicy Bypass -File windows\reboot-to-linux.ps1           # jawab y: reboot ke Linux
```

Opsi: `-Label <text>` (default `ubuntu`), `-Id {GUID}` (override), `-Yes` (lewati konfirmasi),
`-Method BootSequence` (varian `bcdedit /bootsequence` polos, belum diuji; default `FwBootMgr` sudah terbukti). Script membuat backup `bcdedit /export` ke
`%USERPROFILE%\rbs-bcd-backup-<waktu>.bcd` sebelum mengubah apa pun, dan tidak reboot bila `bcdedit` gagal.

Yang diamati sama seperti bagian manual di bawah: masuk Linux meski Windows paling depan; di Linux
`efibootmgr` menunjukkan `BootOrder` tidak berubah; reboot biasa kembali ke Windows.

## Windows -> Linux (fallback manual, bila script tidak bisa dipakai)

Command Prompt sebagai Administrator (bukan PowerShell: `{GUID}` perlu dikutip `'{...}'` di sana).

```bat
bcdedit /export C:\rbs-bcd-backup.bcd
bcdedit /enum firmware /v > %USERPROFILE%\bcd-firmware-before.txt
bcdedit /enum firmware /v                         :: salin identifier blok ubuntu
bcdedit /set {fwbootmgr} bootsequence {GUID-UBUNTU}  :: cek %errorlevel%
bcdedit /enum all /v | findstr /i bootsequence
bcdedit /enum firmware /v > %USERPROFILE%\bcd-firmware-after.txt
fc.exe %USERPROFILE%\bcd-firmware-before.txt %USERPROFILE%\bcd-firmware-after.txt
shutdown /r /t 0
```

Yang diamati: (1) masuk Linux meski Windows paling depan; (2) di Linux `efibootmgr`: `BootCurrent`, `BootOrder`
tidak berubah; (3) reboot biasa kembali ke Windows; (4) `displayorder` sama dengan file `before`.

Pemulihan bila ada yang aneh: `bcdedit /import C:\rbs-bcd-backup.bcd` (efek pada entri firmware belum diverifikasi).

## Akses jarak jauh setelah reboot ke Linux

Laptop naik ke layar login tanpa sesi desktop. Dari perangkat lain (tailscale), jangan login di laptop dulu:

```bash
ssh <user>@<ip-tailscale> 'hc server status; hc ls; docker ps; pm2 ls'
```

Diuji pengguna 2026-12-02: akses berjalan. Menangkap layar login lewat RustDesk tidak dicatat hasilnya.

