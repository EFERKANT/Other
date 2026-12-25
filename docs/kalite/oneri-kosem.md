# Gereksinim önerisi: Kahve köşem (KB-041)

Ürün sahibi 2026-11-29'da uygulamanın merkezini değiştirdi: uygulama bir ölçü hesaplayıcı değil, kahve yapan kişiye eşlik eden bir yardımcıdır; önce kişiyi ve kahve köşesini tanır, her şey bunun üstüne kurulur. Tasarım taslağı onaylandı ("tamamdır"): [Kahve köşem taslağı](https://claude.ai/artifact/3ZoyVtypNt246s2VuRkh7E). Kararlar: ekipman dünyası = önde kişinin köşesi + keşif (marka yok); tanışmada araç, yardımcı ekipman, kahve ve alışkanlık sorulur; ölçüler seviyeye göre gösterilir; renkler göz yormaz.

Kod ve testler KB-041'e bağlıdır. Ürün sahibi gereksinim dokümanına eklerken kimlik verir, test adları güncellenir.

| Öneri | Davranış | Karar |
| --- | --- | --- |
| K-1 Tanışma | Üç adım: (1) demleme araçları, birden fazla, simgeli; (2) öğütücü, terazi, su ısıtıcı, süt köpürtücü, her biri "yok"/"bilmiyorum" seçenekli; (3) kahvenin biçimi ve kavrumu, tat tercihi, günlük fincan, alışkanlık. Her adım atlanabilir; hesap ve izin istenmez; ilk rehberli demlemeye en fazla 3 ekran (KHV-HMI-038) korunur. | Ürün sahibi |
| K-2 Seviye | Seviye sorulmaz; ekipmandan tahmin edilir (KHV-FR-ONB-002) ve Ayarlar'dan değiştirilir. | Claude önerisi |
| K-3 Kahve köşem | Alt gezinmede "Köşem": sahip olunan eşyalar kart kart, köşeye özel püf noktası, "Bugün ne yapalım" (yalnız elindekiyle yapılabilecekler), "Köşeme ekle" ve "Keşfet". | Ürün sahibi |
| K-4 Eşya sayfası | Her eşyanın sayfası: Püf noktaları, Sık hatalar, Bakım, Neler yapılır. İçerik paketten gelir, sürüm yayımlanmadan güncellenir (KHV-NFR-011). | Ürün sahibi |
| K-5 Keşfet | Köşede olmayan araçlar: ne işe yarar, köşeye katkısı. Köşeye en çok katkısı olan başta (KHV-FR-EQP-004). Marka/model, fiyat, satın alma bağlantısı yok (KB-017). | Ürün sahibi |
| K-6 Seviyeye göre ölçü | Yeni başlayan (P1/P5): kaşık ve su bardağı, öğütme benzetmeyle ("kum şekeri gibi"), gram isteğe bağlı açılır. İlerlemiş (P2–P4): gram, oran, sıcaklık, öğütme. İkisinde de bu demlemeye özel püf noktaları. | Ürün sahibi |
| K-7 Köşeye özel püf | Kurallar ekipmana ve kahveye bağlı (ör. ince ağızlı ısıtıcı yoksa kaşığın sırtından dök; koyu kavrumda daha serin su). | Claude önerisi, içerik incelemesi gerekir |
| K-8 Alt gezinme | Bugün · Köşem · Anılar · Ayarlar (4 hedef, ikon + etiket; KHV-HMI-027). | Ürün sahibi |
| K-9 Renk dili | Sıcak nötr zemin, tek vurgu rengi; seçim çerçeve ve ✓ ile; püf kutuları nötr; simgeler tek renk, 1,75 çizgi. Sistem gündüzse açık, geceyse koyu (KB-040). Kontrast KHV-HMI-034. | Ürün sahibi |

## Uygulama durumu

| Öneri | Durum | Testler |
| --- | --- | --- |
| K-1 | Üç adım tek ekranda (`/onboarding`); 2. ve 3. adımda her soru boş bırakılabilir, seçili seçeneğe yeniden dokunmak seçimi kaldırır, Geri ile önceki adıma dönülür. Rehberli demlemeye en fazla 3 ekran korunur. | `app/test/ui/onboarding_test.dart` |
| K-2 | Seviye ekipmandan tahmin edilir (değişmedi). | `onboarding_test.dart` |
| K-3, K-8 | `/corner` (Köşem), alt gezinme Bugün · Köşem · Anılar · Ayarlar, çizgi simgeli. | `app/test/ui/corner_test.dart` |
| K-4 | `/corner/gear/:id`; içerik `bundle.json` → `gear` (içerik sürümü 4). | `corner_test.dart`, `packages/kahve_core/test/corner_test.dart` |
| K-5 | `/corner/discover`; eski Ekipman sekmesinin "Sıradaki önerimiz" ve seçim rehberleri buraya ve eşya sayfasına ("Alırken") taşındı. Yöntem süzgeci kaldırıldı: liste zaten köşeye göre. | `screens_test.dart`, `corner_test.dart` |
| K-6 | Tarif sayfasında yeni başlayana kaşık ve su bardağı, öğütme benzetmesi; gram isteğe bağlı. | `recipe_detail` testleri |
| K-7 | `cornerTips` kuralları; metinler `labels.dart`. İçerik incelemesi bekliyor. | `packages/kahve_core/test/corner_test.dart` |
| K-9 | Sakin palet, tek renkli çizgi simgeler. | `theme` ve `line_icons_test.dart` |
