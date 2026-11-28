# Gereksinim önerisi: Reklam (KB-037)

Ürün sahibi 2026-11-28'de reklamla gelir kararını verdi ("Ekleyelim"). Gereksinim dokümanında (Rev1) reklam yoktur; gelir modeli Bölüm 10'da açık konudur, affiliate kapsam dışıdır. Aşağıdaki davranışlar uygulandı ve testlidir. Kod ve testler KB-037'ye bağlıdır; ürün sahibi dokümana eklerken kimlik verir, test adları güncellenir.

| Öneri | Davranış | Karar | Test |
| --- | --- | --- | --- |
| R-1 Uzaktan açma | Reklam `ads` özellik bayrağıyla açılır; bayrak yoksa kapalı (KHV-ARC-006). Ürün sahibinin AdMob kimlikleri girilene kadar kapalı. | Claude önerisi | `ads_test.dart` |
| R-2 Açık rıza | Her ülkede uygulamanın kendi rıza kartı: "İzin ver" / "İzin verme" eşit bileşen ve vurgu, önceden seçili değil (KHV-HMI-039). Rıza yoksa SDK çalışmaz, reklam istenmez (KHV-NFR-034, KVKK md. 5 ve 9: yurtdışı aktarım). | Claude önerisi (KVKK) | `ads_test.dart` |
| R-3 Bölgesel rıza | İzin verilince Google UMP: AB/İngiltere/İsviçre GDPR onayı (TCF), ABD eyaletleri itiraz mesajı, iOS ATT. UMP reklama izin vermezse reklam yüklenmez. Gereken bölgede "Google reklam tercihleri" Ayarlar'dan açılır. | Google politikası | `ads_test.dart` |
| R-4 Zamanlama | Rıza ilk açılışta sorulmaz; kurulumdan ilk rehberli demlemeye en fazla 3 ekran reklamsız ve sorusuz kalır (KHV-HMI-038). Rıza kartı yalnız reklam alanı olan sayfada, kurulum bittikten sonra, sayfanın içinde (açılır pencere değil) görünür. | Claude önerisi | `ads_test.dart` |
| R-5 Yerleşim | Yalnız ana ekran tarif listesinin sonunda ve Anılar listesinin sonunda tek uyarlanabilir banner, "Reklam" etiketiyle. Boş Anılar'da reklam yok. | Claude önerisi | `ads_test.dart` |
| R-6 Reklamsız alanlar | Rehberli demleme (sıcak su, dikkat: emniyet), tat değerlendirmesi, tarif, hazırlık, kurulum, formlar ve ayarlar reklamsızdır. | Claude önerisi (emniyet) | `ads_test.dart` |
| R-7 Çevrimdışı | Reklam yüklenemezse alan yer kaplamaz, uygulama tam çalışır (KHV-NFR-004). | Teknik | `ads_test.dart` |
| R-8 Geri alma | Ayarlar > Gizlilik > "Reklam izni" anahtarı; kapatınca reklam kalkar, tekrar sorulmaz. | KHV-HMI-039 | `ads_test.dart` |
| R-9 Aydınlatma | Reklam açıkken kullanım koşullarında: Google'a aktarım, işlenen veri (reklam kimliği, IP, cihaz modeli), günlük/anı/adların paylaşılmadığı, geri alma yolu (KHV-NFR-034). Ayarlar'daki gizlilik bilgisi rızaya göre doğru konuşur. | Hukuki inceleme gerekir | `ads_test.dart` |

## Yayından önce ürün sahibinin yapacakları

1. AdMob hesabı ve uygulama kaydı (iOS ve Android ayrı).
2. Test kimliklerinin değiştirilmesi:
   - `app/android/app/src/main/AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID`
   - `app/ios/Runner/Info.plist` → `GADApplicationIdentifier`
   - `app/lib/services/ads.dart` → `AdUnits.banner`
3. AdMob "Gizlilik ve mesajlaşma": GDPR mesajı, ABD eyaletleri mesajı, iOS IDFA açıklama mesajı.
4. App Store gizlilik etiketleri ve Google Play veri güvenliği formunun reklama göre güncellenmesi (KHV-NFR-035).
5. Aydınlatma metninin hukuki incelemesi (KVKK yurtdışı aktarım).
6. `tool/build_content.py` içinde `ads` bayrağının açılması.

Mac'te: yeni yerel paket nedeniyle `cd app && flutter pub get && cd ios && pod install` gerekir.
