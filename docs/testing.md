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

## Windows -> Linux (manual, sebelum ada script)

Command Prompt sebagai Administrator (bukan PowerShell: `{GUID}` perlu dikutip `'{...}'` di sana).

```bat
bcdedit /export C:\rbs-bcd-backup.bcd
bcdedit /enum firmware /v > %USERPROFILE%\bcd-firmware-before.txt
bcdedit /enum firmware /v                         :: salin identifier blok ubuntu
bcdedit /bootsequence {GUID-UBUNTU}               :: metode A; cek %errorlevel%
bcdedit /enum all /v | findstr /i bootsequence
bcdedit /enum firmware /v > %USERPROFILE%\bcd-firmware-after.txt
fc %USERPROFILE%\bcd-firmware-before.txt %USERPROFILE%\bcd-firmware-after.txt
shutdown /r /t 0
```

Jalankan metode B (`bcdedit /set {fwbootmgr} bootsequence {GUID-UBUNTU}`) hanya bila A gagal.

Yang diamati: (1) masuk Linux meski Windows paling depan; (2) di Linux `efibootmgr`: `BootCurrent`, `BootOrder`
tidak berubah; (3) reboot biasa kembali ke Windows; (4) `displayorder` sama dengan file `before`.

Pemulihan bila ada yang aneh: `bcdedit /import C:\rbs-bcd-backup.bcd` (efek pada entri firmware belum diverifikasi).
