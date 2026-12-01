# reboot-scripting-sequence

Pindah OS pada laptop dual-boot UEFI (Linux + Windows) dengan satu perintah, **sekali jalan**, tanpa mengubah
boot order permanen dan tanpa mengubah perilaku tombol Restart biasa.

| Arah | Mekanisme | Status |
|---|---|---|
| Linux -> Windows | UEFI `BootNext` (`efibootmgr -n`), [`linux/reboot-to-windows.sh`](./linux/reboot-to-windows.sh) | di `main` (PR #1); `--dry-run` dan tulis/hapus BootNext terverifikasi, reboot nyata belum |
| Windows -> Linux | `bcdedit /bootsequence` (metode ditentukan setelah uji manual, lihat [docs/testing.md](./docs/testing.md)) | belum dimulai, plan draft |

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
