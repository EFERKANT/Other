# Ev Kahvesi: depo kuralları

Bu dosya hem bu depoda çalışan Claude oturumları hem de PR'lardaki otomatik kod incelemesi için kuraldır.

## Proje

- Flutter 3.50.1 / Dart 3.14. Kod standardı Effective Dart (gereksinim dokümanı Bölüm 8.1).
- `packages/kahve_core`: saf Dart iş kuralları, Flutter'a bağımlı olamaz (KHV-NFR-040). Yeni iş kuralı buraya.
- `app`: Flutter arayüzü. Riverpod 3 (`Notifier`, `AsyncNotifier`), go_router, Drift. Material bileşenleri `package:material_ui/material_ui.dart` ile içe aktarılır.
- `app/assets/content/bundle.json` elle düzenlenmez; `tool/build_content.py` ile üretilir.
- Gereksinim kaynağı: Ev Kahvesi Uygulaması Gereksinim Dokümanı ve izlenebilirlik matrisi (`docs/kalite/matris.csv`).

## Kurallar

- Her davranış değişikliği testle gelir; test adında gereksinim kimliği yazılır: `'... (KHV-FR-BRW-005, HMI-022)'`. `python3 tool/trace.py --check` temiz kalmalı.
- Her etkileşimli arayüz ögesi (düğme, çip, anahtar, alan) bir testle ve gereksinim kimliğiyle bağlıdır: metni testte geçer ya da üstünde `// test: <test adından parça>` notu vardır; kimlik ögenin üstünde veya sınıf açıklamasındadır. Servisi olmayan, işlevsiz öge gösterilmez (özellik bayrağıyla gizlenir). `python3 tool/ui_audit.py --check` temiz kalmalı (KB-034).
- Her sayfa (`app.dart` rotası) `app/test/ui/pages_test.dart` kaydında gereksinimiyle bulunur ve ortak sayfa denetiminden geçer; ekran sınıfının açıklamasında gereksinim kimliği vardır. Arayüz değişen her commit'ten önce `python3 tool/ui_audit.py` çalıştırılır; üretilen `docs/kalite/sayfa-izlenebilirlik.md` aynı commit'e girer (KB-035).
- Kullanıcının yazdığı her form `FormDraft` ile arka planda saklanır (KHV-HMI-040).
- Test ekleyen veya değiştiren her commit'ten önce `python3 tool/trace.py` çalıştırılır; üretilen `docs/kalite/izlenebilirlik.md` ve `manuel-senaryolar.md` aynı commit'e girer (CI güncel olmayan raporu reddeder).
- Zaman için `DateTime.now()` doğrudan kullanılmaz: `clockProvider` (duvar saati) ve `monotonicMsProvider` (zamanlayıcı).
- Platform servisleri (`lib/services/platform.dart`) arayüz arkasındadır; testte sahteleriyle değiştirilir.
- Renkler yalnız `ColorScheme` rolleriyle; `Color(0x...)` yalnız `theme.dart` içinde (test ile denetlenir).
- Kullanıcıya görünen metinler Türkçe; teknik terimler orijinal (bloom, grind size) ve sözlükte.
- Veritabanı şeması değişirse `schemaVersion` artar, `onUpgrade` adımı ve `test/data/schemas/schema_vN.sql` ile taşıma testi eklenir.
- Gizli bilgi, anahtar, `key.properties` ve `.jks` depoya girmez.

## Arayüz dili (KB-045)

Uygulama: evde kahve demleyene elindeki ekipmanla eşlik eden yardımcı. Çatı: Flutter. Görünüm: endüstriyel, dokunsal donanım (Braun / Dieter Rams, `ARCHETYPE_A`). Taslak: [üç tasarım yönü, D sırası](https://claude.ai/artifact/J5cYAwE2nzJXEodhGq6xck).

- **Tek kaynak:** renk, aralık, köşe, yay ve yazı stilleri yalnız `lib/theme/app_tokens.dart` (`AppTokens`). `Color(...)` başka dosyada yazılmaz (test). Tema bu dosyadan kurulur; `ColorScheme.fromSeed` yok.
- **Yüzey:** üç ton (`canvas`, `surfaceRecessed`, `inkPrimary`); derinlik gölgeyle değil ton farkı ve bir fiziksel piksellik kıl çizgiyle (`AppTokens.hairlineWidth`). `Card`, `BoxShadow`, sıfırdan büyük `elevation` yok.
- **Krom:** `AppBar`, `NavigationBar`, `ListTile`, `AlertDialog`, `showDialog` ve süssüz `showModalBottomSheet` kullanılmaz; ortak taktil bileşenler (`lib/ui/tactile.dart`): kenardan kenara başlık, alt gezinme, yaylı alt sayfa, basınca küçülen düğme. Mürekkep dalgası kapalı (`NoSplash`).
- **Simge:** arayüz simgeleri `lucide_icons_flutter` (`LucideIcons300`, ince çizgi), tek renk mürekkep; renkli daire içinde simge yok. Kahve ekipmanı çizimleri (V60, cezve…) Lucide'de olmadığı için `LineGlyph` (1,5 çizgi) kalır.
- **Vurgu:** tek renk (`accent`), ekranın %10'undan azı: etkin durum noktası, sayaç, birincil eylem. Yazı taşıyan vurgu dolgusu `accentFill` (kontrast için bir ton koyu).
- **Yazı:** Archivo (başlık ve metin), Martian Mono (11 px büyük harf etiket ve sayı okuması). Dev okumalar 48-76 px sıkı aralıklı; her sayıda `AppTokens.tabular`. Gövde 16 sp; 11 px altı yok (KHV-HMI-028.2).
- **Köşe:** denetim 6 px, alt sayfa üst köşesi 14 px; hap biçimi yalnız 6 px durum noktasında.
- **Hareket:** `AppTokens.tactileSpring` (sönümlü, zıplamaz); sekme ve seçimde `HapticFeedback.lightImpact`, birincil durum değişiminde `mediumImpact`; sistemin "hareketi azalt" ayarına uyulur.
- **Kurallardan bilinçli sapmalar (erişilebilirlik önce):** `inkMuted` #6B6963 (önerilen #787670 11 px'te 4,5:1'i tutmuyor); gece paleti KB-040 gereği çok koyu değil (#2E2D2A).
- **Sıra:** önce token, sonra yalnız ana ekran; oranları onaylanmadan diğer ekranlara geçilmez. Göç sırasında `test/ui/design_rules_test.dart` cırcırdır: dosya başına yasak kullanım sayısı artamaz, azalınca `design_rules_baseline.json` güncellenir.

## Komutlar

```bash
cd packages/kahve_core && dart test
cd app && flutter test
cd app && flutter analyze --fatal-infos
python3 tool/trace.py --check
python3 tool/ui_audit.py --check
cd packages/kahve_core && dart test test_stres   # stres testleri
cd app && flutter test test_stres
```
