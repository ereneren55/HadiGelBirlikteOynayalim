import 'dart:async';

import 'package:flutter/material.dart';

import '../bilesenler/blok_kulesi.dart';
import '../paylas.dart';
import '../veri/oyun.dart';
import '../veri/uygulama_durumu.dart';
import 'ana_kabuk.dart';
import 'rol_secim_ekrani.dart' show SecimKarti;

/// Sessiz ve sakin açılış: okul logosu, birlikte kurulan blok kulesi, uygulama adı ve
/// Maarifin Kalbinde Oyun logosu. Ani hareket, yanıp sönme ve ses yoktur; dokununca geçilir.
/// İlk açılışta animasyon yerine Aileyim / Öğretmenim seçimi gösterilir.
class AcilisEkrani extends StatefulWidget {
  const AcilisEkrani({super.key});

  @override
  State<AcilisEkrani> createState() => _AcilisEkraniState();
}

class _AcilisEkraniState extends State<AcilisEkrani> with SingleTickerProviderStateMixin {
  late final _kontrol = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  Timer? _bekleme;
  bool _gecildi = false;
  bool? _ilkAcilis;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ilkAcilis ??= UygulamaKapsami.oku(context).kitap == null;
    if (_kontrol.isAnimating || _kontrol.isCompleted) return;
    if (_ilkAcilis!) {
      _kontrol.value = 1;
    } else if (MediaQuery.disableAnimationsOf(context)) {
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
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const AnaKabuk(),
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
    final ilk = _ilkAcilis ?? false;
    return Scaffold(
      backgroundColor: koyu ? const Color(0xFF14201F) : const Color(0xFFF7F4EE),
      body: Semantics(
        button: !ilk,
        label: ilk ? null : '$uygulamaAdi. $okulAdi. Devam etmek için dokunun.',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: ilk ? null : _gec,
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
                        if (!ilk) ...[
                          BlokKulesi(boyut: (kisa * .42).clamp(130, 220), ilerleme: _aralik(.2, .75)),
                          const SizedBox(height: 12),
                        ],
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
                        if (ilk) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Size uygun oyunları gösterebilmemiz için seçin.',
                            textAlign: TextAlign.center,
                            style: t.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: Column(
                              children: [
                                for (final k in Kitap.values) ...[
                                  SecimKarti(
                                    kitap: k,
                                    secili: false,
                                    onTap: () async {
                                      await UygulamaKapsami.oku(context).kitapSec(k);
                                      _gec();
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: kisa * (ilk ? .04 : .08)),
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
