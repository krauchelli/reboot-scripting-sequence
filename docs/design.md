# Desain

Tujuan: dari dalam OS A, satu perintah me-reboot langsung ke OS B **satu kali**. Reboot berikutnya kembali normal.

## Prinsip

Pakai mekanisme *one-time override* milik firmware/bootloader, bukan mengubah urutan permanen:

- UEFI `BootNext`: variabel NVRAM yang dihapus firmware setelah satu kali boot. `BootOrder` tidak disentuh.
- GRUB `next_entry` di `grubenv`: dibersihkan GRUB saat boot berikutnya.

## Linux -> Windows

| Opsi | Perintah | Syarat / risiko |
|---|---|---|
| A (disarankan) | `efibootmgr -n <Boot####>` lalu `reboot` | butuh root dan boot UEFI. Tidak bergantung pada GRUB maupun filesystem `/boot`. |
| B | `grub-reboot "<menuentry>"` lalu `reboot` | butuh `GRUB_DEFAULT=saved` di `/etc/default/grub` + `update-grub`. Bila `/boot` di Btrfs/LVM/MDRAID, GRUB tidak bisa menulis `grubenv`, entri tidak terhapus sendiri dan jadi default terus. |

Opsi A dipilih sebagai default karena tidak mengubah konfigurasi GRUB sama sekali. Nomor `Boot####` dicari dari
`efibootmgr` berdasarkan label ("Windows Boot Manager"), bukan di-hardcode.

## Windows -> Linux

`bcdedit /enum firmware` untuk mencari identifier entri Linux (`\EFI\ubuntu\shimx64.efi` dsb.), lalu set
`{fwbootmgr}` ke entri itu untuk boot berikutnya, lalu `shutdown /r /t 0`. Elemen `bootnext` ditolak (bukan elemen BCD); kandidat yang
terdokumentasi adalah `bcdedit /bootsequence {guid}`, penerapannya ke entri firmware belum terverifikasi,
lihat [verification.md](./verification.md).

## Yang sengaja tidak dilakukan

- Tidak mengubah `BootOrder`.
- Tidak mengaktifkan `GRUB_SAVEDEFAULT=true` (akan menjadikan pilihan manual di menu GRUB sebagai default baru).
- Tidak ada daemon, tray app, atau ekstensi desktop; hanya script.
