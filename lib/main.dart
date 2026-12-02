import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/klinik_repository.dart';
import 'repositories/kunjungan_repository.dart';
import 'repositories/layanan_repository.dart';
import 'repositories/pelanggan_repository.dart';
import 'repositories/tagihan_repository.dart';
import 'view/halaman_login.dart';
import 'view/widgets/komponen_ui.dart';
import 'viewmodels/klinik_viewmodel.dart';
import 'viewmodels/kunjungan_viewmodel.dart';
import 'viewmodels/layanan_viewmodel.dart';
import 'viewmodels/pelanggan_viewmodel.dart';
import 'viewmodels/tagihan_viewmodel.dart';

void main() {
  runApp(
    // Semua ViewModel didaftarkan di sini, jadi bisa dipakai oleh semua halaman.
    // Tiap ViewModel diberi Repository-nya masing-masing.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KlinikViewModel(KlinikRepository())),
        ChangeNotifierProvider(create: (_) => PelangganViewModel(PelangganRepository())),
        ChangeNotifierProvider(create: (_) => LayananViewModel(LayananRepository())),
        ChangeNotifierProvider(create: (_) => KunjunganViewModel(KunjunganRepository())),
        ChangeNotifierProvider(create: (_) => TagihanViewModel(TagihanRepository())),
      ],
      child: const AplikasiMengBayar(),
    ),
  );
}

class AplikasiMengBayar extends StatelessWidget {
  const AplikasiMengBayar({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MengBayar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: warnaLatar,
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(seedColor: warnaOranye),
        // Perpindahan halaman: geser halus ke samping di semua perangkat
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          },
        ),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: warnaTeks,
              displayColor: warnaTeks,
            ),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: warnaOranye),
        appBarTheme: const AppBarTheme(
          backgroundColor: warnaLatar,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: warnaTeks),
          titleTextStyle: TextStyle(
            fontFamily: 'Nunito',
            color: warnaTeks,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: warnaGaris,
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(
            fontFamily: 'Nunito',
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        ),
      ),
      scrollBehavior: const PenggulirMouse(),
       // Di layar lebar (web/desktop), aplikasi dibatasi selebar HP dan diletakkan di tengah
      builder: (context, child) {
        final ukuran = MediaQuery.sizeOf(context);
        return ColoredBox(
          color: warnaKremTua,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: ukuran.width > 480 ? 480 : ukuran.width,
              height: ukuran.height,
              child: child,
            ),
          ),
        );
      },
      home: const HalamanLogin(),
    );
  }
}
