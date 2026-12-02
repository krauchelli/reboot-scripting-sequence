# feat/windows-reboot-to-linux: blast radius

## New
| File | Isi / alasan |
|---|---|
| `windows/reboot-to-linux.ps1` | script utama |

## Modified
| File | Perubahan | Pemakai yang terdampak |
|---|---|---|
| `docs/testing.md` | bagian Windows -> Linux: pakai script, dry-run dulu | pembaca |
| `.plans/master.md` | status baris branch | n/a |
| `README.md`, `docs/design.md`, `docs/verification.md` | status dan metode sesudah uji nyata | pembaca |

## Deleted
Tidak ada.

## Efek di luar repo
`-DryRun`: hanya membaca `bcdedit /enum firmware`; tidak ada perubahan. Eksekusi sungguhan: `bcdedit /bootsequence` menulis ke BCD store (bisa memengaruhi urutan bila semantik firmware beda dari dokumen) lalu `shutdown /r /t 0`. Backup: `bcdedit /export`.

## Tidak disentuh (sengaja)
`linux/`, `displayorder`, NVRAM langsung.
