import 'package:flutter/material.dart';

import '../veri/oyun.dart';
import '../veri/uygulama_durumu.dart';

/// Hakkında'dan açılan oyun kitabı seçimi; ilk açılışta aynı kartlar açılış ekranında gösterilir.
class RolSecimEkrani extends StatelessWidget {
  const RolSecimEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final durum = UygulamaKapsami.izle(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Oyun kitabını değiştir')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                Text(
                  'Size uygun oyunları gösterebilmemiz için seçin.',
                  style: t.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                for (final k in Kitap.values) ...[
                  SecimKarti(
                    kitap: k,
                    secili: durum.kitap == k,
                    onTap: () async {
                      await durum.kitapSec(k);
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SecimKarti extends StatelessWidget {
  const SecimKarti({super.key, required this.kitap, required this.secili, required this.onTap});

  final Kitap kitap;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sema = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: secili,
      child: Card(
        color: secili ? sema.primaryContainer : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: sema.primary,
                  child: Icon(kitap.ikon, size: 34, color: sema.onPrimary),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kitap.ad, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(kitap.aciklama, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
