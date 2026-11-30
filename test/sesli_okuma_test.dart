import 'package:flutter_test/flutter_test.dart';
import 'package:hadigelbirlikteoynayalim/bilesenler/sesli_okuma.dart';

void main() {
  test('uzun metin 4000 karakteri aşmayan parçalara bölünür', () {
    final metin = List.filled(200, 'Bu bir deneme cümlesidir. ').join() + 'x' * 5000;
    final parcalar = SesliOkuyucu.parcala(metin);
    expect(parcalar.every((p) => p.length <= 4000), isTrue);
    expect(parcalar.join(), metin);
  });
}
