# Simge sözlüğü

Arayüzdeki her simgenin (`LucideIcons300.*`; KB-046'dan önce `Icons.*`) tek bir anlamı ve net bir davranışı olmalıdır. Bu dosya her simgenin nerede kullanıldığını, ne anlama geldiğini, dokunulabilir olup olmadığını, dokununca ne olduğunu ve hangi gereksinime bağlandığını listeler. Kaynak: 2026-11-25 kod envanteri (KB-018).

Yeni simge eklerken veya bir simgeyi yeni bir yerde kullanırken bu tablo güncellenir; aynı simge ikinci bir anlamda kullanılmaz ([kod inceleme listesi](kod-inceleme.md)).

Sütunlar: **Dokunma**: "Düğme" dokunulabilir, "Gösterge" yalnız bilgi verir. **Gereksinim**: "Yok" olanlar ürün sahibinin gereksinim dokümanına eklemesi gereken davranışlardır.

## Lucide'a geçiş (KB-046)

Material simgeleri ince çizgili Lucide simgeleriyle değiştirildi; aşağıdaki "Çift anlamlı simgeler" tablosu tarihçe olduğu için eski Material adlarını korur, diğer tablolar Lucide adlarıyla. Lucide'da dolu/boş çifti olmadığından durum renkle ve ipucu metniyle ayrılır: puan yıldızı seçiliyken vurgu rengi, değilken soluk; beğeni kalbi beğenilmişken vurgu rengi; favori `bookmark` / `bookmarkCheck`. Ayrışsın diye: Bugün sekmesi `coffee`, ayardaki demleme araçları `cookingPot`, boş köşe `armchair`; Ayarlar sekmesi `settings`, öğütme `slidersHorizontal`, reklam tercihleri `megaphone`; Anılar sekmesi `notebookPen`, elle kayıt `squarePen`; şüpheli kök neden `badgeAlert` (hata `circleAlert`), düz tat `equal` (durdur `square`).

## Çift anlamlı simgeler

| Simge | Eski çift anlam | Durum |
| --- | --- | --- |
| `star` / `star_border` | Favori ve puan | **Çözüldü (KB-026):** favori `bookmark` / `bookmark_border`; yıldız yalnız puan |
| `water_drop_outlined` | Ekşi tat ve su miktarı | **Çözüldü:** ekşi `science_outlined` (asidite), sulu `waves`; damla yalnız su |
| `local_fire_department_outlined` | Moka pot ve acı tat | **Çözüldü:** yöntemler artık kendi çizimleriyle (`MethodGlyph`); alev yalnız acı |
| `coffee` / `coffee_outlined` | Espresso ve "Demle" sekmesi | **Çözüldü:** espresso çizimle; fincan yalnız sekme |
| `grain` | Çekirdek ve öğütme | **Çözüldü:** öğütme `tune`; tane yalnız çekirdek |
| `check` | Rehber maddesi, seçildi, şüphe yok | **Kısmen:** rehber maddesi `thumb_up_alt_outlined`; "seçildi" ve "şüphe yok" (ikisi de olumlu onay) kaldı |
| `coffee_maker_outlined` | French press ve "Demleme araçları" | **Çözüldü:** French press çizimle; simge yalnız ayar bölümü |
| `stop` | Bitir (basılı tut) demlemeyi kaydetmeden bırakıyordu | **Çözüldü (KB-029):** Bitir o ana kadarki demlemeyi kaydeder; kaydetmeden çıkış menüde, onaylı |

## Yöntem çizimleri

Yöntemler Material simgesiyle değil, "Sohbet" sahnesindeki kahve takımının küçük çizimiyle gösterilir (`lib/ui/scene.dart`, `MethodGlyph`): cezve, V60 damlatıcı, Chemex, espresso fincanı, French press, AeroPress, filtre makinesi, moka pot, cold brew kavanozu. Her yöntemin kendi çizimi vardır ve başka anlamda kullanılmaz. Aynı çizim ana ekranın sahnesinde (`CoffeeScene`, seçilen yönteme göre değişir) ve hazırlık ekranında (`MethodArt`) büyük olarak yer alır (KHV-HMI-016, KB-026).

## Durum gösteren simgeler

Simge, bir durumu gösteriyorsa bu durum kalıcı kaynaktan (veritabanı/ayar) okunmalı ve dokunuştan hemen sonra değişmelidir (KB-016).

| Simge | Yer | Durum kaynağı | Dokununca | Gereksinim | Etkisi testte |
| --- | --- | --- | --- | --- | --- |
| `bookmarkCheck` ↔ `bookmark` | Tarif ekranı üst çubuğu | Veritabanı `favorites` (kayıtlı tarif) | Favoriye ekler/çıkarır; simge ve ipucu değişir | KHV-FR-RCP-011 | Evet (KB-016) |
| `star` ↔ `star` (5 adet) | Tat ekranı puanı | Ekran durumu `_score` | Puanı seçer; seçilene kadar dolu | Yok (puan ölçeği tanımsız) | Kısmen |
| `pause` ↔ `play` | Rehberli demleme | Zamanlayıcı | Duraklatır / devam ettirir; "DURAKLATILDI" bandı | KHV-HMI-009 | Evet |
| `bellRing` ↔ `wrench` | Bakım kartı | Görev vadesi | Gösterge | KHV-FR-ENG-001 | Hayır |
| `circleCheckBig` ↔ `lightbulb` | Demleme kaydı, öneri satırı | Öneri uygulandı mı | Gösterge | KHV-FR-DIA-005 | Hayır |
| `bean` ↔ `package` | Çekirdek listesi | Çekirdek arşivde mi | Satıra dokununca düzenleme açılır | KHV-FR-LOG-008 | Kısmen |
| `circleCheck` ↔ `gauge` | Espresso shot özeti | Süre aralıkta mı | Gösterge | Yok | Hayır |
| `badgeAlert` ↔ `check` | Tat sonucu kök neden listesi | Şüpheli kök neden | Gösterge | KHV-FR-DIA-0xx (kimlik yok) | Hayır |
| Sekme simgeleri (dolu ↔ boş) | Alt gezinme | Seçili sekme | Sekmeye geçer | Yok | Evet |

## Tüm simgeler

| Simge | Yer | Anlam | Dokunma | Gereksinim |
| --- | --- | --- | --- | --- |
| `cookingPot` | Ayarlar | "Demleme araçları" bölümü | Düğme | KHV-FR-ONB-003 |
| `flaskConical`, `flame`, `waves`, `dumbbell`, `equal`, `circleCheck` | Tat notları | Ekşi, acı, sulu, yoğun, düz, dengeli | Gösterge (renk yanında) | KHV-HMI-024 |
| `droplet` | Paylaşım kartı | Su miktarı | Gösterge | KHV-FR-SOC-001 |
| `slidersHorizontal` | Paylaşım kartı | Öğütme | Gösterge | KHV-FR-SOC-001 |
| `userPlus` | Tat ekranı, anı | Anıya kişi ekle | Düğme | KB-032 |
| `shieldCheck` | Ayarlar, Gizlilik | Veri toplanmadığı bilgisi | Bilgi | KB-034 |
| `mapPinPen` | Tat ekranı, anı | Listede olmayan yeri yaz | Düğme | KB-032 |
| `chat_bubble_outline` (liste) | Ana ekran, Son anılar | Anı satırı; dokununca anıyı açar | Bilgi | KB-032 |
| `plus` | Sayı adımlayıcı, çekirdek, bakım, demleme | Artır / yeni ekle | Düğme | Bağlama göre (KHV-HMI-025) |
| `minus` | Sayı adımlayıcı | Azalt | Düğme | KHV-HMI-025 |
| `arrowRight` | Kurulum "Devam" | Sonraki adım | Düğme | KHV-FR-ONB-001 |
| `thumb_up_alt_outlined` | Ekipman rehberi | "Dikkat edin" maddesi | Gösterge | KHV-FR-EQP-002 |
| `block` | Ekipman rehberi | "Kaçının" maddesi | Gösterge | KHV-FR-EQP-002 |
| `check` | Kurulum, tat sonucu | Seçildi / şüphe yok | Gösterge | Bağlama göre |
| `wrench` | Bakım, ayarlar | Bakım | Düğme (ayarlar), gösterge | KHV-FR-ENG-001 |
| `calculator` | Ana ekran | Hesaplayıcıyı aç | Düğme | KHV-FR-RCP-002 |
| `chevronRight` | Tarif satırı | Ayrıntıya git | Gösterge | Yok |
| `trash` | Ayarlar | Tüm verileri sil | Düğme (onaylı) | KHV-NFR-0xx (kimlik bağlanmalı) |
| `trash2` | Demleme kaydı, çekirdek | Kaydı sil | Düğme | KHV-FR-LOG-00x |
| `fileText`, `gavel`, `info` | Ayarlar | Lisanslar, koşullar, hakkında | Düğme | KHV-NFR-037 (koşullar) |
| `download`, `fileUp` | Ayarlar | Yedek al / geri yükle | Düğme | KHV-FR-SET-0xx |
| `squarePen` | Günlük | Elle kaydet | Düğme | KHV-FR-LOG-006 |
| `pencil` | Demleme kaydı, ekipman profili | Düzenle | Düğme | KHV-FR-ONB-004 |
| `circleAlert` | İçerik açılamadı | Hata | Gösterge | KHV-HMI-042 |
| `calendar` | Çekirdek düzenleme | Kavurma tarihi seç | Düğme | KHV-FR-LOG-004 |
| `circleDashed` | Rehberli demleme | Dara (teraziyi sıfırla) | Düğme | KHV-FR-SCL-0xx |
| `messageSquareText` | Ayarlar | Geri bildirim | Düğme | Yok |
| `funnelX` | Günlük | Filtreyi temizle | Düğme | KHV-FR-LOG-00x |
| `zap` | Ayarlar | Görsel uyarı (flaş) kanalı | Anahtar | KHV-HMI-005 |
| `circleHelp` | Ana ekran, terim çipi, ayarlar | Yardım / sözlük | Düğme | KHV-FR-HLP-001 |
| `share` | Demleme kaydı, paylaşım | Paylaş | Düğme | KHV-FR-SOC-0xx |
| `lightbulb` | Tarif, kayıt | Öneri | Gösterge | KHV-FR-DIA-0xx |
| `unlink` | Tarif içe aktarma | Bağlantı geçersiz | Gösterge | KHV-HMI-042 |
| `bookOpen` | Anılar boş durumu, kayıt yok | Anılar (demleme kayıtları) | Gösterge | KHV-HMI-032 |
| `notifications_off_outlined` | Ayarlar | Sessiz saatler | Düğme | KHV-FR-ENG-008 |
| `volumeX` | Ayarlar | Sessiz modda da sesli rehber (yalnız konuşma; bip sesleri sisteme uyar) | Anahtar | KHV-FR-BRW-012, KB-029 |
| `user` | Ayarlar | Profil seviyesi | Düğme | KHV-FR-SET-002 |
| `play` | Tarif, ana ekran favori, demleme | Demlemeyi başlat / devam et | Düğme | KHV-FR-BRW-001, RCP-011 |
| `fileQuestion` | Tat ekranı | "Emin değilim" soruları | Düğme | KHV-FR-DIA-0xx |
| `circleDot` | Tat alanı | Tat konumu (sürüklenebilir top) | Sürükleme | KHV-HMI-013 |
| `receipt` | Tarif bulunamadı | Tarif | Gösterge | KHV-HMI-042 |
| `mic`, `volume2`, `vibrate` | Ayarlar | Sesli rehber, ses, titreşim uyarı kanalları | Anahtar | KHV-HMI-005 |
| `rotateCcw` | Demleme kaydı | Aynı parametrelerle demle | Düğme | KHV-FR-LOG-003 |
| `scale` | Demleme, paylaşım kartı, Ayarlar > Terazi, terazi eşleştirme | Terazi: terazi değeri, kahve ağırlığı, eşleştirilmiş terazi | Düğme, gösterge | KHV-FR-SCL-002, SCL-004 |
| `clock` | Rehberli demleme | Arka planda takip et (uzun demleme) | Düğme | KHV-FR-BRW-0xx |
| `search`, `searchX` | Ana ekran, yardım | Ara / sonuç yok | Alan, gösterge | KHV-FR-HLP-001 |
| `skipForward` | Rehberli demleme | Adımı atla | Düğme | KHV-HMI-009 |
| `square` | Rehberli demleme | Bitir ve kaydet (basılı tut) | Basılı tutma | KHV-HMI-025, KB-029 |
| `thermometer`, `timer`, `percent` | Tarif, paylaşım kartı | Sıcaklık, süre, oran | Gösterge | KHV-FR-RCP-0xx |
| `trendingUp` | Ekipman | Sıradaki öneri | Gösterge | KHV-FR-EQP-004 |
| `triangleAlert` | Emniyet bandı | Emniyet uyarısı | Gösterge | KHV-HMI-021 |
| `leaf` | Paylaşım kartı | Çekirdek adı | Gösterge | Yok |
| `gauge`, `circleCheck` | Espresso shot özeti | Süre aralık dışı / içinde | Gösterge | Yok |

"0xx" ile yazılan kimlikler, kodda ilgili ekranın belge yorumunda aralık olarak geçiyor ama tek bir maddeye bağlanmamış; ürün sahibi kesin kimliği belirlemeli.

## Çizgi simgeler (KB-041, K-9)

Tek renkli, 1,75 çizgili çizgi simgeler `app/lib/ui/line_icons.dart` içindedir (`LineGlyph`). Her biri tek anlamdadır; eski `Icons.*` karşılıklarının yerine bu ekranlarda kullanılır.

| Simge | Anlam | Nerede | Dokunma | Gereksinim |
| --- | --- | --- | --- | --- |
| `v60` … `coldBrew` | Demleme yöntemi (her yönteme bir) | Tanışma, Köşem, Keşfet, eşya sayfası, tarif kartları | Kartla birlikte düğme | KB-041 |
| `grinder`, `scale`, `kettle`, `gooseneck`, `milkFrother` | Yardımcı eşya | Tanışma 2. adım, Köşem, Keşfet, eşya sayfası | Satırla birlikte düğme | KB-041 |
| `tip` | Püf noktası (köşeye/demlemeye özel) | Köşem, eşya sayfası, tarif "Size özel" | Gösterge | KB-041 K-7 |
| `mistake` | Sık hata (dikkat; kırmızı değil) | Eşya sayfası | Gösterge | KB-041, KHV-HMI-035 |
| `care` | Bakım | Eşya sayfası | Gösterge | KB-041 |
| `cup` | Neler yapılır | Eşya sayfası | Gösterge | KB-041 |
| `discover` | Keşfet; satın alırken neye bakılır | Köşem kartı, eşya sayfası | Kartla birlikte düğme | KB-041 K-5 |
| `plus` | Köşeme ekle | Eşya sayfası düğmesi | Düğme | KB-041 |
| `coffee`, `armchair`, `notebookPen`, `settings` | Alt gezinme (Lucide, KB-046): Bugün, Köşem, Anılar, Ayarlar; etkin sekme ışıklı çubukla | Alt çubuk | Düğme | KB-041 K-8, KHV-HMI-027 |
| `armchair` | Köşe (boş köşe durumunda da) | Köşem | Gösterge | KB-041 |
| `ellipsisVertical` | Diğer işlemler menüsü | Tarif, rehberli demleme ve paylaşım başlıkları | Düğme | KHV-HMI-026 |
| `arrowLeft` | Geri | Alt sayfa başlık çubuğu (`HudBar`) | Düğme | KHV-HMI-026 |
| `megaphone` | Google reklam tercihleri | Ayarlar | Düğme | KB-039 |
| `plus` / `minus` | Açılır soruyu aç / kapat | Yardım SSS (`HudExpansion`) | Düğme | KHV-FR-HLP-001 |

Eski "Ekipman" sekmesinin `devices_other` simgesi kaldırıldı; "Demle" sekmesinin `coffee` simgesi yerine `today` kullanılır.

## Topluluk simgeleri (KB-043)

Topluluk yalnız sunucu bağlı ve `community` bayrağı açıkken görünür.

| Simge | Anlam | Nerede | Dokunma | Gereksinim |
| --- | --- | --- | --- | --- |
| `messagesSquare` | Topluluk akışı | Bugün sayfası üst çubuğu | Düğme | KB-043, KHV-FR-FED-018 |
| `heart` (soluk / vurgu rengi) | Beğen / beğeniyi geri al (yıldız puan, yer imi favori olarak kalır) | Paylaşım kartı | Düğme | KHV-FR-FED-020, FED-022 |
| `messageSquare` | Yorumlar | Paylaşım kartı | Düğme | KHV-FR-FED-024 |
| `send` | Yorumu gönder | Paylaşım sayfası | Düğme | KHV-FR-FED-024 |
