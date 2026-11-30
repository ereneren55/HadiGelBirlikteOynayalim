import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'oyun.dart';
import 'rehber.dart';

class UygulamaDurumu extends ChangeNotifier {
  UygulamaDurumu._(this.tumOyunlar, this.rehber, this._tercihler, Map<String, Object?> d) {
    _favoriler.addAll(((d['favoriler'] as List<String>?) ?? const []).where((id) => tumOyunlar.any((o) => o.id == id)));
    _kitap = Kitap.kodla(d['kitap'] as String?);
    destekAlani = DestekAlani.kodla(d['destek_alani'] as String?);
    _buyukYazi = d['buyuk_yazi'] as bool? ?? false;
    _yuksekKontrast = d['yuksek_kontrast'] as bool? ?? false;
    _hareketiAzalt = d['hareketi_azalt'] as bool? ?? false;
  }

  static Future<UygulamaDurumu> yukle() async {
    final ham = await rootBundle.loadString('assets/data/oyunlar.json');
    final oyunlar = [for (final j in jsonDecode(ham) as List) Oyun.fromJson(j as Map<String, dynamic>)];
    final rehber = await Rehber.yukle();
    final t = SharedPreferencesAsync();
    final d = <String, Object?>{};
    try {
      d['favoriler'] = await t.getStringList('favoriler');
      d['kitap'] = await t.getString('kitap');
      d['destek_alani'] = await t.getString('destek_alani');
      for (final a in ['buyuk_yazi', 'yuksek_kontrast', 'hareketi_azalt']) {
        d[a] = await t.getBool(a);
      }
    } catch (_) {}
    return UygulamaDurumu._(List.unmodifiable(oyunlar), rehber, t, d);
  }

  final List<Oyun> tumOyunlar;
  final List<RehberBolumu> rehber;
  final SharedPreferencesAsync _tercihler;
  final _favoriler = <String>{};
  Kitap? _kitap;
  late bool _buyukYazi, _yuksekKontrast, _hareketiAzalt;

  /// Seçili destek alanı: oyun sayfasında bu alanın uyarlaması öne çıkar.
  DestekAlani? destekAlani;
  String? kategori;
  String _arama = '';

  Kitap? get kitap => _kitap;
  bool get buyukYazi => _buyukYazi;
  bool get yuksekKontrast => _yuksekKontrast;
  bool get hareketiAzalt => _hareketiAzalt;
  String get arama => _arama;

  List<Oyun> get oyunlar => tumOyunlar.where((o) => o.kitap == _kitap).toList();

  List<String> get kategoriler => [
    for (final o in oyunlar)
      if (o == oyunlar.firstWhere((x) => x.kategori == o.kategori)) o.kategori,
  ];

  Future<void> kitapSec(Kitap k) async {
    _kitap = k;
    kategori = null;
    notifyListeners();
    await _tercihler.setString('kitap', k.kod);
  }

  Future<void> destekAlaniSec(DestekAlani? a) async {
    destekAlani = a;
    notifyListeners();
    if (a == null) {
      await _tercihler.remove('destek_alani');
    } else {
      await _tercihler.setString('destek_alani', a.kod);
    }
  }

  void kategoriSec(String? k) {
    kategori = k;
    notifyListeners();
  }

  void aramaYap(String metin) {
    _arama = metin;
    notifyListeners();
  }

  void filtreleriTemizle() {
    kategori = null;
    notifyListeners();
  }

  int get aktifFiltreSayisi => kategori != null ? 1 : 0;

  List<Oyun> get filtrelenmis {
    final a = aramaIcinSadelestir(_arama.trim());
    return [
      for (final o in oyunlar)
        if ((kategori == null || o.kategori == kategori) && (a.isEmpty || o.aramaMetni.contains(a))) o,
    ];
  }

  bool favoriMi(String id) => _favoriler.contains(id);

  List<Oyun> get favoriOyunlar => [
    for (final id in _favoriler.toList().reversed) tumOyunlar.firstWhere((o) => o.id == id),
  ];

  Future<void> favoriDegistir(String id) async {
    if (!_favoriler.remove(id)) _favoriler.add(id);
    notifyListeners();
    await _tercihler.setStringList('favoriler', _favoriler.toList());
  }

  Future<void> _ayar(String anahtar, bool deger, void Function() ata) async {
    ata();
    notifyListeners();
    await _tercihler.setBool(anahtar, deger);
  }

  Future<void> buyukYaziDegistir(bool v) => _ayar('buyuk_yazi', v, () => _buyukYazi = v);
  Future<void> yuksekKontrastDegistir(bool v) => _ayar('yuksek_kontrast', v, () => _yuksekKontrast = v);
  Future<void> hareketiAzaltDegistir(bool v) => _ayar('hareketi_azalt', v, () => _hareketiAzalt = v);
}

class UygulamaKapsami extends InheritedNotifier<UygulamaDurumu> {
  const UygulamaKapsami({super.key, required UygulamaDurumu super.notifier, required super.child});

  static UygulamaDurumu izle(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UygulamaKapsami>()!.notifier!;

  static UygulamaDurumu oku(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UygulamaKapsami>()!.notifier!;
}
