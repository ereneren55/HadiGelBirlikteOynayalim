import 'dart:ui';

import 'package:flutter/material.dart';

import '../ekranlar/oyun_detay_ekrani.dart';
import '../tema.dart';
import '../veri/oyun.dart';
import '../veri/uygulama_durumu.dart';

class OyunGorseli extends StatelessWidget {
  const OyunGorseli({super.key, required this.yol, this.onbellekGenisligi = 900, this.tamami = false});

  final String? yol;
  final int? onbellekGenisligi;
  final bool tamami;

  @override
  Widget build(BuildContext context) {
    final sema = Theme.of(context).colorScheme;
    final bos = ColoredBox(
      color: sema.primaryContainer,
      child: Center(child: Icon(Icons.toys_rounded, size: 48, color: sema.onPrimaryContainer)),
    );
    final y = yol;
    if (y == null) return bos;
    if (!tamami) {
      return Image.asset(y, fit: BoxFit.cover, cacheWidth: onbellekGenisligi, errorBuilder: (_, _, _) => bos);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Image.asset(y, fit: BoxFit.cover, cacheWidth: 300, errorBuilder: (_, _, _) => bos),
          ),
        ),
        const ColoredBox(color: Colors.black26),
        Image.asset(
          y,
          fit: BoxFit.contain,
          cacheWidth: onbellekGenisligi,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class EtiketCip extends StatelessWidget {
  const EtiketCip({super.key, required this.ikon, required this.metin, required this.renk});

  final IconData ikon;
  final String metin;
  final Color renk;

  @override
  Widget build(BuildContext context) {
    final koyu = Theme.of(context).brightness == Brightness.dark;
    final yaziRengi = koyu ? Color.lerp(renk, Colors.white, .45)! : Color.lerp(renk, Colors.black, .3)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: renk.withValues(alpha: koyu ? .22 : .12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 16, color: yaziRengi),
          const SizedBox(width: 5),
          Text(
            metin,
            style: TextStyle(color: yaziRengi, fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

List<Widget> oyunEtiketleri(Oyun oyun) => [
  EtiketCip(ikon: Icons.label_rounded, metin: oyun.kategori, renk: Renkler.ana),
];

class FavoriDugmesi extends StatelessWidget {
  const FavoriDugmesi({super.key, required this.oyun, this.kaplama = false});

  final Oyun oyun;
  final bool kaplama;

  @override
  Widget build(BuildContext context) {
    final durum = UygulamaKapsami.izle(context);
    final favori = durum.favoriMi(oyun.id);
    return IconButton(
      tooltip: favori ? 'Favorilerden çıkar' : 'Favorilere ekle',
      style: kaplama ? IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .92)) : null,
      onPressed: () => durum.favoriDegistir(oyun.id),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
        child: Icon(
          favori ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(favori),
          color: favori ? Renkler.kirmizi : (kaplama ? Colors.black87 : null),
        ),
      ),
    );
  }
}

/// Seçili destek alanlarının küçük simgeleri.
class UyarlamaSimgeleri extends StatelessWidget {
  const UyarlamaSimgeleri({super.key, required this.alanlar});

  final Set<DestekAlani> alanlar;

  @override
  Widget build(BuildContext context) {
    final secili = [
      for (final a in DestekAlani.values)
        if (alanlar.contains(a)) a,
    ];
    return Semantics(
      label: '${secili.map((a) => a.ad).join(', ')} uyarlaması var',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .94),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final a in secili)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Icon(a.ikon, size: 22, color: a.renk),
              ),
          ],
        ),
      ),
    );
  }
}

class OyunKarti extends StatelessWidget {
  const OyunKarti({super.key, required this.oyun, required this.kaynak});

  final Oyun oyun;
  final String kaynak;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => oyunuAc(context, oyun, kaynak: kaynak),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 3 / 2,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '$kaynak-${oyun.id}',
                    child: OyunGorseli(yol: oyun.kapak, tamami: true),
                  ),
                  Positioned(top: 8, right: 8, child: FavoriDugmesi(oyun: oyun, kaplama: true)),
                  if (UygulamaKapsami.izle(context).destekAlanlari case final alanlar when alanlar.isNotEmpty)
                    Positioned(left: 8, bottom: 8, child: UyarlamaSimgeleri(alanlar: alanlar)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(oyun.ad, style: t.textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    oyun.amac,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 6, runSpacing: 6, children: oyunEtiketleri(oyun)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OyunIzgarasi extends StatelessWidget {
  const OyunIzgarasi({super.key, required this.oyunlar, required this.kaynak});

  final List<Oyun> oyunlar;
  final String kaynak;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      sliver: SliverLayoutBuilder(
        builder: (context, kisit) {
          final genislik = kisit.crossAxisExtent;
          final sutun = (genislik / 440).ceil().clamp(1, 4);
          Widget kart(int i) => OyunKarti(key: ValueKey(oyunlar[i].id), oyun: oyunlar[i], kaynak: kaynak);
          if (sutun == 1) {
            return SliverList.separated(
              itemCount: oyunlar.length,
              itemBuilder: (_, i) => kart(i),
              separatorBuilder: (_, _) => const SizedBox(height: 16),
            );
          }
          final kartGenisligi = (genislik - 16 * (sutun - 1)) / sutun;
          final yaziOlcegi = MediaQuery.textScalerOf(context).scale(1);
          return SliverGrid.builder(
            itemCount: oyunlar.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: sutun,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              mainAxisExtent: kartGenisligi / 1.5 + 150 * yaziOlcegi,
            ),
            itemBuilder: (_, i) => kart(i),
          );
        },
      ),
    );
  }
}

class BosDurum extends StatelessWidget {
  const BosDurum({super.key, required this.ikon, required this.baslik, required this.aciklama, this.eylem});

  final IconData ikon;
  final String baslik;
  final String aciklama;
  final Widget? eylem;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: t.colorScheme.primaryContainer,
            child: Icon(ikon, size: 44, color: t.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(height: 20),
          Text(baslik, style: t.textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            aciklama,
            textAlign: TextAlign.center,
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
          if (eylem != null) ...[const SizedBox(height: 20), eylem!],
        ],
      ),
    );
  }
}
