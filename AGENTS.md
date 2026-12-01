# AGENTS.md

Konteks proyek, layout, aturan keras (tanpa atribusi AI, tanpa commit oleh subagen), dan alur delegasi ada di
[CLAUDE.md](./CLAUDE.md). Berlaku untuk semua agen, bukan hanya Claude Code.

## Ringkas untuk agen non-Claude

- Dilarang `git commit/add/push/checkout/stash/reset`; sesi utama yang melakukannya.
- Jangan pernah menjalankan `efibootmgr -n/-o`, `grub-reboot`, `bcdedit /set`, `reboot`, atau `shutdown` pada mesin
  nyata. Cukup cetak perintahnya (dry-run) kecuali tugas secara eksplisit mengizinkan.
- Kerjakan hanya file yang tertulis di `.plans/<branch>/blast-radius.md`; hal lain yang menarik dicatat sebagai
  "item baru" di laporan, bukan dikerjakan.
- Jangan menulis atribusi AI di commit, PR, atau file.

## Graft (opsional)

Repo ini bisa diindeks `graft` (`graft build`; cache `graft/` di-gitignore). Untuk repo sekecil ini, baca file
langsung biasanya lebih murah; pakai `graft ask "<pertanyaan>" --source` bila script sudah membesar.
