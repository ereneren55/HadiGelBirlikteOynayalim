import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../paylas.dart';
import '../veri/uygulama_durumu.dart';
import 'rol_secim_ekrani.dart';

class HakkindaEkrani extends StatelessWidget {
  const HakkindaEkrani({super.key});

  static const _metin =
      'Uygulamamız, Millî Eğitim Bakanlığının 2026-2027 eğitim öğretim yılını "Maarifin Kalbinde Oyun Yılı" '
      "ilan ederek yayımladığı Türkiye Oyun Politika Belgesi ve Eylem Planı'nın her çocuğun oyuna katılımını "
      'destekleme ve aile katılımını güçlendirme hedeflerini de desteklemektedir. Oyunlar ve uyarlamalar, '
      'Özel Eğitimde Oyun aile ve öğretmen kitaplarından alınmıştır.';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final durum = UygulamaKapsami.izle(context);
    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Hakkında')),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/images/marka/okul_logo.png',
                              height: 120,
                              semanticLabel: '$okulAdi logosu',
                            ),
                            const SizedBox(height: 16),
                            Semantics(
                              header: true,
                              child: Text(okulAdi, textAlign: TextAlign.center, style: t.textTheme.titleLarge),
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                'assets/images/marka/eren.jpg',
                                width: 220,
                                fit: BoxFit.cover,
                                semanticLabel: 'Uygulamayı geliştiren öğretmen',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(_metin, style: t.textTheme.bodyLarge, textAlign: TextAlign.justify),
                            const SizedBox(height: 20),
                            Image.asset(
                              'assets/images/marka/maarifin_kalbinde_oyun.png',
                              height: 96,
                              semanticLabel: 'Maarifin Kalbinde Oyun',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                            child: Text('Kullanım ve erişilebilirlik', style: t.textTheme.titleMedium),
                          ),
                          ListTile(
                            leading: Icon(durum.kitap?.ikon ?? Icons.menu_book_rounded),
                            title: const Text('Oyun kitabı'),
                            subtitle: Text(durum.kitap?.ad ?? 'Seçilmedi'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                Navigator.of(context)
                                    .push(MaterialPageRoute<void>(builder: (_) => const RolSecimEkrani())),
                          ),
                          SwitchListTile(
                            secondary: const Icon(Icons.text_increase_rounded),
                            title: const Text('Büyük yazı'),
                            value: durum.buyukYazi,
                            onChanged: durum.buyukYaziDegistir,
                          ),
                          SwitchListTile(
                            secondary: const Icon(Icons.contrast_rounded),
                            title: const Text('Yüksek kontrast'),
                            value: durum.yuksekKontrast,
                            onChanged: durum.yuksekKontrastDegistir,
                          ),
                          SwitchListTile(
                            secondary: const Icon(Icons.motion_photos_off_rounded),
                            title: const Text('Hareketleri azalt'),
                            subtitle: const Text('Açılış ve geçiş animasyonlarını kapatır'),
                            value: durum.hareketiAzalt,
                            onChanged: durum.hareketiAzaltDegistir,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.share_rounded),
                            title: const Text('Uygulamayı paylaş'),
                            onTap: () => uygulamayiPaylas(context),
                          ),
                          ListTile(
                            leading: const Icon(Icons.privacy_tip_outlined),
                            title: const Text('Gizlilik politikası'),
                            trailing: const Icon(Icons.open_in_new_rounded),
                            onTap: () =>
                                launchUrl(Uri.parse(gizlilikPolitikasiLinki), mode: LaunchMode.externalApplication),
                          ),
                          const ListTile(
                            leading: Icon(Icons.info_outline_rounded),
                            title: Text('Sürüm'),
                            trailing: Text(uygulamaSurumu),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
