import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Metinleri Türkçe sesle okur. Yetişkinin eli doluyken ya da görme desteği gerektiğinde kullanılır.
class SesliOkuyucu extends ChangeNotifier {
  SesliOkuyucu._() {
    _tts.setStartHandler(() => _durumAyarla(true));
    _tts.setCompletionHandler(() => _durumAyarla(false));
    _tts.setCancelHandler(() => _durumAyarla(false));
    _tts.setErrorHandler((_) => _durumAyarla(false));
  }

  static final ornek = SesliOkuyucu._();

  final _tts = FlutterTts();
  bool _hazir = false;
  bool _okuyor = false;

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
    } catch (_) {}
  }

  Future<void> oku(String metin) async {
    await _hazirla();
    try {
      await _tts.stop();
      _durumAyarla(true);
      await _tts.speak(metin);
    } catch (_) {
      _durumAyarla(false);
    }
  }

  Future<void> durdur() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _durumAyarla(false);
  }
}
