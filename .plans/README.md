# .plans

Satu branch = satu folder. Nama folder = nama branch dengan `/` diganti `-`.

```
.plans/
├── master.md              indeks + status semua branch
├── new.sh                 .plans/new.sh feat/<nama>  -> buat folder dari _template/
├── _template/
└── feat-<nama>/
    ├── plan.md            tujuan, keputusan, langkah, cara uji
    └── blast-radius.md    file New / Modified / Deleted + efek di luar repo
```

Folder tetap ada setelah merge sebagai riwayat; status di `master.md` menjadi `merged`.
