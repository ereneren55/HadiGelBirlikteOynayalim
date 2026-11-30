import 'package:flutter/material.dart';

import '../bilesenler/ortak.dart';
import '../bilesenler/sayac.dart';
import '../bilesenler/sesli_okuma.dart';
import '../paylas.dart';
import '../tema.dart';
import '../veri/oyun.dart';
import '../veri/uygulama_durumu.dart';
import 'cocuga_goster_ekrani.dart';

void oyunuAc(BuildContext context, Oyun oyun, {required String kaynak}) =>
    oyunuAcGezginle(Navigator.of(context), oyun, kaynak: kaynak);

void oyunuAcGezginle(NavigatorState gezgin, Oyun oyun, {required String kaynak}) {
  gezgin.push(
    MaterialPageRoute<void>(
      builder: (_) => OyunDetayEkrani(oyun: oyun, heroEtiketi: '$kaynak-${oyun.id}'),
    ),
  );
}

class OyunDetayEkrani extends StatefulWidget {
  const OyunDetayEkrani({super.key, required this.oyun, required this.heroEtiketi});

  final Oyun oyun;
  final String heroEtiketi;

  @override
  State<OyunDetayEkrani> createState() => _OyunDetayEkraniState();
}

class _OyunDetayEkraniState extends State<OyunDetayEkrani> {
  final _okuyucu = SesliOkuyucu.ornek;

  @override
  void dispose() {
    _okuyucu.durdur();
    super.dispose();
  }

