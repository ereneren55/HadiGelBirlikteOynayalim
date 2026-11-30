# Hadi Gel Birlikte Oynayalım

Özel eğitim gerektiren çocuklarla oynanabilecek oyunları aileler ve öğretmenler için bir araya getiren Flutter uygulaması. Gündoğan Fahriye Ilıcak MTAL tarafından geliştirilmiştir.

- 58 oyun: “Özel Eğitimde Oyun” Aileler İçin (28) ve Öğretmenler İçin (30) kitapları
- Her oyunda 6 destek alanına (görme, işitme, bedensel, otizm, DEHB, zihinsel) göre materyal ve uygulama uyarlamaları
- Adım Adım Oyna (Şimdi–Sonra adım kartları), Sesli Oku, sessiz görsel sayaç
- Büyük yazı, yüksek kontrast, hareketleri azaltma; hesap, reklam ve internet gerektirmez

## Geliştirme

```bash
flutter pub get
flutter analyze
flutter build appbundle --release
```

Simge ve açılış görselleri: `pip install cairosvg && python3 tasarim/logo_uret.py && dart run flutter_launcher_icons && dart run flutter_native_splash:create`

Oyun verisi: `assets/data/oyunlar.json`, çizimler: `assets/images/oyunlar/`.

Gizlilik politikası (GitHub Pages, `docs/`): https://ereneren55.github.io/HadiGelBirlikteOynayalim/gizlilik-politikasi.html
