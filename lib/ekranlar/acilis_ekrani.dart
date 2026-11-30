import 'dart:async';

import 'package:flutter/material.dart';

import '../bilesenler/blok_kulesi.dart';
import '../paylas.dart';
import '../veri/uygulama_durumu.dart';
import 'ana_kabuk.dart';
import 'rol_secim_ekrani.dart';

/// Sessiz ve sakin açılış: okul logosu, birlikte kurulan blok kulesi, uygulama adı ve
/// Maarifin Kalbinde Oyun logosu. Ani hareket, yanıp sönme ve ses yoktur; dokununca geçilir.
class AcilisEkrani extends StatefulWidget {
  const AcilisEkrani({super.key});

  @override
  State<AcilisEkrani> createState() => _AcilisEkraniState();
}

class _AcilisEkraniState extends State<AcilisEkrani> with SingleTickerProviderStateMixin {
  late final _kontrol = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  Timer? _bekleme;
  bool _gecildi = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_kontrol.isAnimating || _kontrol.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _kontrol.value = 1;
      _bekleme = Timer(const Duration(milliseconds: 1800), _gec);
    } else {
      _kontrol.forward().whenComplete(() => _bekleme = Timer(const Duration(milliseconds: 1400), _gec));
    }
  }

  @override
  void dispose() {
    _bekleme?.cancel();
    _kontrol.dispose();
    super.dispose();
  }

  void _gec() {
    if (_gecildi || !mounted) return;
    _gecildi = true;
    _bekleme?.cancel();
    final secili = UygulamaKapsami.oku(context).kitap != null;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => secili ? const AnaKabuk() : const RolSecimEkrani(),
        transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
      ),
    );
  }

  double _aralik(double bas, double bit) =>
      Curves.easeOut.transform(((_kontrol.value - bas) / (bit - bas)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final koyu = t.brightness == Brightness.dark;
    final kisa = MediaQuery.sizeOf(context).shortestSide;
    return Scaffold(
      backgroundColor: koyu ? const Color(0xFF14201F) : const Color(0xFFF7F4EE),
      body: Semantics(
        button: true,
        label: '$uygulamaAdi. $okulAdi. Devam etmek için dokunun.',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _gec,
          child: SafeArea(
            child: AnimatedBuilder(
              animation: _kontrol,
              builder: (context, _) {
                final logo = _aralik(0, .25);
                final baslik = _aralik(.7, .9);
                final alt = _aralik(.8, 1);
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Opacity(
                          opacity: logo,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 18)],
                            ),
                            child: Image.asset(
                              'assets/images/marka/okul_logo.png',
                              width: (kisa * .34).clamp(110, 180),
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Opacity(
                          opacity: logo,
                          child: Text(
                            okulAdi,
                            textAlign: TextAlign.center,
                            style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                          ),
                        ),
                        SizedBox(height: kisa * .08),
                        BlokKulesi(boyut: (kisa * .42).clamp(130, 220), ilerleme: _aralik(.2, .75)),
                        const SizedBox(height: 12),
                        Opacity(
                          opacity: baslik,
                          child: Text(
                            'Hadi Gel\nBirlikte Oynayalım',
                            textAlign: TextAlign.center,
                            style: t.textTheme.headlineMedium?.copyWith(
                              color: koyu ? const Color(0xFF9FD3C9) : const Color(0xFF2F6F68),
                              height: 1.15,
                            ),
                          ),
                        ),
                        SizedBox(height: kisa * .08),
                        Opacity(
                          opacity: alt,
                          child: Image.asset(
                            'assets/images/marka/maarifin_kalbinde_oyun.png',
                            height: (kisa * .2).clamp(64, 110),
                            excludeFromSemantics: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
