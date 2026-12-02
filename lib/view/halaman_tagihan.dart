import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kunjungan.dart';
import '../models/tagihan.dart';
import '../utils/format.dart';
import '../viewmodels/klinik_viewmodel.dart';
import '../viewmodels/kunjungan_viewmodel.dart';
import '../viewmodels/layanan_viewmodel.dart';
import '../viewmodels/pelanggan_viewmodel.dart';
import '../viewmodels/tagihan_viewmodel.dart';
import 'widgets/komponen_ui.dart';

// Kartu satu tagihan (dipakai di Beranda & Tagihan)
Widget kartuTagihan(BuildContext context, Tagihan t) {
  final huruf = t.namaHewan.isEmpty ? '?' : t.namaHewan[0];
  final angkaInvoice = int.tryParse(t.nomor.replaceAll('INV-', '')) ?? 0;
  final warnaPilihan = pasanganAvatar[angkaInvoice % 3];

  return kartuLucu(
    saatDitekan: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HalamanDetailInvoice(nomor: t.nomor)),
    ),
    isi: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: warnaPilihan[0],
            shape: BoxShape.circle,
            border: Border.all(color: warnaGaris, width: 1.4),
          ),
          child: Text(
            huruf,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: warnaPilihan[1]),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${t.namaPemilik} • ${t.namaHewan.split(' ')[0]}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              Text(
                '${t.nomor} • ${formatTanggal(t.tanggal)}',
                style: const TextStyle(color: warnaAbu, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(keRupiah(t.total), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
            const SizedBox(height: 4),
            labelStatus(t.status),
          ],
        ),
      ],
    ),
  );
}

// ============================================================================
// TAB 5: DAFTAR TAGIHAN
// ============================================================================
class HalamanTagihan extends StatelessWidget {
  const HalamanTagihan({super.key});

