# Gereksinim önerisi: Sohbet 2. aşama (KB-032)

Ürün sahibinin "Sohbet" görsel yönünü (KB-026) ve 2. aşamayı seçmesiyle uygulanan davranışlar. Gereksinim dokümanına eklenene kadar kimlikleri yoktur; kod ve testler KB-032'ye bağlıdır. Ürün sahibi dokümana eklerken kimlik verir, testlerin adları güncellenir.

| Öneri | Davranış | Karar | Test |
| --- | --- | --- | --- |
| S2-1 Bugün kiminle | Ana ekranda "Kendimle / Bir arkadaşla / Kalabalık" (1/2/4 kişi); üçü dar ekranda da kaydırmadan görünür. Seçim tarife ve hızlı başlatmaya taşınır. Seçilmezse tarif olduğu gibi kalır; seçime yeniden dokunmak seçimi kaldırır. | Ürün sahibi (2. aşama seçimi) | `memories_test.dart` |
| S2-2 Kişiye göre ölçek | Türk kahvesinde fincan sayısı = kişi sayısı. Espresso değişmez (her kişiye ayrı shot, sepet dozu sabit). Diğer yöntemlerde toplam su = kişi sayısı × fincan hacmi (Ayarlar), oran ve adım süreleri korunur. Ölçekleme "düzenleme" sayılmaz, çıkışta sorulmaz. Ölçeklenen doz yöntem aralığını aşarsa mevcut aralık uyarısı gösterilir, engellenmez (KHV-HMI-012). | Claude önerisi, onaya açık | `misc_test.dart`, `memories_test.dart` |
| S2-3 Anı | Tat ekranında isteğe bağlı "Anı": kiminle (adlar, daha önce yazılanlar sıklık sırasıyla öneri olarak gelir), nerede (Evde, Balkonda, Mutfakta, Ofiste, Dışarıda; listede yoksa "Başka yer" ile yazılır), "Aklında kalan" notu. | Ürün sahibi (tasarım), yer listesi Claude önerisi | `memories_test.dart` |
| S2-4 Anılar | "Günlük" sekmesi "Anılar" oldu; listede "Elif ile · Balkonda" satırı, ayrıntıda "Kiminle" ve "Nerede". | Ürün sahibi (tasarım) | `memories_test.dart` |
| S2-4b Son anılar | Ana ekranda kişisi veya yeri olan en son iki anı ("Son anılar"); dokununca anı açılır. Anısı olmayan kayıt burada görünmez. | Ürün sahibi (taslak onayı) | `memories_test.dart` |
| S2-5 Gizlilik | Adlar ve yer yalnız telefonda; paylaşım kartına ve bağlantısına girmez; destek taleplerine girmez; kullanıcının kendi yedeğine girer. | Ürün sahibi (2026-11-28) | `memories_test.dart` |
| S2-6 Veri | Şema 3: `brews.companions_json`, `brews.place`; v1/v2'den taşıma ve anı alanları olmayan eski yedeğin geri yüklenmesi testli (KHV-NFR-028, NFR-030). | Teknik | `migration_test.dart`, `database_test.dart` |
