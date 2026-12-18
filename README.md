# Calora — AI Kalori, Su, Aralıklı Oruç & Pro GPS Koşu (Android / Flutter)

**Calora**, Türkiye, Avrupa ve ABD/Global kullanıcılar için geliştirilmiş, bilimsel enerji harcaması (**2024 Adult Compendium of Physical Activities** + **ACSM Eğim/Koşu Denklemleri**) ve kültürlerarası besin veritabanı (**TürKomp + USDA + EFSA + OpenFoodFacts**) üzerine kurulu modern bir mobil sağlık & koşu uygulamasıdır.

## Öne Çıkan Özellikler (11 Ekran)
1. **Kişisel Plan & Hedef Sihirbazı:** Ad, mevcut kilo, hedef kilo ve boya göre Mifflin-St Jeor bazal metabolizma, makro dağılımı, su hedefi (`kg × 33ml`) ve tahmini hedef haftası.
2. **Ana Sayfa:** Günün saatine göre otomatik selamlama (*Günaydın / Tünaydın / İyi akşamlar / İyi geceler*), sağ üstte Profil avatarı, Kalori Halkası, Hızlı Koşu, Su & Oruç kartları, canlı Öğün Listesi (`Geri Al` destekli).
3. **Kültürlerarası Besin & Öğün Arama:** 185+ çevrimdışı TR/EU/US besin (tüm meyveler, sebzeler, çay/kahve/içecekler, ekmekler, Türk & Avrupa ev yemekleri, kahvaltılıklar, et/balık, kuruyemiş & tatlılar) + Porsiyon/Gram seçici + canlı **OpenFoodFacts (3M+ ürün)** çevrimiçi arama.
4. **Akıllı GPS Koşu, Yürüyüş & Bisiklet (%100 Reklamsız):** Gerçek Android GPS (`geolocator`), Haversine mesafe, anlık hız + eğim bazlı 2024 MET/ACSM **Aktif (Net) ve Toplam Kalori**, taktik rota haritası, Tempo & Rakım grafiği.
5. **Koşu Kilit Ekranı (%100 Reklamsız):**
   - **Cep Kilidi (OLED `#060908`):** Dev canlı kronometre, yüksek kontrastlı telemetri, yoğunluk bölgesi ve kaydırarak kilit açma (*Slide-to-Unlock*).
   - **Kilit Ekranı Widget Önizleme:** Canlı süre, 5K ilerleme çubuğu ve tek tıkla Duraklat / Koşuyu Aç.
6. **AI Yemek Tarayıcı:** Gerçek Android kamera/galeri desteği, animasyonlu tarama vizörü ve ödüllü video akışı.
7. **Su & Hidrasyon Merkezi:** Animasyonlu su dalgası küresi, sessiz titreşimli (haptic) ekleme ve 7 günlük grafik.
8. **Aralıklı Oruç:** `14:10 / 16:8 / 18:6 / 20:4` protokol rehberi, canlı dairesel sayaç ve 4 metabolik faz.
9. **Analiz & 2024 MET Rehberi:** Haftalık kalori grafiği, makro donut, kilo eğrisi, 14 günlük ısı haritası ve kullanıcının kendi kilosuna özel 30 dk yürüyüş/koşu yakım tablosu.
10. **Calora Pro Paywall:** Bölgesel PPP fiyatlandırma (`TR ₺`, `EU €`, `US $`).
11. **Profil & Ayarlar:** Otomatik cihaz dili algılama + TR/EU/US değiştirme, Koyu/Açık tema, Metrik/Imperial birimler, bildirimler.

## Android APK Derleme

### Yerel Derleme
```bash
flutter pub get
flutter test
flutter build apk --release
# Çıktı: build/app/outputs/flutter-apk/app-release.apk
```

### GitHub Actions Otomatik APK Derleme
`.github/workflows/android-apk.yml` her `push` işleminde otomatik olarak testleri çalıştırır ve **Actions → Artifacts → `Calora-Android-Release-APK`** altında doğrudan telefona kurulabilir APK dosyasını üretir.