  static const daftarFilter = [
    'Semua',
    StatusTagihan.belumDikirim,
    StatusTagihan.terkirim,
    StatusTagihan.lunas,
    StatusTagihan.terlambat,
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<TagihanViewModel>(
      builder: (context, vm, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Tagihan')),
          body: Column(
            children: [
              // Baris tombol filter (bisa digeser ke samping)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: Row(
                  children: daftarFilter.map((f) {
                    final aktif = vm.filter == f;
                    return KotakTekan(
                      warna: aktif ? warnaKuning : warnaKartu,
                      lengkung: 22,
                      pakaiBayangan: false,
                      jarakLuar: const EdgeInsets.only(right: 8),
                      isiDalam: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      saatDitekan: () => vm.gantiFilter(f),
                      child: Text(
                        aktif ? '✓ $f' : f,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: vm.tampil.isEmpty
                    ? teksKosong('Belum ada tagihan untuk filter ini')
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        children: vm.tampil.map((t) => kartuTagihan(context, t)).toList(),
                      ),
              ),
            ],
          ),
          floatingActionButton: tombolMelayang(
            '🧾 Buat Tagihan',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HalamanBuatTagihan()),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// BUAT TAGIHAN
// ============================================================================
class HalamanBuatTagihan extends StatefulWidget {
  // Kalau dibuka dari halaman Kunjungan, data kunjungannya dikirim ke sini
  final Kunjungan? kunjungan;
  const HalamanBuatTagihan({super.key, this.kunjungan});

  @override
  State<HalamanBuatTagihan> createState() => _HalamanBuatTagihanState();
}

class _HalamanBuatTagihanState extends State<HalamanBuatTagihan> {
  int? idPelanggan;
  final Set<int> idLayananDipilih = {};

  @override
  void initState() {
    super.initState();
    final daftarPelanggan = context.read<PelangganViewModel>().daftar;
    final daftarLayanan = context.read<LayananViewModel>().daftar;

    if (daftarPelanggan.isNotEmpty) {
      idPelanggan = daftarPelanggan.first.id;
      // Kalau dari Kunjungan, langsung pilih pelanggan yang sesuai
      final k = widget.kunjungan;
      if (k != null && daftarPelanggan.any((p) => p.id == k.pelangganId)) {
        idPelanggan = k.pelangganId;
      }
    }
    if (daftarLayanan.isNotEmpty) idLayananDipilih.add(daftarLayanan.first.id);
  }

  void ubahCentang(int id) {
    setState(() {
      if (!idLayananDipilih.remove(id)) idLayananDipilih.add(id);
    });
  }

  void simpanTagihan() {
    final pelangganVm = context.read<PelangganViewModel>();
    final layananVm = context.read<LayananViewModel>();
    final tagihanVm = context.read<TagihanViewModel>();

    final pelanggan = idPelanggan == null ? null : pelangganVm.cari(idPelanggan!);
    final dipilih = layananVm.daftar.where((l) => idLayananDipilih.contains(l.id)).toList();

    final error = tagihanVm.cekBuat(pelanggan, dipilih);
    if (error != null) {
      tampilkanPesan(context, error);
      return;
    }

    final tagihanBaru = tagihanVm.buat(pelanggan!, dipilih);

    // Tandai kunjungan ini sudah punya tagihan
    final k = widget.kunjungan;
    if (k != null) {
      context.read<KunjunganViewModel>().setInvoice(k.id, tagihanBaru.nomor);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Tagihan')),
      body: Consumer2<PelangganViewModel, LayananViewModel>(
        builder: (context, pelangganVm, layananVm, child) {
          final dipilih = layananVm.daftar.where((l) => idLayananDipilih.contains(l.id)).toList();
          final total = layananVm.hitungTotal(dipilih);

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text('1. Pilih pelanggan', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    kotakPilihPelanggan(
                      pelangganVm.daftar,
                      idPelanggan,
                      (p) => setState(() => idPelanggan = p.id),
                    ),
                    const SizedBox(height: 6),
                    const Text('2. Pilih layanan', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    if (layananVm.daftar.isEmpty) teksKosong('Belum ada layanan. Tambah dulu di menu Layanan ya.'),
                    ...layananVm.daftar.map((l) {
                      final dicentang = idLayananDipilih.contains(l.id);
                      return kartuLucu(
                        saatDitekan: () => ubahCentang(l.id),
                        isi: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                  Text(
                                    keRupiah(l.harga),
                                    style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            Checkbox(
                              value: dicentang,
                              activeColor: warnaOranye,
                              side: const BorderSide(color: warnaGaris, width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              onChanged: (_) => ubahCentang(l.id),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // Bagian bawah: total + tombol simpan
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: warnaKartu,
                  border: Border(top: BorderSide(color: warnaGaris, width: 1.4)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Tagihan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                          Text(
                            keRupiah(total),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: warnaOranye),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      tombolUtama('✓  Simpan & Buat Tagihan', simpanTagihan),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================================
// DETAIL INVOICE
// Halaman ini hanya menerima NOMOR tagihan, lalu mengambil datanya dari
// ViewModel. Jadi kalau status berubah, tampilan ikut berubah otomatis.
// ============================================================================
class HalamanDetailInvoice extends StatelessWidget {
  final String nomor;
  const HalamanDetailInvoice({super.key, required this.nomor});

  @override
  Widget build(BuildContext context) {
    return Consumer2<TagihanViewModel, KlinikViewModel>(
      builder: (context, vm, klinikVm, child) {
        final t = vm.cari(nomor);
        final klinik = klinikVm.klinik;

        if (t == null) {
          return Scaffold(
            appBar: AppBar(title: Text(nomor)),
            body: teksKosong('Tagihan tidak ditemukan'),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(t.nomor)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              kartuLucu(
                isi: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('INVOICE 🧾', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                              Text(
                                klinik.namaKlinik,
                                style: const TextStyle(color: warnaAbu, fontSize: 13, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        labelStatus(t.status),
                      ],
                    ),
                    const Divider(height: 26),
                    _barisInfo('Nomor', t.nomor, tebal: true),
                    _barisInfo('Tanggal', formatTanggal(t.tanggal)),
                    _barisInfo('Pemilik', t.namaPemilik, tebal: true),
                    _barisInfo('Anabul', t.namaHewan),
                    const Divider(height: 26),
                    ...t.items.map((item) => _barisInfo(item.nama, keRupiah(item.harga))),
                    const Divider(height: 26),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('TOTAL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(
                          keRupiah(t.total),
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: warnaOranye),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Kartu cara pembayaran (isinya diambil dari Profil Klinik)
              kartuLucu(
                warna: warnaHijauMuda,
                isi: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: warnaKartu,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: warnaGaris, width: 1.4),
                      ),
                      child: const Icon(Icons.qr_code_2_rounded, size: 46, color: warnaTeks),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cara pembayaran', style: TextStyle(fontWeight: FontWeight.w800)),
                          Text(klinik.infoBayar, style: const TextStyle(fontSize: 13)),
                          Text('a.n. ${klinik.namaDokter} atau scan QRIS', style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              tombolUtama('Kirim ke WhatsApp', () {
                tampilkanPesan(context, vm.tandaiTerkirim(t.nomor));
              }),
              const SizedBox(height: 10),
              tombolPutih('✓  Tandai Lunas', () {
                tampilkanPesan(context, vm.tandaiLunas(t.nomor));
              }),
            ],
          ),
        );
      },
    );
  }
}

// Satu baris "tulisan kiri ..... tulisan kanan"
Widget _barisInfo(String kiri, String kanan, {bool tebal = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(kiri, style: const TextStyle(fontSize: 14)),
        Text(
          kanan,
          style: TextStyle(fontSize: 14, fontWeight: tebal ? FontWeight.w800 : FontWeight.w500),
        ),
      ],
    ),
  );
}
