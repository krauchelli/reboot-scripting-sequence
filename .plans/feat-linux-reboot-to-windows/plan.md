# feat/linux-reboot-to-windows: plan

Status: merged (PR #1)

## Tujuan
`linux/reboot-to-windows.sh`: satu perintah me-reboot ke Windows sekali jalan, tanpa mengubah `BootOrder`.

## Keputusan
- Default mekanisme: `efibootmgr -n <Boot####>` (opsi A di `docs/design.md`); `/boot` mesin ini di Btrfs sehingga `grub-reboot` berisiko.
- Nomor `Boot####` dicari dari label "Windows Boot Manager" (`--label` untuk override), tidak di-hardcode.
- `--dry-run` mencetak perintah tanpa menjalankan; tanpa flag, tampilkan target lalu minta konfirmasi sebelum `reboot` (`--yes` melewati).

## Langkah
1. Tulis `linux/reboot-to-windows.sh` (bash, `set -euo pipefail`, butuh root atau `sudo`).
2. Alias opsional di README (`reboot-win`).
3. Catat hasil uji klaim #1, #2, #6 di `docs/verification.md`.

## Cara uji
- `--dry-run`: harus mencetak `efibootmgr -n 0004` (nomor sesuai mesin) dan keluar 0. Aman, bisa oleh agen.
- Uji nyata (hanya pengguna): jalankan tanpa flag, konfirmasi, amati boot ke Windows, lalu Restart biasa dan pastikan kembali normal; bandingkan `efibootmgr` sebelum/sesudah.

## Belum diputuskan / `(?)`
- (?) Bila ada dua entri berlabel Windows, pilih yang mana (saran: gagal dengan pesan, minta `--label`/`--id`).