  String _okunacakMetin(Oyun o, Set<DestekAlani> alanlar) {
    final aile = o.kitap == Kitap.aile;
    final b = StringBuffer('${o.ad}. ')
      ..write('${aile ? 'Neye yardım eder' : 'Amaç'}: ${o.amac}. ')
      ..write('${aile ? 'Neye ihtiyacınız var' : 'Materyaller'}: ${o.materyaller}. ')
      ..write('Nasıl oynanır: ${o.oynanis} ');
    if (o.kolaylastir != null) b.write('Kolaylaştırın: ${o.kolaylastir} ');
    if (o.zorlastir != null) b.write('Zorlaştırın: ${o.zorlastir} ');
    if (o.oneriler.isNotEmpty) b.write('Uygulama önerileri: ${o.oneriler.join(' ')} ');
    if (o.dikkat != null) b.write('Dikkat: ${o.dikkat} ');
    for (final a in DestekAlani.values) {
      if (!alanlar.contains(a)) continue;
      if (o.uyarlamalar[a] case final u?) {
        b.write('${a.ad} için uyarlama. Materyal: ${u.materyal} Uygulama: ${u.uygulama} ');
      }
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final oyun = widget.oyun;
    final t = Theme.of(context);
    final durum = UygulamaKapsami.izle(context);
    final alanlar = durum.destekAlanlari;
    final aile = oyun.kitap == Kitap.aile;
    final genislik = MediaQuery.sizeOf(context).width;
    final dugmeStili = IconButton.styleFrom(
      backgroundColor: t.colorScheme.surface.withValues(alpha: .92),
      foregroundColor: t.colorScheme.onSurface,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: (genislik / 1.5).clamp(220, 440),
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton(
                style: dugmeStili,
                tooltip: 'Geri',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.maybePop(context),
              ),
            ),
            actions: [
              FavoriDugmesi(oyun: oyun, kaplama: true),
              Builder(
                builder: (c) => IconButton(
                  style: dugmeStili,
                  tooltip: 'Paylaş',
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => oyunuPaylas(c, oyun),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.heroEtiketi,
                child: Semantics(
                  image: true,
                  label: '${oyun.ad} oyununun kitaptaki çizimi',
                  child: OyunGorseli(yol: oyun.kapak, tamami: true),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            sliver: SliverList.list(
              children: [
                Semantics(header: true, child: Text(oyun.ad, style: t.textTheme.headlineMedium)),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: oyunEtiketleri(oyun)),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => CocugaGosterEkrani(oyun: oyun), fullscreenDialog: true),
                  ),
                  icon: const Icon(Icons.slideshow_rounded),
                  label: const Text('Adım Adım Oyna'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ListenableBuilder(
                        listenable: _okuyucu,
                        builder: (context, _) => OutlinedButton.icon(
                          onPressed: () =>
                              _okuyucu.okuyor ? _okuyucu.durdur() : _okuyucu.oku(_okunacakMetin(oyun, alanlar)),
                          icon: Icon(_okuyucu.okuyor ? Icons.stop_rounded : Icons.volume_up_rounded),
                          label: Text(_okuyucu.okuyor ? 'Durdur' : 'Sesli Oku'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => sayaciAc(context),
                        icon: const Icon(Icons.timer_outlined),
                        label: const Text('Sayaç'),
                      ),
                    ),
                  ],
                ),
                for (final a in DestekAlani.values)
                  if (alanlar.contains(a) && oyun.uyarlamalar[a] != null) ...[
                    const SizedBox(height: 16),
                    _UyarlamaKarti(alan: a, uyarlama: oyun.uyarlamalar[a]!, vurgulu: true),
                  ],
                _Bolum(ikon: Icons.flag_rounded, baslik: aile ? 'Neye Yardım Eder?' : 'Amaç', metin: oyun.amac),
                _Bolum(
                  ikon: Icons.inventory_2_rounded,
                  baslik: aile ? 'Neye İhtiyacınız Var?' : 'Materyaller',
                  metin: oyun.materyaller,
                ),
                _Bolum(
                  ikon: Icons.directions_run_rounded,
                  baslik: aile ? 'Nasıl Oynarız?' : 'Nasıl Oynanır?',
                  metin: oyun.oynanis,
                ),
                if (oyun.kolaylastir case final k?)
                  _Bolum(ikon: Icons.south_rounded, baslik: 'Kolaylaştırın', metin: k, renk: Renkler.yesil),
                if (oyun.zorlastir case final z?)
                  _Bolum(ikon: Icons.north_rounded, baslik: 'Zorlaştırın', metin: z, renk: Renkler.turuncu),
                if (oyun.oneriler.isNotEmpty)
                  _Bolum(ikon: Icons.tips_and_updates_rounded, baslik: 'Uygulama Önerileri', maddeler: oyun.oneriler),
                if (oyun.dikkat case final d?)
                  _Bolum(ikon: Icons.warning_amber_rounded, baslik: 'Dikkat', metin: d, renk: Renkler.kirmizi),
                const SizedBox(height: 28),
                if (alanlar.isEmpty) ...[
                  Semantics(
                    header: true,
                    child: Text('Destek Alanına Göre Uyarlamalar', style: t.textTheme.titleLarge),
                  ),
                  for (final a in DestekAlani.values)
                    if (oyun.uyarlamalar[a] != null) ...[
                      const SizedBox(height: 12),
                      _UyarlamaKarti(alan: a, uyarlama: oyun.uyarlamalar[a]!, vurgulu: true),
                    ],
                ] else
                  Card(
                    child: ExpansionTile(
                      shape: const Border(),
                      leading: const Icon(Icons.diversity_1_rounded),
                      title: Text('Diğer destek alanları', style: t.textTheme.titleMedium),
                      childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      children: [
                        for (final a in DestekAlani.values)
                          if (!alanlar.contains(a) && oyun.uyarlamalar[a] != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _UyarlamaKarti(alan: a, uyarlama: oyun.uyarlamalar[a]!),
                            ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  'Kaynak: Özel Eğitimde Oyun – ${aile ? 'Aileler' : 'Öğretmenler'} İçin Oyun Kitabı, s. ${oyun.sayfa}',
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bolum extends StatelessWidget {
  const _Bolum({required this.ikon, required this.baslik, this.metin, this.maddeler, this.renk});

  final IconData ikon;
  final String baslik;
  final String? metin;
  final List<String>? maddeler;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final r = renk ?? t.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Row(
              children: [
                Icon(ikon, color: r, size: 26),
                const SizedBox(width: 10),
                Expanded(child: Text(baslik, style: t.textTheme.titleLarge)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (metin != null) Text(metin!, style: t.textTheme.bodyLarge),
          for (final m in maddeler ?? const <String>[])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 10, right: 10),
                    child: Icon(Icons.circle, size: 8, color: r),
                  ),
                  Expanded(child: Text(m, style: t.textTheme.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _UyarlamaKarti extends StatelessWidget {
  const _UyarlamaKarti({required this.alan, required this.uyarlama, this.vurgulu = false});

  final DestekAlani alan;
  final Uyarlama uyarlama;
  final bool vurgulu;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final icerik = [
      for (final (b, m) in [('Materyal uyarlaması', uyarlama.materyal), ('Uygulama uyarlaması', uyarlama.uygulama)])
        if (m.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b, style: t.textTheme.titleMedium?.copyWith(color: alan.renk)),
                const SizedBox(height: 4),
                Text(m, style: t.textTheme.bodyLarge),
              ],
            ),
          ),
    ];
    final ikon = CircleAvatar(
      backgroundColor: alan.renk.withValues(alpha: .16),
      child: Icon(alan.ikon, color: alan.renk),
    );
    if (vurgulu) {
      return Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: ikon,
              title: Text(alan.ad, style: t.textTheme.titleMedium),
            ),
            ...icerik,
          ],
        ),
      );
    }
    return Card(
      child: ExpansionTile(
        leading: ikon,
        shape: const Border(),
        title: Text(alan.ad, style: t.textTheme.titleMedium),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: icerik,
      ),
    );
  }
}
