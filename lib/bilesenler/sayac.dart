import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Kitaplardaki 5–10 dakikalık oyun süresi için sessiz, görsel bir sayaç.
Future<void> sayaciAc(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _Sayac(),
  );
}

class _Sayac extends StatefulWidget {
  const _Sayac();

  @override
  State<_Sayac> createState() => _SayacState();
}

class _SayacState extends State<_Sayac> {
  static const _secenekler = [3, 5, 10];
  int _dakika = 5;
  int _kalan = 0;
  Timer? _zamanlayici;

  @override
  void dispose() {
    _zamanlayici?.cancel();
    super.dispose();
  }

  void _baslat() {
    _zamanlayici?.cancel();
    final bitis = DateTime.now().add(Duration(minutes: _dakika));
    setState(() => _kalan = _dakika * 60);
    _zamanlayici = Timer.periodic(const Duration(milliseconds: 500), (z) {
      final kalan = (bitis.difference(DateTime.now()).inMilliseconds / 1000).ceil().clamp(0, _dakika * 60);
      if (kalan != _kalan) setState(() => _kalan = kalan);
      if (_kalan <= 0) {
        z.cancel();
        setState(() {});
        HapticFeedback.mediumImpact();
      }
    });
  }

  void _durdur() {
    _zamanlayici?.cancel();
    setState(() => _kalan = 0);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final calisiyor = _zamanlayici?.isActive ?? false;
    final bitti = !calisiyor && _zamanlayici != null && _kalan <= 0;
    final toplam = _dakika * 60;
    final oran = calisiyor ? _kalan / toplam : (bitti ? 0.0 : 1.0);
    final dk = (_kalan ~/ 60).toString();
    final sn = (_kalan % 60).toString().padLeft(2, '0');
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Oyun süresi', style: t.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Renkli alan azaldıkça oyunun bitmesine az kalmıştır. Sayaç ses çıkarmaz.',
            style: t.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            label: bitti ? 'Süre bitti' : (calisiyor ? '$dk dakika $sn saniye kaldı' : '$_dakika dakika'),
            child: SizedBox.square(
              dimension: 220,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: oran,
                    strokeWidth: 22,
                    strokeCap: StrokeCap.round,
                    backgroundColor: t.colorScheme.surfaceContainerHighest,
                  ),
                  Center(
                    child: ExcludeSemantics(
                      child: Text(
                        bitti ? 'Bitti' : (calisiyor ? '$dk:$sn' : '$_dakika dk'),
                        style: t.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (!calisiyor)
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [for (final d in _secenekler) ButtonSegment(value: d, label: Text('$d dk'))],
              selected: {_dakika},
              onSelectionChanged: (s) => setState(() {
                _dakika = s.first;
                _zamanlayici = null;
              }),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: calisiyor
                ? OutlinedButton.icon(
                    onPressed: _durdur,
                    icon: const Icon(Icons.stop_rounded),
                    label: const Text('Durdur'),
                  )
                : FilledButton.icon(
                    onPressed: _baslat,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(bitti ? 'Yeniden başlat' : 'Başlat'),
                  ),
          ),
        ],
      ),
    );
  }
}
