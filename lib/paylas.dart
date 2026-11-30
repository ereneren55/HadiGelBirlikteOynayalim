import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import 'veri/oyun.dart';

const uygulamaAdi = 'Hadi Gel Birlikte Oynayalım';
const okulAdi = 'Gündoğan Fahriye Ilıcak MTAL';
const uygulamaKimligi = 'tr.k12.meb.gundoganfimtal.hadigelbirlikteoynayalim';
const playStoreLinki = 'https://play.google.com/store/apps/details?id=$uygulamaKimligi';
const uygulamaSurumu = '1.0.0';
const gizlilikPolitikasiLinki = 'https://ereneren55.github.io/HadiGelBirlikteOynayalim/gizlilik-politikasi.html';

Rect? _konum(BuildContext context) {
  final kutu = context.findRenderObject() as RenderBox?;
  if (kutu == null || !kutu.hasSize) return null;
  return kutu.localToGlobal(Offset.zero) & kutu.size;
}

Future<void> oyunuPaylas(BuildContext context, Oyun oyun) {
  final metin = StringBuffer()
    ..writeln('"${oyun.ad}" oyununu birlikte oynayalım mı?')
    ..writeln()
    ..writeln(oyun.amac)
    ..writeln()
    ..writeln('Gerekenler: ${oyun.materyaller}')
    ..writeln()
    ..writeln('Özel eğitimde oyun rehberi $uygulamaAdi uygulamasında:')
    ..write(playStoreLinki);
  return SharePlus.instance.share(
    ShareParams(text: metin.toString(), subject: oyun.ad, sharePositionOrigin: _konum(context)),
  );
}

Future<void> uygulamayiPaylas(BuildContext context) {
  return SharePlus.instance.share(
    ShareParams(
      text: 'Aileler ve öğretmenler için özel eğitimde oyun rehberi: $uygulamaAdi\n$playStoreLinki',
      subject: uygulamaAdi,
      sharePositionOrigin: _konum(context),
    ),
  );
}
