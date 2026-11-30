import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Metinleri Türkçe sesle okur. Yetişkinin eli doluyken ya da görme desteği gerektiğinde kullanılır.
class SesliOkuyucu extends ChangeNotifier {
  SesliOkuyucu._() {
    _tts.setStartHandler(() => _durumAyarla(true));
    _tts.setCancelHandler(() => _durumAyarla(false));
    _tts.setErrorHandler((_) => _durumAyarla(false));
  }

  static final ornek = SesliOkuyucu._();

  final _tts = FlutterTts();
  bool _hazir = false;
  bool _okuyor = false;
  int _okuma = 0;

  /// Android tek istekte en çok 4000 karakter okur.
  static const _azamiParca = 3500;

  bool get okuyor => _okuyor;

  void _durumAyarla(bool v) {
    if (_okuyor == v) return;
    _okuyor = v;
    notifyListeners();
  }

  Future<void> _hazirla() async {
    if (_hazir) return;
    _hazir = true;
    try {
      await _tts.setLanguage('tr-TR');
      await _tts.setSpeechRate(.42);
      await _tts.setPitch(1);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}
  }

  static List<String> parcala(String metin) {
    final parcalar = <String>[];
    var b = StringBuffer();
    for (final c in RegExp(r'[^.!?]*[.!?]+\s*|[^.!?]+$').allMatches(metin).map((m) => m[0]!)) {
      if (b.length + c.length > _azamiParca && b.isNotEmpty) {
        parcalar.add(b.toString());
        b = StringBuffer();
      }
      for (var i = 0; i < c.length; i += _azamiParca) {
        b.write(c.substring(i, (i + _azamiParca).clamp(0, c.length)));
        if (b.length >= _azamiParca) {
          parcalar.add(b.toString());
          b = StringBuffer();
        }
      }
    }
    if (b.isNotEmpty) parcalar.add(b.toString());
    return parcalar;
  }

  Future<void> oku(String metin) async {
    await _hazirla();
    final okuma = ++_okuma;
    try {
      await _tts.stop();
      _durumAyarla(true);
      for (final p in parcala(metin)) {
        if (okuma != _okuma) return;
        await _tts.speak(p);
      }
    } catch (_) {}
    if (okuma == _okuma) _durumAyarla(false);
  }

  Future<void> durdur() async {
    _okuma++;
    try {
      await _tts.stop();
    } catch (_) {}
    _durumAyarla(false);
  }
}
