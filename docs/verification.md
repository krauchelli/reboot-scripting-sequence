# Status verifikasi klaim

Status: `belum` (belum dicoba) | `ok` (dicoba di mesin nyata) | `salah`.
Kutipan sumber yang berasal dari jawaban AI (chat awal proyek) **tidak boleh dianggap benar** sebelum URL-nya dibuka sendiri.

| # | Klaim | Sisi | Status | Catatan |
|---|---|---|---|---|
| 1 | `efibootmgr -n <Boot####>` + reboot masuk Windows sekali, reboot berikutnya normal | Linux | belum | uji pertama di mesin ini |
| 2 | `BootOrder` tidak berubah setelah #1 | Linux | sebagian ok | 2026-12-01: `efibootmgr -n 0004` lalu `-N` menulis dan menghapus `BootNext`; `BootOrder` tetap `0004,0000,2001,2002,2003`. Belum diuji lewat boot sungguhan |
| 3 | `grub-reboot` bekerja bila `/boot` di Btrfs | Linux | belum, diduga gagal | manual GRUB: tidak bisa menulis env block di sebagian FS; mesin ini `/boot` ada di Btrfs |
| 4 | `bcdedit /set {fwbootmgr} bootnext {guid}` valid | Windows | **salah** (`bootnext`) | riset 2026-12-01: tidak ada elemen BCD `bootnext` di dokumen Microsoft (itu nama variabel NVRAM UEFI). Yang terdokumentasi: `bcdedit /bootsequence <id>`. Apakah diterima untuk entri firmware belum diuji |
| 5 | `bootsequence` bersifat sekali jalan dan tidak mengubah `displayorder` | Windows | belum | Microsoft: "used only the next time the computer starts"; untuk entri firmware dan `displayorder` belum terbukti. Uji manual: [testing.md](./testing.md) |
| 6 | Restart biasa tidak terpengaruh di kedua OS | keduanya | belum | |
| 7 | Secure Boot/shim: `\EFI\ubuntu\shimx64.efi` bisa jadi target | Windows | belum | |

## Fakta mesin Linux (diamati 2026-12-01)

- Ubuntu 24.04, tanpa partisi `/boot` terpisah; root di Btrfs. `GRUB_DEFAULT=0` (belum `saved`).
- `BootOrder` menaruh "Windows Boot Manager" **sebelum** entri `ubuntu` (GRUB); dikonfirmasi pengguna: itu urutan yang memang terlihat saat laptop dinyalakan. Akibatnya reboot biasa dari Linux sudah masuk Windows, jadi uji Linux -> Windows tidak membedakan BootNext dari default. Uji yang bermakna: Windows -> Linux, atau ubah urutan sementara. Tidak mengganggu opsi A.
