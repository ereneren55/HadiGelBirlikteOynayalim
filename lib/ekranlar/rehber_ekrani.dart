import 'package:flutter/material.dart';

import '../veri/rehber.dart';
import '../veri/uygulama_durumu.dart';

const _ikonlar = {
  'mail': Icons.mail_rounded,
  'home': Icons.home_rounded,
  'park': Icons.park_rounded,
  'tips': Icons.lightbulb_rounded,
  'help': Icons.pan_tool_rounded,
  'build': Icons.handyman_rounded,
};

class RehberEkrani extends StatelessWidget {
  const RehberEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final bolumler = UygulamaKapsami.izle(context).rehber;
    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Rehber')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.separated(
            itemCount: bolumler.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _BolumKarti(bolum: bolumler[i]),
          ),
        ),
      ],
    );
  }
}

class _BolumKarti extends StatelessWidget {
  const _BolumKarti({required this.bolum});

  final RehberBolumu bolum;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _BolumEkrani(bolum: bolum))),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: t.colorScheme.primaryContainer,
                child: Icon(_ikonlar[bolum.ikon] ?? Icons.menu_book_rounded, color: t.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(bolum.baslik, style: t.textTheme.titleMedium)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _BolumEkrani extends StatelessWidget {
  const _BolumEkrani({required this.bolum});

  final RehberBolumu bolum;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget kart(String baslik, List<(String?, String)> satirlar) => Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(baslik, style: t.textTheme.titleLarge)),
            for (final (etiket, metin) in satirlar) ...[
              const SizedBox(height: 8),
              if (etiket != null) Text(etiket, style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.primary)),
              Text(metin, style: t.textTheme.bodyLarge),
            ],
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(bolum.baslik)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final m in bolum.maddeler) ...[
            kart(m.baslik, [(null, m.metin)]),
            const SizedBox(height: 12),
          ],
          for (final o in bolum.oyuncaklar) ...[
            kart(o.ad, [('Malzemeler', o.malzeme), ('Nasıl yapılır?', o.yapilis), ('Nasıl oynanır?', o.oyun)]),
            const SizedBox(height: 12),
          ],
          for (final p in bolum.metin)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
              child: Text(p, style: t.textTheme.bodyLarge),
            ),
        ],
      ),
    );
  }
}
