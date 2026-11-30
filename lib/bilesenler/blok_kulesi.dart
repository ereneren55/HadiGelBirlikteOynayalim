import 'package:flutter/material.dart';

/// Uygulamanın simgesi: birlikte kurulan sakin bir blok kulesi ve tepesinde kalp.
/// [ilerleme] 0'dan 1'e giderken bloklar sırayla yumuşakça yerine oturur.
class BlokKulesi extends StatelessWidget {
  const BlokKulesi({super.key, this.boyut = 160, this.ilerleme = 1});

  final double boyut;
  final double ilerleme;

  static const renkler = [Color(0xFF5E9E8F), Color(0xFF6F8FC4), Color(0xFFE2B65C), Color(0xFFD77A6F)];

  double _parca(int i) => Curves.easeOutCubic.transform(((ilerleme * 4) - i).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final b = boyut / 1024;
    Widget blok(int i, double x, double y) {
      final p = _parca(i);
      return Positioned(
        left: x * b,
        top: (y - (1 - p) * 120) * b,
        child: Opacity(
          opacity: p,
          child: Container(
            width: 270 * b,
            height: 230 * b,
            decoration: BoxDecoration(color: renkler[i], borderRadius: BorderRadius.circular(48 * b)),
          ),
        ),
      );
    }

    final kalp = _parca(3);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: boyut,
        child: Stack(
          children: [
            blok(0, 232, 640),
            blok(1, 522, 640),
            blok(2, 377, 390),
            Positioned(
              left: 377 * b,
              top: (110 - (1 - kalp) * 120) * b,
              child: Opacity(
                opacity: kalp,
                child: Icon(Icons.favorite_rounded, size: 270 * b, color: renkler[3]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
