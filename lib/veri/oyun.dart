import 'package:flutter/material.dart';

import '../tema.dart';

enum Kitap {
  aile('aile', 'Aileyim', 'Evde çocuğumla oynamak istiyorum', Icons.family_restroom_rounded),
  ogretmen('ogretmen', 'Öğretmenim', 'Sınıfta öğrencilerimle oynamak istiyorum', Icons.school_rounded);

  const Kitap(this.kod, this.ad, this.aciklama, this.ikon);
  final String kod;
  final String ad;
  final String aciklama;
  final IconData ikon;

  static Kitap? kodla(String? kod) => values.where((k) => k.kod == kod).firstOrNull;
}

enum DestekAlani {
  gorme('gorme', 'Görme', 'Görme yetersizliği', Icons.visibility_rounded, Renkler.mavi),
  isitme('isitme', 'İşitme', 'İşitme yetersizliği', Icons.hearing_rounded, Renkler.mor),
  bedensel('bedensel', 'Bedensel', 'Bedensel yetersizlik', Icons.accessible_rounded, Renkler.turuncu),
  otizm('otizm', 'Otizm', 'Otizm spektrum bozukluğu', Icons.extension_rounded, Renkler.yesil),
  dehb('dehb', 'DEHB', 'Dikkat eksikliği ve hiperaktivite', Icons.bolt_rounded, Renkler.kirmizi),
  zihinsel('zihinsel', 'Zihinsel', 'Zihinsel yetersizlik', Icons.psychology_rounded, Renkler.sari);

  const DestekAlani(this.kod, this.kisaAd, this.ad, this.ikon, this.renk);
  final String kod;
  final String kisaAd;
  final String ad;
  final IconData ikon;
  final Color renk;

  static DestekAlani? kodla(String? kod) => values.where((k) => k.kod == kod).firstOrNull;
}

class Uyarlama {
  const Uyarlama({required this.materyal, required this.uygulama});

  factory Uyarlama.fromJson(Map<String, dynamic> j) =>
      Uyarlama(materyal: j['materyal'] as String, uygulama: j['uygulama'] as String);

  final String materyal;
  final String uygulama;
}

class Oyun {
  Oyun({
    required this.id,
    required this.kitap,
    required this.no,
    required this.ad,
    required this.kategori,
    required this.sayfa,
    required this.amac,
    required this.materyaller,
    required this.oynanis,
    required this.uyarlamalar,
    this.kolaylastir,
    this.zorlastir,
    this.oneriler = const [],
    this.dikkat,
    this.gorsel,
  });

  factory Oyun.fromJson(Map<String, dynamic> j) => Oyun(
    id: j['id'] as String,
    kitap: Kitap.kodla(j['kitap'] as String)!,
    no: j['no'] as int,
    ad: j['ad'] as String,
    kategori: j['kategori'] as String,
    sayfa: j['sayfa'] as int,
    amac: j['amac'] as String,
    materyaller: j['materyaller'] as String,
    oynanis: j['oynanis'] as String,
    kolaylastir: j['kolaylastir'] as String?,
    zorlastir: j['zorlastir'] as String?,
    oneriler: [for (final o in (j['oneriler'] as List?) ?? const []) o as String],
    dikkat: j['dikkat'] as String?,
    gorsel: j['gorsel'] as String?,
    uyarlamalar: {
      for (final e in (j['uyarlamalar'] as Map<String, dynamic>).entries)
        ?DestekAlani.kodla(e.key): Uyarlama.fromJson(e.value as Map<String, dynamic>),
    },
  );

  final String id;
  final Kitap kitap;
  final int no;
  final String ad;
  final String kategori;
  final int sayfa;
  final String amac;
  final String materyaller;
  final String oynanis;
  final String? kolaylastir;
  final String? zorlastir;
  final List<String> oneriler;
  final String? dikkat;
  final String? gorsel;
  final Map<DestekAlani, Uyarlama> uyarlamalar;

  late final String aramaMetni = aramaIcinSadelestir('$ad $amac $materyaller');

  String? get kapak => gorsel == null ? null : 'assets/images/oyunlar/$gorsel';

  /// Çocuğa gösterilecek kısa adımlar: oynanış metni cümlelere bölünür.
  late final List<String> adimlar = cumlelereBol(oynanis);
}

List<String> cumlelereBol(String metin) {
  final parcalar = <String>[];
  final tampon = StringBuffer();
  var tirnak = false;
  for (var i = 0; i < metin.length; i++) {
    final h = metin[i];
    tampon.write(h);
    if (h == '“') tirnak = true;
    if (h == '”') tirnak = false;
    final son = i + 1 >= metin.length || metin[i + 1] == ' ';
    if (!tirnak && son && (h == '.' || h == '!' || h == '?' || (h == '”' && tampon.length > 1))) {
      final c = tampon.toString().trim();
      if (c.isNotEmpty && (h != '”' || RegExp(r'[.!?…]”$').hasMatch(c))) {
        parcalar.add(c);
        tampon.clear();
      }
    }
  }
  final kalan = tampon.toString().trim();
  if (kalan.isNotEmpty) parcalar.add(kalan);
  return parcalar;
}

const _sade = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u', 'â': 'a', 'î': 'i', 'û': 'u'};

String aramaIcinSadelestir(String s) {
  final kucuk = s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  return kucuk.split('').map((h) => _sade[h] ?? h).join();
}
