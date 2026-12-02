import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/layanan.dart';
import '../utils/format.dart';
import '../viewmodels/layanan_viewmodel.dart';
import 'widgets/komponen_ui.dart';

// ============================================================================
// TAB 4: LAYANAN
// ============================================================================
class HalamanLayanan extends StatelessWidget {
  const HalamanLayanan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Layanan')),
      body: Consumer<LayananViewModel>(
        builder: (context, vm, child) {
          if (vm.daftar.isEmpty) {
            return teksKosong('Belum ada layanan.\nTekan "+ Layanan" untuk menambah.');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            children: vm.daftar.map((l) {
              return kartuLucu(
                isi: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: warnaHijauMuda,
                      child: Icon(Icons.medical_services_rounded, color: warnaTeks, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          if (l.keterangan.isNotEmpty)
                            Text(
                              l.keterangan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: warnaAbu, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                        ],
                      ),
                    ),
                    Text(keRupiah(l.harga), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    menuTitikTiga(
                      context,
                      judul: l.nama,
                      subjudul: 'Pilih tindakan untuk layanan ini',
                      saatEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HalamanFormLayanan(dataLama: l)),
                      ),
                      saatHapus: () => konfirmasiHapus(
                        context,
                        'Layanan ${l.nama} akan dihapus dari daftar.',
                        () => vm.hapus(l.id),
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
        '+ Layanan',
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HalamanFormLayanan()),
        ),
      ),
    );
  }
}

// ============================================================================
// FORM TAMBAH / EDIT LAYANAN
// ============================================================================
class HalamanFormLayanan extends StatefulWidget {
  final Layanan? dataLama;
  const HalamanFormLayanan({super.key, this.dataLama});

  @override
  State<HalamanFormLayanan> createState() => _HalamanFormLayananState();
}

class _HalamanFormLayananState extends State<HalamanFormLayanan> {
  late final TextEditingController kotakNama;
  late final TextEditingController kotakHarga;
  late final TextEditingController kotakKeterangan;

  @override
  void initState() {
    super.initState();
    final lama = widget.dataLama;
    kotakNama = TextEditingController(text: lama?.nama ?? '');
    kotakHarga = TextEditingController(text: lama == null ? '' : lama.harga.toString());
    kotakKeterangan = TextEditingController(text: lama?.keterangan ?? '');
  }

  @override
  void dispose() {
    kotakNama.dispose();
    kotakHarga.dispose();
    kotakKeterangan.dispose();
    super.dispose();
  }

  void simpan() {
    final vm = context.read<LayananViewModel>();
    final lama = widget.dataLama;

    final error = lama == null
        ? vm.tambah(kotakNama.text, kotakHarga.text, kotakKeterangan.text)
        : vm.ubah(lama.id, kotakNama.text, kotakHarga.text, kotakKeterangan.text);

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
      appBar: AppBar(title: Text(modeEdit ? 'Edit Layanan' : 'Tambah Layanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            judulIsian('Nama Layanan / Obat'),
            TextField(
              controller: kotakNama,
              decoration: gayaKotakInput('Contoh: Vaksin F4 / Grooming Jamur'),
            ),
            const SizedBox(height: 14),
            judulIsian('Tarif Layanan'),
            TextField(
              controller: kotakHarga,
              keyboardType: TextInputType.number,
              decoration: gayaKotakInput('Rp 150.000'),
            ),
            const SizedBox(height: 14),
            judulIsian('Keterangan (Opsional)'),
            TextField(
              controller: kotakKeterangan,
              maxLines: 3,
              decoration: gayaKotakInput('Catatan singkat tentang layanan ini...'),
            ),
            const SizedBox(height: 28),
            tombolUtama(modeEdit ? '✓  Simpan Perubahan' : '✓  Simpan Layanan', simpan),
          ],
        ),
      ),
    );
  }
}
