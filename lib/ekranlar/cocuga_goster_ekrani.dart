import 'package:flutter/material.dart';

import '../bilesenler/ortak.dart';
import '../bilesenler/sayac.dart';
import '../bilesenler/sesli_okuma.dart';
import '../veri/oyun.dart';

/// Oyunun adımlarını çocuğa tek tek, büyük yazı ve "Şimdi – Sonra" düzeniyle gösterir.
class CocugaGosterEkrani extends StatefulWidget {
  const CocugaGosterEkrani({super.key, required this.oyun});

  final Oyun oyun;

  @override
  State<CocugaGosterEkrani> createState() => _CocugaGosterEkraniState();
}

class _CocugaGosterEkraniState extends State<CocugaGosterEkrani> {
  final _okuyucu = SesliOkuyucu.ornek;
  int _adim = 0;

  List<String> get _adimlar => widget.oyun.adimlar;

  @override
  void dispose() {
    _okuyucu.durdur();
    super.dispose();
  }

  void _git(int i) {
    _okuyucu.durdur();
    setState(() => _adim = i.clamp(0, _adimlar.length));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final sema = t.colorScheme;
    final bitti = _adim >= _adimlar.length;
    final simdi = bitti ? 'Oyun bitti. Aferin!' : _adimlar[_adim];
    final sonra = bitti || _adim + 1 >= _adimlar.length ? null : _adimlar[_adim + 1];
    final hiz = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.oyun.ad),
        actions: [
          IconButton(tooltip: 'Sayaç', onPressed: () => sayaciAc(context), icon: const Icon(Icons.timer_outlined)),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, kisit) {
            final yatay = kisit.maxWidth > kisit.maxHeight;
            final gorsel = ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 3 / 2,
                child: OyunGorseli(yol: widget.oyun.kapak, tamami: true),
              ),
            );
            final kartlar = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: bitti ? 'Bitti' : 'Adım ${_adim + 1} / ${_adimlar.length}',
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _adimlar.length; i++)
                          Container(
                            width: 14,
                            height: 14,
                            margin: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i <= _adim ? sema.primary : sema.surfaceContainerHighest,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: hiz,
                  child: _AdimKarti(
                    key: ValueKey(_adim),
                    etiket: bitti ? 'Bitti' : 'Şimdi',
                    metin: simdi,
                    renk: sema.primaryContainer,
                    yaziRengi: sema.onPrimaryContainer,
                    buyuk: true,
                  ),
                ),
                if (sonra != null) ...[
                  const SizedBox(height: 12),
                  _AdimKarti(
                    etiket: 'Sonra',
                    metin: sonra,
                    renk: sema.surfaceContainerHigh,
                    yaziRengi: sema.onSurfaceVariant,
                  ),
                ],
              ],
            );
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: yatay
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: gorsel),
                              const SizedBox(width: 20),
                              Expanded(child: kartlar),
                            ],
                          )
                        : Column(children: [gorsel, const SizedBox(height: 20), kartlar]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Önceki adım',
                        iconSize: 32,
                        style: IconButton.styleFrom(minimumSize: const Size(64, 64)),
                        onPressed: _adim == 0 ? null : () => _git(_adim - 1),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 12),
                      ListenableBuilder(
                        listenable: _okuyucu,
                        builder: (context, _) => IconButton.filledTonal(
                          tooltip: _okuyucu.okuyor ? 'Durdur' : 'Bu adımı sesli oku',
                          iconSize: 32,
                          style: IconButton.styleFrom(minimumSize: const Size(64, 64)),
                          onPressed: () => _okuyucu.okuyor ? _okuyucu.durdur() : _okuyucu.oku(simdi),
                          icon: Icon(_okuyucu.okuyor ? Icons.stop_rounded : Icons.volume_up_rounded),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size(64, 64)),
                          onPressed: bitti ? () => _git(0) : () => _git(_adim + 1),
                          icon: Icon(bitti ? Icons.replay_rounded : Icons.arrow_forward_rounded),
                          label: Text(bitti ? 'Baştan' : 'Sonraki'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AdimKarti extends StatelessWidget {
  const _AdimKarti({
    super.key,
    required this.etiket,
    required this.metin,
    required this.renk,
    required this.yaziRengi,
    this.buyuk = false,
  });

  final String etiket;
  final String metin;
  final Color renk;
  final Color yaziRengi;
  final bool buyuk;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      liveRegion: buyuk,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: renk, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiket.toUpperCase(), style: t.textTheme.labelLarge?.copyWith(color: yaziRengi, letterSpacing: 1.2)),
            const SizedBox(height: 6),
            Text(
              metin,
              style: (buyuk ? t.textTheme.headlineSmall : t.textTheme.titleMedium)?.copyWith(
                color: yaziRengi,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
