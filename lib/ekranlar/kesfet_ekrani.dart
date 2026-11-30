import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../bilesenler/filtre_paneli.dart';
import '../bilesenler/ortak.dart';
import '../bilesenler/rastgele_oyun.dart';
import '../veri/oyun.dart';
import '../veri/uygulama_durumu.dart';

class KesfetEkrani extends StatefulWidget {
  const KesfetEkrani({super.key});

  @override
  State<KesfetEkrani> createState() => _KesfetEkraniState();
}

class _KesfetEkraniState extends State<KesfetEkrani> {
  final _arama = TextEditingController();

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final durum = UygulamaKapsami.izle(context);
    final liste = durum.filtrelenmis;
    final t = Theme.of(context);
    final filtreli = durum.aktifFiltreSayisi > 0 || durum.arama.trim().isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: _Baslik(onRastgele: () => rastgeleOyunGoster(context, liste, filtreli: filtreli)),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: SearchBar(
                        controller: _arama,
                        hintText: 'Oyun ara…',
                        elevation: const WidgetStatePropertyAll(0),
                        backgroundColor: WidgetStatePropertyAll(t.colorScheme.surfaceContainerHigh),
                        leading: const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.search_rounded)),
                        trailing: [
                          if (durum.arama.isNotEmpty)
                            IconButton(
                              tooltip: 'Aramayı temizle',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _arama.clear();
                                durum.aramaYap('');
                              },
                            ),
                        ],
                        onChanged: durum.aramaYap,
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Badge(
                      isLabelVisible: durum.aktifFiltreSayisi > 0,
                      label: Text('${durum.aktifFiltreSayisi}'),
                      child: IconButton.filledTonal(
                        tooltip: 'Filtreler',
                        iconSize: 26,
                        style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                        onPressed: () => filtrePaneliniAc(context),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      durum.kitap == Kitap.ogretmen ? 'Öğrencimin ihtiyacı' : 'Çocuğumun ihtiyacı',
                      style: t.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const DestekAlaniSecici(),
                  ],
                ),
              ),
            ),
            if (durum.kategori case final k?)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(label: Text(k), onDeleted: () => durum.kategoriSec(null)),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  filtreli ? '${liste.length} oyun bulundu' : 'Tüm oyunlar (${liste.length})',
                  style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
            if (liste.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: BosDurum(
                  ikon: Icons.search_off_rounded,
                  baslik: 'Uygun oyun bulunamadı',
                  aciklama: 'Aramanızı ya da filtreleri değiştirerek tekrar deneyin.',
                  eylem: FilledButton.tonal(
                    onPressed: () {
                      _arama.clear();
                      durum.aramaYap('');
                      durum.filtreleriTemizle();
                    },
                    child: const Text('Filtreleri temizle'),
                  ),
                ),
              )
            else
              OyunIzgarasi(oyunlar: liste, kaynak: 'kesfet'),
          ],
        ),
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  const _Baslik({required this.onRastgele});

  final VoidCallback onRastgele;

  @override
  Widget build(BuildContext context) {
    final ust = MediaQuery.paddingOf(context).top;
    final kitap = UygulamaKapsami.izle(context).kitap;
    const baslikStili = TextStyle(
      fontFamily: 'Nunito',
      fontWeight: FontWeight.w900,
      fontSize: 30,
      height: 1.1,
      color: Colors.white,
    );
    return Container(
      padding: EdgeInsets.fromLTRB(20, ust + 20, 16, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF2F6F68),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: const Text('Hadi Gel\nBirlikte Oynayalım', style: baslikStili)),
                const SizedBox(height: 6),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<Kitap>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      foregroundColor: Colors.white,
                      selectedForegroundColor: const Color(0xFF1F4D48),
                      selectedBackgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    segments: const [
                      ButtonSegment(
                        value: Kitap.aile,
                        icon: Icon(Icons.family_restroom_rounded),
                        label: Text('Aile'),
                        tooltip: 'Aileler için oyunlar',
                      ),
                      ButtonSegment(
                        value: Kitap.ogretmen,
                        icon: Icon(Icons.school_rounded),
                        label: Text('Öğretmen'),
                        tooltip: 'Öğretmenler için oyunlar',
                      ),
                    ],
                    selected: {kitap ?? Kitap.aile},
                    onSelectionChanged: (s) => UygulamaKapsami.oku(context).kitapSec(s.first),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFF3E3B5),
                    foregroundColor: const Color(0xFF3B2A00),
                  ),
                  onPressed: onRastgele,
                  icon: const Icon(Icons.lightbulb_rounded),
                  label: const Text('Bana Bir Oyun Öner'),
                ),
              ],
            ),
          ),
          SvgPicture.asset('assets/images/marka/bloklar.svg', height: 120, excludeFromSemantics: true),
        ],
      ),
    );
  }
}
