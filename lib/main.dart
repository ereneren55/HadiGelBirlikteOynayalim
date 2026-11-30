import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ekranlar/acilis_ekrani.dart';
import 'tema.dart';
import 'veri/uygulama_durumu.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final durum = await UygulamaDurumu.yukle();
  runApp(BirlikteOynayalimUygulamasi(durum: durum));
}

class BirlikteOynayalimUygulamasi extends StatelessWidget {
  const BirlikteOynayalimUygulamasi({super.key, required this.durum});

  final UygulamaDurumu durum;

  @override
  Widget build(BuildContext context) {
    return UygulamaKapsami(
      notifier: durum,
      child: ListenableBuilder(
        listenable: durum,
        builder: (context, _) => MaterialApp(
          title: 'Hadi Gel Birlikte Oynayalım',
          debugShowCheckedModeBanner: false,
          theme: temaOlustur(Brightness.light, yuksekKontrast: durum.yuksekKontrast),
          darkTheme: temaOlustur(Brightness.dark, yuksekKontrast: durum.yuksekKontrast),
          themeAnimationDuration: durum.hareketiAzalt ? Duration.zero : kThemeAnimationDuration,
          locale: const Locale('tr', 'TR'),
          supportedLocales: const [Locale('tr', 'TR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final olcek = durum.buyukYazi ? 1.3 : 1.0;
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear((mq.textScaler.scale(1) * olcek).clamp(1.0, 2.0)),
                disableAnimations: mq.disableAnimations || durum.hareketiAzalt,
              ),
              child: child!,
            );
          },
          home: const AcilisEkrani(),
        ),
      ),
    );
  }
}
