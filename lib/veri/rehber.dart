import 'dart:convert';

import 'package:flutter/services.dart';

class RehberMaddesi {
  const RehberMaddesi(this.baslik, this.metin);
  final String baslik;
  final String metin;
}

class Oyuncak {
  const Oyuncak({required this.ad, required this.malzeme, required this.yapilis, required this.oyun});
  final String ad, malzeme, yapilis, oyun;
}

class RehberBolumu {
  const RehberBolumu({
    required this.baslik,
    required this.ikon,
    this.metin = const [],
    this.maddeler = const [],
    this.oyuncaklar = const [],
  });

  factory RehberBolumu.fromJson(Map<String, dynamic> j) => RehberBolumu(
    baslik: j['baslik'] as String,
    ikon: j['ikon'] as String,
    metin: [for (final m in (j['metin'] as List?) ?? const []) m as String],
    maddeler: [
      for (final m in (j['maddeler'] as List?) ?? const [])
        RehberMaddesi((m as Map)['baslik'] as String, m['metin'] as String),
    ],
    oyuncaklar: [
      for (final o in (j['oyuncaklar'] as List?) ?? const [])
        Oyuncak(
          ad: (o as Map)['ad'] as String,
          malzeme: o['malzeme'] as String,
          yapilis: o['yapilis'] as String,
          oyun: o['oyun'] as String,
        ),
    ],
  );

  final String baslik;
  final String ikon;
  final List<String> metin;
  final List<RehberMaddesi> maddeler;
  final List<Oyuncak> oyuncaklar;
}

abstract final class Rehber {
  static Future<List<RehberBolumu>> yukle() async {
    final ham = await rootBundle.loadString('assets/data/rehber.json');
    return [for (final j in jsonDecode(ham) as List) RehberBolumu.fromJson(j as Map<String, dynamic>)];
  }
}
