import 'dart:math';

import 'package:flutter/material.dart';

import '../ekranlar/oyun_detay_ekrani.dart';
import '../veri/oyun.dart';
import 'ortak.dart';

Future<void> rastgeleOyunGoster(BuildContext context, List<Oyun> havuz, {bool filtreli = false}) async {
  if (havuz.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Seçili filtrelere uygun oyun yok. Filtreleri değiştirip tekrar deneyin.')),
    );
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RastgeleOyun(havuz: havuz, filtreli: filtreli),
  );
}

class _RastgeleOyun extends StatefulWidget {
  const _RastgeleOyun({required this.havuz, required this.filtreli});

  final List<Oyun> havuz;
  final bool filtreli;

  @override
  State<_RastgeleOyun> createState() => _RastgeleOyunState();
}

class _RastgeleOyunState extends State<_RastgeleOyun> {
  final _rastgele = Random();
  late Oyun _secili = widget.havuz[_rastgele.nextInt(widget.havuz.length)];

  void _yenidenSec() {
    if (widget.havuz.length < 2) return;
    Oyun yeni;
    do {
      yeni = widget.havuz[_rastgele.nextInt(widget.havuz.length)];
    } while (yeni.id == _secili.id);
    setState(() => _secili = yeni);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bugün bunu oynayın!', style: t.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            widget.filtreli
                ? 'Filtrelerine uyan ${widget.havuz.length} oyun arasından seçildi.'
                : '${widget.havuz.length} oyun arasından seçildi.',
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(a), child: c),
            ),
            child: Column(
              key: ValueKey(_secili.id),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: OyunGorseli(yol: _secili.kapak, tamami: true),
                  ),
                ),
                const SizedBox(height: 14),
                Text(_secili.ad, style: t.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: oyunEtiketleri(_secili)),
                const SizedBox(height: 10),
                Text(_secili.amac, maxLines: 3, overflow: TextOverflow.ellipsis, style: t.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.havuz.length < 2 ? null : _yenidenSec,
                  icon: const Icon(Icons.casino_rounded),
                  label: const Text('Başka Seç'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    final gezgin = Navigator.of(context);
                    gezgin.pop();
                    oyunuAcGezginle(gezgin, _secili, kaynak: 'rastgele');
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Oyuna Git'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
