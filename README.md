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

##refleksi diri
Lewat tugas ini saya belajar bahwa MVVM itu cara membagi aplikasi jadi tiga bagian supaya kodenya tidak campur aduk. Awalnya, semua kode MengBayar saya tulis dalam satu file main.dart yang panjang sekali dan setiap kali data berubah saya harus memanggil setState di banyak tempat. Setelah dibagi, tugasnya jelas yaitu Model untuk bentuk data, Repository untuk tambah, ubah dan hapus data, ViewModel untuk mengecek isian dan memberi tahu tampilan kalau data berubah, dan View hanya untuk menampilkan. Saya jadi lebih mudah mencari bagian kode yang ingin diubah.

Jujur, bagian tersulit justru saat menjalankannya. Saya bingung memisahkan kode lama ke tiga bagian itu. Saya juga sempat kena error karena package provider belum terpasang, file gambar dan font belum ada serta aplikasi tidak mau jalan di Windows karena salah pilih, jadi saya pindah ke Chrome. Dari situ saya sadar membaca pesan error itu penting.

Kedepannya saya ingin lebih paham cara kerja ViewModel dan mencoba menyimpan data supaya tidak hilang saat aplikasi ditutup.

------------------------------------------------------------------
# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
