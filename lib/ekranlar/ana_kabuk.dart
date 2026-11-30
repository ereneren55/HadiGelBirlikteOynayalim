import 'package:flutter/material.dart';

import '../veri/uygulama_durumu.dart';
import 'favoriler_ekrani.dart';
import 'hakkinda_ekrani.dart';
import 'kesfet_ekrani.dart';
import 'rehber_ekrani.dart';

class AnaKabuk extends StatefulWidget {
  const AnaKabuk({super.key});

  @override
  State<AnaKabuk> createState() => _AnaKabukState();
}

class _AnaKabukState extends State<AnaKabuk> {
  int _sekme = 0;

  @override
  Widget build(BuildContext context) {
    final favoriSayisi = UygulamaKapsami.izle(context).favoriOyunlar.length;
    Widget rozet(IconData ikon) =>
        Badge(isLabelVisible: favoriSayisi > 0, label: Text('$favoriSayisi'), child: Icon(ikon));
    return Scaffold(
      body: IndexedStack(
        index: _sekme,
        children: const [KesfetEkrani(), FavorilerEkrani(), RehberEkrani(), HakkindaEkrani()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _sekme,
        onDestinationSelected: (i) => setState(() => _sekme = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.toys_outlined),
            selectedIcon: Icon(Icons.toys_rounded),
            label: 'Oyunlar',
          ),
          NavigationDestination(
            icon: rozet(Icons.favorite_border_rounded),
            selectedIcon: rozet(Icons.favorite_rounded),
            label: 'Favoriler',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Rehber',
          ),
          const NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded),
            label: 'Hakkında',
          ),
        ],
      ),
    );
  }
}
