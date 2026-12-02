import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../viewmodels/pelanggan_viewmodel.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// TAB 3: PELANGGAN
// Tidak ada lagi "perbaruiLayar". Consumer otomatis menggambar ulang
// setiap kali PelangganViewModel memanggil notifyListeners().
// ============================================================================
class HalamanPelanggan extends StatelessWidget {
  const HalamanPelanggan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pelanggan')),
      body: Consumer<PelangganViewModel>(
        builder: (context, vm, child) {
          if (vm.daftar.isEmpty) {
            return teksKosong('Belum ada pelanggan.\nTekan "+ Pelanggan" untuk menambah.');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: vm.daftar.map((p) {
              return kartuLucu(
                isi: Row(
                  children: [
                    const LogoPaw(ukuran: 46, bergoyang: false, warna: Color(0xFFFFB84D)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(
                            '${p.labelHewan} • ${p.wa}',
                            style: const TextStyle(color: warnaAbu, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    menuTitikTiga(
                      context,
                      judul: '${p.nama} • ${p.hewan}',
                      subjudul: 'Pilih tindakan untuk data pelanggan ini',
                      saatEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HalamanFormPelanggan(dataLama: p)),
                      ),
                      saatHapus: () => konfirmasiHapus(
                        context,
                        'Data ${p.nama} & ${p.hewan} akan dihapus dari daftar pelanggan.',
                        () => vm.hapus(p.id),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: tombolMelayang(
        '+ Pelanggan',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HalamanFormPelanggan()),
        ),
      ),
    );
  }
}

// ============================================================================
// FORM TAMBAH / EDIT PELANGGAN
// Kalau dataLama diisi, form ini menjadi form EDIT.
// ============================================================================
class HalamanFormPelanggan extends StatefulWidget {
  final Pelanggan? dataLama;
  const HalamanFormPelanggan({super.key, this.dataLama});

  @override
  State<HalamanFormPelanggan> createState() => _HalamanFormPelangganState();
}

class _HalamanFormPelangganState extends State<HalamanFormPelanggan> {
  static const jenisLainnya = 'Lainnya (Tulis manual)';
  final pilihanJenis = ['Kucing', 'Anjing', 'Kelinci', jenisLainnya];

  late final TextEditingController kotakNama;
  late final TextEditingController kotakWa;
  late final TextEditingController kotakHewan;
  late final TextEditingController kotakJenisManual;
  String jenisTerpilih = 'Kucing';

  @override
  void initState() {
    super.initState();
    final lama = widget.dataLama;

    kotakNama = TextEditingController(text: lama?.nama ?? '');
    kotakWa = TextEditingController(text: lama?.wa ?? '');
    kotakHewan = TextEditingController(text: lama?.hewan ?? '');
    kotakJenisManual = TextEditingController();

    if (lama != null) {
      if (pilihanJenis.contains(lama.jenis) && lama.jenis != jenisLainnya) {
        jenisTerpilih = lama.jenis;
      } else {
        jenisTerpilih = jenisLainnya;
        kotakJenisManual.text = lama.jenis;
      }
    }
  }

  @override
  void dispose() {
    kotakNama.dispose();
    kotakWa.dispose();
    kotakHewan.dispose();
    kotakJenisManual.dispose();
    super.dispose();
  }

  void simpan() {
    final pilihLainnya = jenisTerpilih == jenisLainnya;
    final jenisFinal = pilihLainnya ? kotakJenisManual.text : jenisTerpilih;
    final vm = context.read<PelangganViewModel>();
    final lama = widget.dataLama;

    final error = lama == null
        ? vm.tambah(kotakNama.text, kotakWa.text, kotakHewan.text, jenisFinal)
        : vm.ubah(lama.id, kotakNama.text, kotakWa.text, kotakHewan.text, jenisFinal);

    if (error != null) {
      tampilkanPesan(context, error);
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final modeEdit = widget.dataLama != null;
    final pilihLainnya = jenisTerpilih == jenisLainnya;

    return Scaffold(
      appBar: AppBar(title: Text(modeEdit ? 'Edit Data Pelanggan' : 'Tambah Pelanggan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulIsian('Nama Pemilik'),
            TextField(controller: kotakNama, decoration: gayaKotakInput('Contoh: Mr. Y / Bu Sari')),
            const SizedBox(height: 14),
            judulIsian('Nomor WhatsApp'),
            TextField(
              controller: kotakWa,
              keyboardType: TextInputType.phone,
              decoration: gayaKotakInput('081234567890'),
            ),
            const SizedBox(height: 14),
            judulIsian('Nama Anabul'),
            TextField(controller: kotakHewan, decoration: gayaKotakInput('Contoh: Mochi')),
            const SizedBox(height: 14),
            judulIsian('Jenis Hewan'),
            kartuLucu(
              isi: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: jenisTerpilih,
                  isExpanded: true,
                  dropdownColor: warnaKartu,
                  borderRadius: BorderRadius.circular(16),
                  items: pilihanJenis.map((j) {
                    return DropdownMenuItem<String>(
                      value: j,
                      child: Text(j, style: const TextStyle(fontWeight: FontWeight.w700)),
                    );
                  }).toList(),
                  onChanged: (nilai) {
                    if (nilai != null) setState(() => jenisTerpilih = nilai);
                  },
                ),
              ),
            ),

            // Kolom tambahan muncul kalau memilih "Lainnya"
            if (pilihLainnya) ...[
              judulIsian('Tulis Jenis Hewan'),
              TextField(
                controller: kotakJenisManual,
                decoration: gayaKotakInput('Contoh: Hamster / Sugar Glider / Kura-kura'),
              ),
              const SizedBox(height: 14),
            ],

            const SizedBox(height: 16),
            tombolUtama(modeEdit ? '✓  Simpan Perubahan' : '✓  Simpan Data Pelanggan', simpan),
          ],
        ),
      ),
    );
  }
}
