import 'package:flutter/material.dart';

import '../bilesenler/ortak.dart';
import '../veri/uygulama_durumu.dart';

class FavorilerEkrani extends StatelessWidget {
  const FavorilerEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriler = UygulamaKapsami.izle(context).favoriOyunlar;
    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Favorilerim')),
        if (favoriler.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: BosDurum(
              ikon: Icons.favorite_border_rounded,
              baslik: 'Henüz favori oyununuz yok',
              aciklama: 'Beğendiğiniz oyunlardaki kalp simgesine dokunarak onları buraya ekleyebilirsiniz.',
            ),
          )
        else
          OyunIzgarasi(oyunlar: favoriler, kaynak: 'favori'),
      ],
    );
  }
}
