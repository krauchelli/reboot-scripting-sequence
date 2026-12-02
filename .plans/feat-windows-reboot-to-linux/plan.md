# feat/windows-reboot-to-linux: plan

Status: merged. Hasil uji nyata: `-Method FwBootMgr` berhasil dan dijadikan default (menggantikan keputusan `/bootsequence` di bawah).

## Tujuan
`windows/reboot-to-linux.ps1`: satu perintah me-reboot ke Linux sekali jalan, tanpa mengubah `displayorder`/urutan boot permanen. Fase ini: dry-run harus benar; eksekusi sungguhan menyusul setelah klaim #4/#5 diuji.

## Keputusan
- Mekanisme: `bcdedit /bootsequence {guid}` (satu-satunya yang terdokumentasi; `bootnext` bukan elemen BCD, klaim #4 salah). Opsi `-Method FwBootMgr` memakai `bcdedit /set {fwbootmgr} bootsequence {guid}` sebagai cadangan bila metode default ditolak.
- Entri Linux dicari dari `bcdedit /enum firmware /v`: blok yang teksnya memuat label (default `ubuntu`, case-insensitive), bukan `{bootmgr}`. Parsing tidak bergantung pada nama field berlokalisasi; GUID diambil dengan regex. `-Label` dan `-Id` untuk override. 0 atau >1 kandidat = gagal dengan pesan (tidak menebak).
- Wajib Administrator (bcdedit menolak tanpa itu, termasuk untuk enum). Cek di awal dan gagal dengan pesan jelas.
- `-DryRun` mencetak target dan perintah tanpa menjalankan apa pun yang mengubah state. Tanpa flag: tampilkan target, minta konfirmasi `y/N`, `-Yes` melewati; baru jalankan bcdedit lalu `shutdown /r /t 0`.
- Setelah bcdedit sukses, cek `$LASTEXITCODE`; bila gagal, jangan reboot.
- PowerShell 5.1 kompatibel, tanpa `Invoke-Expression`, GUID dikutip `'{...}'` saat memanggil bcdedit.

## Langkah
1. Tulis `windows/reboot-to-linux.ps1` (parameter: `-DryRun`, `-Yes`, `-Label`, `-Id`, `-Method {BootSequence|FwBootMgr}`).
2. Update `docs/testing.md` (cara uji dry-run + eksekusi) dan `docs/verification.md` hanya bila ada hasil uji nyata.
3. Update `.plans/master.md`.

## Cara uji
- Parse: `.claude/helpers/check.sh` (butuh pwsh) atau `[Parser]::ParseFile` lewat Windows PowerShell.
- `-DryRun` di PowerShell Administrator: harus mencetak target ubuntu + `bcdedit /bootsequence '{guid}'`, keluar 0, tidak ada perubahan (`bcdedit /enum firmware /v` sama sebelum/sesudah). Hanya pengguna (butuh admin).
- Tanpa admin: harus gagal dengan pesan jelas (bisa diuji agen).
- Uji nyata (hanya pengguna, setelah dry-run beres): jalankan tanpa flag, konfirmasi, amati boot ke Linux, lalu cek `efibootmgr` dan reboot biasa.

## Belum diputuskan / `(?)`
Kosong. Catatan: apakah `bootsequence` diterima/dihormati untuk entri firmware tetap klaim #5 (belum terbukti) dan hanya terjawab oleh uji nyata.
