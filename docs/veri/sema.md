# Topluluk veri şeması (sürüm 1)

Bu dosya topluluk verisinin sağlayıcıdan bağımsız biçimidir (KHV-NFR-051). Sunucu Firebase'dir; Firestore koleksiyonları bu kayıtların birebir karşılığıdır. Uygulama büyüyüp başka bir sunucuya (ör. Postgres) taşınacağında tablolar aynı alanlarla kurulur, veri `exportJsonLines` çıktısından (satır başına bir JSON, KHV-NFR-052) yüklenir.

Şema sürümü kodda `communitySchemaVersion` sabitidir ve her kaydın `schema` alanına yazılır. Alan eklemek sürümü artırmaz; alan silmek, adını veya anlamını değiştirmek sürümü artırır ve bu dosyaya bir taşıma adımı eklenir.

## Taşınabilirlik kuralları

| Kural | Neden | Gereksinim |
| --- | --- | --- |
| Uygulama sunucuya yalnız `kahve_core`'daki depo arayüzleriyle (`FeedRepository`) erişir | Sunucu değişince yalnız uyarlayıcı yeniden yazılır | KHV-NFR-047 |
| `cloud_firestore`, `firebase_*` içe aktarmaları yalnız `app/lib/data/remote/firebase/` içinde | Firebase türleri iş kuralına sızmaz; test denetler | KHV-NFR-048 |
| Kimlikler istemcide üretilen UUID v4 (`newCommunityId`) | Firestore'un otomatik kimliğine bağımlılık yok | KHV-NFR-049 |
| Zamanlar UTC, dışa aktarımda ISO-8601 (`...Z`) | Saat dilimi ve sağlayıcı zaman türünden bağımsız | KHV-NFR-050 |
| Şikayet eşiği, sayaç, hız sınırı, yayın ve akış kuralları `kahve_core`'da; sunucu aynı JSON test vektörlerini geçer (`packages/kahve_core/test/vectors/community_rules.json`). Sunucu kodu yazılınca NFR-054 testi eklenir. | Kurallar tek yerde, iki taraf aynı sonucu verir | KHV-NFR-053, NFR-054, NFR-061, NFR-062 |
| Sayaçlar (beğeni, yorum) türetilmiş alandır; asıl kayıt `likes` ve `comments`'tır. Dışa aktarım beğeni, takip, engel ve şikayet satırlarını da içerir | Taşımada sayaç yeniden hesaplanabilir | KHV-FR-FED-021, KHV-NFR-052 |
| Veri Avrupa Birliği bölgesinde (Firestore `eur3`) | KVKK aktarımı ve gecikme | KHV-NFR-055 |

## Kayıtlar

### `posts/{postId}`

| Alan | Tür | Not |
| --- | --- | --- |
| schema | int | 1 |
| id | string | UUID v4 |
| authorId | string | Firebase Auth uid |
| authorNickname | string | Takma ad; gerçek ad yok (KHV-FR-FED-038) |
| publishedAt | zaman (UTC) | Akış sırası (KHV-FR-FED-015) |
| text | string? | En fazla 1000 karakter |
| photos | string[] | Storage yolları `posts/{postId}/{n}.jpg`, en fazla 4 |
| brew | map? | `method`, `coffeeG`, `waterG`, `grind` |
| coffeeName | string? | |
| eventId | string? | Paylaşılan etkinlik; kartta tam adres yok (KHV-FR-EVT-024) |
| likeCount, commentCount | int | Türetilmiş sayaç |
| status | `published` \| `underReview` \| `deleted` | |

Dizinler: `(status, publishedAt desc, id desc)`, `(status, brew.method, publishedAt desc)`, `(status, authorId, publishedAt desc)`.

### `posts/{postId}/likes/{userId}`

Belge varlığı beğenidir; kullanıcı başına bir belge olduğu için çift beğeni yapısal olarak imkânsızdır (KHV-FR-FED-021).

### `posts/{postId}/comments/{commentId}`

`schema, id, postId, authorId, authorNickname, text (≤ 500), at (UTC), hidden`.

### `reports/{reportId}`

`reporterId, target (user|event|recipe|post|comment), targetId, reason, at`. Eşik sayımı farklı `reporterId` üzerinden yapılır (KHV-FR-FED-034).

### `users/{uid}`

Herkese açık profil (KHV-FR-PRO-001.1): `nickname, province, district, experience, methods, story`. Özel alt belge `users/{uid}/private/settings`: `eventAlerts {enabled, types}`, `fcmTokens`, `blocked[]`, `following[]`.

### `events/{eventId}` ve `events/{eventId}/private/address`

İlan alanları `events/{eventId}` belgesinde; tam adres ve buluşma notu ayrı `private/address` belgesinde, yalnız onaylı katılımcı ve düzenleyen okuyabilir (KHV-NFR-057, KHV-FR-EVT-005.1).

## Sunucu işlevleri (Cloud Functions)

| İşlev | Tetik | Kural |
| --- | --- | --- |
| `moderatePost` | `posts` oluşturma | Fotoğraflar Cloud Vision ile yüz ve güvenli arama; ret nedeni sahibine (KHV-FR-FED-010, 011, 014) |
| `onReport` | `reports` oluşturma | Eşikte `underReview` / `hidden` (KHV-FR-FED-034 - 036) |
| `notifyComment` | yorum oluşturma | Paylaşım sahibine FCM, tercih kapalıysa yok (KHV-FR-FED-043, 044) |
| `notifyNewEvent` | etkinlik yayımı | Aynı ildeki, bildirimi açık kullanıcılar (KHV-FR-EVT-016 - 019) |
| `purgeDeleted` | günlük | Silinen paylaşım fotoğrafları 24 saat içinde, hesap verisi 30 gün içinde (KHV-FR-FED-031, KHV-NFR-059) |
| `exportJsonLines` | haftalık | Tüm koleksiyonlar satır başına JSON, AB bölgesindeki depoya (KHV-NFR-052) |

Sunucu kodu henüz yazılmadı; Firebase projesi ürün sahibinin hesabında açılınca `functions/` altına eklenecek ve `community_rules.json` vektörlerini geçecek.
