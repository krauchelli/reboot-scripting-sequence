# Status verifikasi klaim

Status: `belum` (belum dicoba) | `ok` (dicoba di mesin nyata) | `salah`.
Kutipan sumber yang berasal dari jawaban AI (chat awal proyek) **tidak boleh dianggap benar** sebelum URL-nya dibuka sendiri.

| # | Klaim | Sisi | Status | Catatan |
|---|---|---|---|---|
| 1 | `efibootmgr -n <Boot####>` + reboot masuk Windows sekali, reboot berikutnya normal | Linux | ok | 2026-12-01: dilaporkan pengguna. `BootOrder` mesin ini menaruh Windows pertama, jadi uji arah ini tidak diskriminatif |
| 2 | `BootOrder` tidak berubah setelah #1 | Linux | ok | 2026-12-01: setelah uji reboot, `efibootmgr` di Linux identik dengan baseline (`0004,0000,2001,2002,2003`, tanpa `BootNext`) |
| 3 | `grub-reboot` bekerja bila `/boot` di Btrfs | Linux | belum, diduga gagal | manual GRUB: tidak bisa menulis env block di sebagian FS; mesin ini `/boot` ada di Btrfs |
| 4 | `bcdedit /set {fwbootmgr} bootnext {guid}` valid | Windows | **salah** (`bootnext`) | `bootnext` bukan elemen BCD. Yang terbukti di mesin nyata: `bcdedit /set {fwbootmgr} bootsequence {guid}` (2026-12-02). `bcdedit /bootsequence {guid}` polos belum diuji |
| 5 | `bootsequence` bersifat sekali jalan dan tidak mengubah `displayorder` | Windows | ok (sebagian) | sekali jalan: masuk Linux, restart biasa kembali ke Windows. `BootOrder` dari Linux tidak berubah. Perbandingan `bcdedit /enum firmware /v` sesudah reboot nyata tidak dilaporkan |
| 6 | Restart biasa tidak terpengaruh di kedua OS | keduanya | ok | 2026-12-02: dilaporkan pengguna, restart default kembali ke Windows |
| 7 | `\EFI\ubuntu\shimx64.efi` bisa jadi target | Windows | ok | boot ke ubuntu lewat entri itu berhasil. Status Secure Boot di mesin ini: SecureBoot enabled |

## Fakta mesin Linux (diamati 2026-12-01)

- Ubuntu 24.04, tanpa partisi `/boot` terpisah; root di Btrfs. `GRUB_DEFAULT=0` (belum `saved`).
- `BootOrder` menaruh "Windows Boot Manager" **sebelum** entri `ubuntu` (GRUB); dikonfirmasi pengguna: itu urutan yang memang terlihat saat laptop dinyalakan. Akibatnya reboot biasa dari Linux sudah masuk Windows, jadi uji Linux -> Windows tidak membedakan BootNext dari default. Uji yang bermakna: Windows -> Linux, atau ubah urutan sementara. Tidak mengganggu opsi A.
