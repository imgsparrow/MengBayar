import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kunjungan.dart';
import '../utils/format.dart';
import '../viewmodels/kunjungan_viewmodel.dart';
import '../viewmodels/pelanggan_viewmodel.dart';
import '../viewmodels/tagihan_viewmodel.dart';
import 'halaman_tagihan.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// TAB 2: KUNJUNGAN
// ============================================================================
class HalamanKunjungan extends StatelessWidget {
  const HalamanKunjungan({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<KunjunganViewModel, TagihanViewModel>(
      builder: (context, kunjunganVm, tagihanVm, child) {
        final hariIniList = kunjunganVm.jadwalHariIni;
        final lainList = kunjunganVm.jadwalLain;
        final jumlahBelum = kunjunganVm.belumDitagihHariIni;
        final jumlahSudah = hariIniList.length - jumlahBelum;

        return Scaffold(
          appBar: AppBar(title: const Text('Kunjungan')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: [
              Text(
                'Jadwal hari ini • ${formatTanggal(hariIni())}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              Text(
                '$jumlahBelum belum ditagih • $jumlahSudah sudah ditagih',
                style: const TextStyle(color: warnaAbu, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              if (hariIniList.isEmpty) teksKosong('Belum ada jadwal kunjungan hari ini'),
              ...hariIniList.map((k) => _kartuKunjungan(context, kunjunganVm, tagihanVm, k)),
              if (lainList.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Jadwal lainnya', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ...lainList.map((k) => _kartuKunjungan(context, kunjunganVm, tagihanVm, k)),
              ],
            ],
          ),
          floatingActionButton: tombolMelayang(
            '+ Kunjungan',
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HalamanFormKunjungan()),
            ),
          ),
        );
      },
    );
  }
}

Widget _kartuKunjungan(
  BuildContext context,
  KunjunganViewModel kunjunganVm,
  TagihanViewModel tagihanVm,
  Kunjungan k,
) {
  final tagihan = k.sudahDitagih ? tagihanVm.cari(k.nomorInvoice) : null;
  final statusTampil = tagihan?.status ?? 'Belum ditagih';
  final bukanHariIni = !tanggalSama(k.tanggal, hariIni());

  return kartuLucu(
    isi: Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: warnaKuning,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: warnaGaris, width: 1.3),
              ),
              child: Text(k.jam, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(k.hewan, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    '${k.namaPemilik} • ${k.wa}',
                    style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  if (bukanHariIni)
                    Text(
                      formatTanggal(k.tanggal),
                      style: const TextStyle(color: warnaOranye, fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  if (k.keluhan.isNotEmpty)
                    Text(
                      k.keluhan,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                ],
              ),
            ),
            menuTitikTiga(
              context,
              judul: k.hewan,
              subjudul: 'Pilih tindakan untuk jadwal kunjungan ini',
              saatEdit: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HalamanFormKunjungan(dataLama: k)),
              ),
              saatHapus: () => konfirmasiHapus(
                context,
                'Jadwal kunjungan ${k.hewan} akan dihapus.',
                () => kunjunganVm.hapus(k.id),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            labelStatus(statusTampil),
            k.sudahDitagih
                ? tombolKecil(
                    'Lihat ${k.nomorInvoice}',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HalamanDetailInvoice(nomor: k.nomorInvoice),
                      ),
                    ),
                    oranye: false,
                  )
                : tombolKecil(
                    '🧾 Buat Tagihan',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => HalamanBuatTagihan(kunjungan: k)),
                    ),
                  ),
          ],
        ),
      ],
    ),
  );
}

// ============================================================================
// FORM TAMBAH / EDIT KUNJUNGAN
// Kalau dataLama diisi, form ini menjadi form EDIT.
// ============================================================================
class HalamanFormKunjungan extends StatefulWidget {
  final Kunjungan? dataLama;
  const HalamanFormKunjungan({super.key, this.dataLama});

  @override
  State<HalamanFormKunjungan> createState() => _HalamanFormKunjunganState();
}

class _HalamanFormKunjunganState extends State<HalamanFormKunjungan> {
  int? idPelanggan;
  late DateTime tanggal;
  late String jam;
  late final TextEditingController kotakTanggal;
  late final TextEditingController kotakJam;
  late final TextEditingController kotakKeluhan;

  @override
  void initState() {
    super.initState();
    final lama = widget.dataLama;
    final daftarPelanggan = context.read<PelangganViewModel>().daftar;

    idPelanggan = lama?.pelangganId ?? (daftarPelanggan.isEmpty ? null : daftarPelanggan.first.id);
    tanggal = lama?.tanggal ?? hariIni();
    jam = lama?.jam ?? '10:30';

    kotakTanggal = TextEditingController(text: formatTanggal(tanggal));
    kotakJam = TextEditingController(text: jam);
    kotakKeluhan = TextEditingController(text: lama?.keluhan ?? '');
  }

  @override
  void dispose() {
    kotakTanggal.dispose();
    kotakJam.dispose();
    kotakKeluhan.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil == null) return;
    setState(() {
      tanggal = hasil;
      kotakTanggal.text = formatTanggal(hasil);
    });
  }

  Future<void> pilihJam() async {
    final bagian = jam.split(':');
    final awal = TimeOfDay(
      hour: int.tryParse(bagian[0]) ?? 10,
      minute: int.tryParse(bagian.length > 1 ? bagian[1] : '0') ?? 0,
    );
    final hasil = await showTimePicker(context: context, initialTime: awal);
    if (hasil == null) return;
    setState(() {
      jam = '${hasil.hour.toString().padLeft(2, '0')}:${hasil.minute.toString().padLeft(2, '0')}';
      kotakJam.text = jam;
    });
  }

  void simpan() {
    final pelangganVm = context.read<PelangganViewModel>();
    final vm = context.read<KunjunganViewModel>();
    final pelanggan = idPelanggan == null ? null : pelangganVm.cari(idPelanggan!);
    final lama = widget.dataLama;

    final error = lama == null
        ? vm.tambah(pelanggan, tanggal, jam, kotakKeluhan.text)
        : vm.ubah(lama.id, pelanggan, tanggal, jam, kotakKeluhan.text);

    if (error != null) {
      tampilkanPesan(context, error);
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final modeEdit = widget.dataLama != null;

    return Scaffold(
      appBar: AppBar(title: Text(modeEdit ? 'Edit Kunjungan' : 'Tambah Kunjungan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulIsian('Pemilik & Anabul'),
            Consumer<PelangganViewModel>(
              builder: (context, vm, child) {
                return kotakPilihPelanggan(
                  vm.daftar,
                  idPelanggan,
                  (p) => setState(() => idPelanggan = p.id),
                );
              },
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      judulIsian('Tanggal'),
                      TextField(
                        controller: kotakTanggal,
                        readOnly: true,
                        onTap: pilihTanggal,
                        decoration: gayaKotakInput('Pilih tanggal'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      judulIsian('Jam'),
                      TextField(
                        controller: kotakJam,
                        readOnly: true,
                        onTap: pilihJam,
                        decoration: gayaKotakInput('10:30'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            judulIsian('Keluhan / Rencana Tindakan'),
            TextField(
              controller: kotakKeluhan,
              maxLines: 3,
              decoration: gayaKotakInput('Contoh: Vaksin tahunan & cek kulit...'),
            ),
            const SizedBox(height: 28),
            tombolUtama(modeEdit ? '✓  Simpan Perubahan' : '✓  Simpan Jadwal Kunjungan', simpan),
          ],
        ),
      ),
    );
  }
}
