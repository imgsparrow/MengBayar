# MengBayar 🐾

Aplikasi Flutter untuk membantu dokter hewan mengelola pelanggan, jadwal kunjungan, layanan, dan tagihan klinik. Dibuat dengan pola arsitektur MVVM dan state management provider.

## Fitur

- Login & daftar akun (simulasi, data disimpan di memori)
- Pelanggan: tambah, lihat, edit, hapus (dengan dialog konfirmasi)
- Layanan: tambah, lihat, edit, hapus
- Kunjungan: tambah (pilih tanggal & jam), lihat, edit, hapus, jadwal hari ini vs jadwal lain
- Tagihan: buat dari pelanggan + layanan, filter berdasarkan status, kirim (simulasi WhatsApp), tandai lunas
- Profil klinik: ubah nama, klinik, email, dan info pembayaran (otomatis tampil di invoice)

## Mengenal MVVM

MVVM memisahkan aplikasi menjadi tiga lapisan supaya kode rapi dan mudah dirawat.

Model
Bentuk data & logika bisnis. Tidak tahu apa-apa soal tampilan.
`lib/models/` (contoh: `Tagihan.total` menghitung jumlah harga)

Repository(bagian dari Model)
Menyimpan & mengubah data (CRUD).
`lib/repositories/`

ViewModel
Perantara. Memegang state, memvalidasi isian, memanggil Repository, lalu memberi tahu View lewat `notifyListeners()`.
`lib/viewmodels/` (turunan `ChangeNotifier`)

View
Tampilan (widget). Hanya menampilkan data & meneruskan aksi pengguna ke ViewModel.
`lib/view/` (memakai `Consumer`)

Alur data:

```
Pengguna menekan tombol
        ↓
View  →  ViewModel  →  Repository  →  data berubah
  ↑          |
  └──────────┘  notifyListeners()  → Consumer menggambar ulang tampilan
```

Aturan utamanya: View tidak pernah mengubah data langsung. Semuanya lewat ViewModel, dan ViewModel mengambil data lewat Repository.

## Struktur Folder

```
lib/
├── main.dart                 # MultiProvider + MaterialApp
├── models/                   # pelanggan, layanan, kunjungan, tagihan, klinik
├── repositories/             # CRUD tiap entity (data disimpan di memori)
├── viewmodels/               # ChangeNotifier untuk tiap fitur
├── utils/format.dart         # format rupiah, tanggal, sapaan
└── view/
    ├── halaman_*.dart        # semua layar
    └── widgets/komponen_ui.dart   # warna, tombol, kartu, dialog
```

## Cara Menjalankan

1. Pastikan Flutter sudah terpasang (`flutter doctor`).
2. Buka folder proyek ini, lalu ambil semua package:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi (emulator atau perangkat yang sudah tersambung):
   ```bash
   flutter run
   ```
4. Login memakai akun contoh yang sudah terisi otomatis:
   - Email: `annisa@klinik.com`
   - Kata sandi: `12345678`
5. (Opsional) Jalankan uji sederhana: `flutter test`

> Catatan: data disimpan di memori, jadi akan kembali ke data contoh setiap aplikasi dijalankan ulang.