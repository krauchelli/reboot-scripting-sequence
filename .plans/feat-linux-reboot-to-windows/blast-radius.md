# feat/linux-reboot-to-windows: blast radius

## New
| File | Isi / alasan |
|---|---|
| `linux/reboot-to-windows.sh` | script utama |

## Modified
| File | Perubahan | Pemakai yang terdampak |
|---|---|---|
| `docs/verification.md` | status klaim #1, #2, #6 setelah uji nyata | pembaca docs |
| `README.md` | tabel status Linux -> Windows, contoh alias | pembaca |
| `.plans/master.md` | status baris branch | n/a |

## Deleted
Tidak ada.

## Efek di luar repo
Saat dijalankan sungguhan: menulis variabel NVRAM `BootNext` (dihapus firmware setelah satu boot), lalu reboot. `BootOrder`, `/etc/default/grub`, `grubenv` tidak disentuh. Pengembangan/pengujian `--dry-run`: tidak ada efek.

## Tidak disentuh (sengaja)
Konfigurasi GRUB, sisi Windows (`windows/`), `BootOrder`.
