# Gereksinim önerisi: Reklam (KB-037)

Ürün sahibi 2026-11-28'de reklamla gelir kararını verdi ("Ekleyelim"); aynı gün ayrı uygulama rızasının kaldırılmasına (KB-038), ardından "nasıl olması gerekiyorsa öyle olsun" diyerek doğru kurguya karar verdi: reklamın kendisi sorulmaz, kişiselleştirme izne bağlıdır; reddeden kişiselleştirilmemiş reklam görür (KB-039). Reklamı tümden kapatma (ücretli reklamsız sürüm) ayrı bir ürün kararıdır. Gereksinim dokümanında (Rev1) reklam yoktur; gelir modeli Bölüm 10'da açık konudur, affiliate kapsam dışıdır. Aşağıdaki davranışlar uygulandı ve testlidir. Kod ve testler KB-037'ye bağlıdır; ürün sahibi dokümana eklerken kimlik verir, test adları güncellenir.

| Öneri | Davranış | Karar | Test |
| --- | --- | --- | --- |
| R-1 Uzaktan açma | Reklam `ads` özellik bayrağıyla açılır; bayrak yoksa kapalı (KHV-ARC-006). Ürün sahibinin AdMob kimlikleri girilene kadar kapalı. | Claude önerisi | `ads_test.dart` |
| R-2 Rıza | Reklamın kendisi için ayrı rıza sorulmaz (ücretsiz uygulama, KB-038). Google UMP bölgeye göre davranır: AB/İngiltere/İsviçre GDPR onayı (TCF), ABD eyaletleri itiraz mesajı, iOS ATT; bu bölgelerde kişiselleştirme Google'ın onayına bırakılır. UMP'nin sormadığı yerde (ör. Türkiye) **kişiselleştirme** için uygulama bir kez sorar ("Evet" / "Hayır", eşit ağırlık; KVKK açık rıza). Cevap yoksa veya "Hayır" ise reklam kişiselleştirilmeden (yalnız sayfa içeriğine göre) gösterilir (KB-039). UMP reklama izin vermezse reklam yüklenmez. | Ürün sahibi ("nasıl olması gerekiyorsa"), KB-039 | `ads_test.dart` |
| R-3 Bölgesel tercih | Gereken bölgede "Google reklam tercihleri" Ayarlar > Gizlilik'te açılır; gerekmeyen bölgede görünmez. | Google politikası | `ads_test.dart` |
| R-4 Zamanlama | Google rıza akışı ilk açılışta çalışmaz; kurulumdan ilk rehberli demlemeye en fazla 3 ekran reklamsız ve izin penceresiz kalır (KHV-HMI-038). Akış kurulumdan sonra reklam alanı olan sayfa ilk açıldığında bir kez çalışır. | Claude önerisi | `ads_test.dart` |
| R-5 Yerleşim | Yalnız ana ekran tarif listesinin sonunda ve Anılar listesinin sonunda tek uyarlanabilir banner, "Reklam" etiketiyle. Boş Anılar'da reklam yok. | Claude önerisi | `ads_test.dart` |
| R-6 Reklamsız alanlar | Rehberli demleme (sıcak su, dikkat: emniyet), tat değerlendirmesi, tarif, hazırlık, kurulum, formlar ve ayarlar reklamsızdır. | Claude önerisi (emniyet) | `ads_test.dart` |
| R-7 Çevrimdışı | Reklam yüklenemezse alan yer kaplamaz, uygulama tam çalışır (KHV-NFR-004). | Teknik | `ads_test.dart` |
| R-8 Kişiselleştirmeyi kapatma | Türkiye gibi bölgelerde Ayarlar > Gizlilik > "Kişiselleştirilmiş reklam" anahtarı; AB'de "Google reklam tercihleri". Ayrıca iPhone'da Ayarlar > Gizlilik > İzleme, Android'de reklam kimliğini silme. Seçim değişince reklam yeniden yüklenir. "Kişiselleştirilmemiş" reklam etiketiyle belirtilir. | KHV-HMI-039, KB-039 | `ads_test.dart` |
| R-9 Aydınlatma | Reklam açıkken kullanım koşullarında: uygulamanın reklam gösterdiği, Google'a aktarım, işlenen veri (reklam kimliği, IP, cihaz modeli), izin verilen yerde kişiselleştirme, günlük/anı/adların paylaşılmadığı ve kişiselleştirmeyi kapatma yolları (KHV-NFR-034). Ayarlar'daki gizlilik bilgisi de reklamı söyler. | Hukuki inceleme gerekir | `ads_test.dart` |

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
