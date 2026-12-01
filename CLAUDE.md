# reboot-scripting-sequence

Reboot satu-kali (one-time) antar OS pada dual-boot UEFI: Linux -> Windows dan Windows -> Linux, tanpa mengubah
urutan boot permanen dan tanpa mengganggu tombol Restart bawaan. Satu repo untuk dua OS: Linux dikerjakan dulu,
Windows menyusul.

## Layout

```
linux/      script sisi Linux (bash)
windows/    script sisi Windows (PowerShell)
docs/       desain, mekanisme, status verifikasi klaim (docs/README.md = indeks)
.plans/     perencanaan per branch (lihat di bawah)
.claude/    agents, skill, hook proyek
.githooks/  commit-msg: tolak atribusi AI (aktifkan: git config core.hooksPath .githooks)
```

## Aturan keras

- **Tanpa atribusi AI** di commit, push, deskripsi PR, komentar PR, dan isi file: tidak ada `Co-Authored-By`,
  "Generated with Claude Code", tautan claude.ai, atau tanda tangan semacamnya. Dijaga tiga lapis:
  `.claude/settings.json` (`attribution` kosong), hook `.claude/helpers/no-attribution.sh`, dan `.githooks/commit-msg`.
  Jangan dilewati (`--no-verify` dilarang).
- Commit, push, dan PR hanya oleh sesi utama dan hanya atas izin pengguna di percakapan itu. Subagen tidak pernah.
- Perubahan yang menyentuh NVRAM UEFI, `/etc/default/grub`, grubenv, atau `bcdedit` = efek ke mesin nyata:
  default-nya dry-run / cetak perintah; eksekusi sungguhan hanya atas izin eksplisit.
- Klaim teknis yang belum dicoba di mesin nyata dicatat di `docs/verification.md` dengan status, bukan dianggap benar.

## Alur kerja (skill `rbs-workflow`)

Satu branch = satu folder `.plans/<branch-dengan-dash>/` berisi `plan.md` dan `blast-radius.md`. Buat dengan
`.plans/new.sh feat/<nama>`. Indeks status ada di `.plans/master.md`.

Delegasi, model terkunci (tanpa Sonnet/Opus untuk subagen):

| Peran | Agent | Model | Effort | Tugas |
|---|---|---|---|---|
| Analisa, pemetaan, draf plan, audit | `rbs-analyst` | claude-haiku-5-5 | medium | baca, petakan blast radius, tulis draf dokumen |
| Eksekusi | `rbs-executor` | claude-haiku-5-5 | low | tulis kode/script persis sesuai plan |
| Verifikasi akhir, review diff, commit/push/PR | sesi utama | (sesi) | (sesi) | satu-satunya yang menilai dan mengirim |

Urutan: analyst -> sesi utama menilai plan -> executor -> sesi utama verifikasi akhir (baca diff vs
`blast-radius.md`, jalankan `.claude/helpers/check.sh`) -> izin pengguna -> commit/push.

## Konvensi

- Branch: `feat/<nama>`, `fix/<nama>`, `docs/<nama>`; dari `main`, tidak bertumpuk. Merge via PR.
- Bash: `set -euo pipefail`, `bash -n` harus lolos. PowerShell: parse-clean, tanpa `Invoke-Expression`.
- Script yang mengubah boot: wajib `--dry-run`, wajib menampilkan target sebelum menjalankan.
- Bahasa dokumen: Indonesia; identifier, perintah, dan komentar kode: Inggris.
