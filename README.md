# reboot-scripting-sequence

Pindah OS pada laptop dual-boot UEFI (Linux + Windows) dengan satu perintah, **sekali jalan**, tanpa mengubah
boot order permanen dan tanpa mengubah perilaku tombol Restart biasa.

| Arah | Mekanisme | Status |
|---|---|---|
| Linux -> Windows | UEFI `BootNext` (`efibootmgr -n`), [`linux/reboot-to-windows.sh`](./linux/reboot-to-windows.sh) | terverifikasi di mesin nyata |
| Windows -> Linux | `bcdedit /set {fwbootmgr} bootsequence`, [`windows/reboot-to-linux.ps1`](./windows/reboot-to-linux.ps1) | terverifikasi di mesin nyata |

Desain, status verifikasi, dan [panduan uji manual](./docs/testing.md): [docs/](./docs/README.md).

## Struktur

```
linux/    script Linux (bash)
windows/  script Windows (PowerShell)
docs/     desain, verifikasi klaim
.plans/   rencana dan blast radius per branch
```

## Kontribusi

Satu branch per perubahan, rencana di `.plans/<branch>/`. Detail alur ada di [CLAUDE.md](./CLAUDE.md).
Aktifkan hook commit: `git config core.hooksPath .githooks`.

> Script mengubah variabel NVRAM UEFI atau konfigurasi bootloader. Baca isinya dan jalankan `--dry-run`
> dulu; pemakaian atas tanggung jawab sendiri.

## Pemakaian (Linux)

```bash
linux/reboot-to-windows.sh --dry-run   # cetak perintah saja
linux/reboot-to-windows.sh             # konfirmasi y/N, lalu BootNext + reboot
# opsi: --yes  --label "<teks>"  --id Boot0004
```

## Pemakaian (Windows)

PowerShell sebagai Administrator:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File windows\reboot-to-linux.ps1 -DryRun   # cetak perintah saja
powershell -NoProfile -ExecutionPolicy Bypass -File windows\reboot-to-linux.ps1           # konfirmasi y/N, lalu reboot
# opsi: -Yes  -Label "<teks>"  -Id "{GUID}"
```

