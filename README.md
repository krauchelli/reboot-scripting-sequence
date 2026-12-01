# reboot-scripting-sequence

Pindah OS pada laptop dual-boot UEFI (Linux + Windows) dengan satu perintah, **sekali jalan**, tanpa mengubah
boot order permanen dan tanpa mengubah perilaku tombol Restart biasa.

| Arah | Mekanisme | Status |
|---|---|---|
| Linux -> Windows | UEFI `BootNext` (`efibootmgr -n`) atau `grub-reboot` | direncanakan, lihat [.plans](./.plans/master.md) |
| Windows -> Linux | UEFI `BootNext`/`bootsequence` via `bcdedit` | belum dimulai |

Desain dan status verifikasi tiap klaim: [docs/](./docs/README.md).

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
