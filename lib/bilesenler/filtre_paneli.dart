import 'package:flutter/material.dart';

import '../veri/oyun.dart';
import '../veri/uygulama_durumu.dart';

Future<void> filtrePaneliniAc(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _FiltrePaneli(),
  );
}

/// Destek alanını seçmek için büyük, ikonlu çipler.
class DestekAlaniSecici extends StatelessWidget {
  const DestekAlaniSecici({super.key});

  @override
  Widget build(BuildContext context) {
    final durum = UygulamaKapsami.izle(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Hepsini göster'),
          selected: durum.destekAlani == null,
          onSelected: (_) => durum.destekAlaniSec(null),
        ),
        for (final a in DestekAlani.values)
          ChoiceChip(
            avatar: Icon(a.ikon, size: 20),
            label: Text(a.kisaAd),
            tooltip: a.ad,
            selected: durum.destekAlani == a,
            onSelected: (_) => durum.destekAlaniSec(durum.destekAlani == a ? null : a),
          ),
      ],
    );
  }
}

class _FiltrePaneli extends StatelessWidget {
  const _FiltrePaneli();

  @override
  Widget build(BuildContext context) {
    final durum = UygulamaKapsami.izle(context);
    final t = Theme.of(context);
    final sonuc = durum.filtrelenmis.length;

    Widget baslik(String metin, [String? alt]) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(metin, style: t.textTheme.titleMedium),
          if (alt != null) Text(alt, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Filtreler', style: t.textTheme.headlineSmall),
          baslik(
            durum.kitap == Kitap.ogretmen ? 'Öğrencimin ihtiyacı' : 'Çocuğumun ihtiyacı',
            'Seçtiğiniz alanın uyarlamaları oyun sayfasında öne çıkar.',
          ),
          const DestekAlaniSecici(),
          baslik(durum.kitap == Kitap.ogretmen ? 'Gelişim alanı' : 'Oyun grubu'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Hepsi'),
                selected: durum.kategori == null,
                onSelected: (_) => durum.kategoriSec(null),
              ),
              for (final k in durum.kategoriler)
                ChoiceChip(label: Text(k), selected: durum.kategori == k, onSelected: (_) => durum.kategoriSec(k)),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(sonuc == 0 ? 'Uygun oyun bulunamadı' : '$sonuc oyunu göster'),
            ),
          ),
        ],
      ),
    );
  }
}
