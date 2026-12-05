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

## Arayüz dili (KB-046 "Enstrüman", KB-045 temeli)

Uygulama: evde kahve demleyene elindeki ekipmanla eşlik eden yardımcı. Çatı: Flutter. Görünüm: film arayüzü (FUI) gibi okunan ölçüm cihazı; esin Territory Studio ve Gmunk'ın HUD ekranları. Krem zemin, turuncu/kil vurgu ve tırnaklı yazı kullanılmaz (genel yapay zekâ uygulaması görünümü). Taslak: [fütüristik yönler, C](https://claude.ai/artifact/A8nPsRASXyYBNwsyyXEiCo).

- **Tek kaynak:** renk, aralık, köşe, yay, parıltı ve yazı stilleri yalnız `lib/theme/app_tokens.dart` (`AppTokens`). `Color(...)` ve `BoxShadow` başka dosyada yazılmaz (test); parıltı `AppTokens.glowShadow` / `glowText` ile. Tema bu dosyadan kurulur; `ColorScheme.fromSeed` yok.
- **Yüzey:** gece koyu camgöbeği zemin (`canvas` #1B3136, KB-040 parlaklık sınırında), gömülü panel (`surfaceRecessed`), ince ışık çizgisi (`hairline`); gündüz ozalit kâğıdı. Derinlik gölgeyle değil çizgi, panel tonu ve vurgu parıltısıyla. `Card`, sıfırdan büyük `elevation` yok.
- **Efekt:** tarama çizgisi ve akan tarama ışığı (`ScanlineBackdrop`), köşe çerçevesi (`CornerFrame`), dönen çentikli gösterge (`GaugeRing`), renk kaymalı başlık (`GlitchText`). Sürekli hareketler sistemin "hareketi azalt" ayarında ve `AmbientMotion.enabled = false` iken durur.
- **Krom:** `AppBar`, `NavigationBar`, `ListTile`, `Card`, `AlertDialog`, `showDialog` ve süssüz `showModalBottomSheet` kullanılmaz; yerlerine `lib/ui/tactile.dart`: `HudBar`, `HudTile`, `HudSwitchTile`, `HudCheckTile`, `HudPanel`, `HudExpansion`, `showHudSheet`, `showHudDialog` + `HudDialog` (onay alttan açılır). Alt sayfa başlığı özgün yazımıyla, bölüm başlığı (`SectionTitle`) eşaralıklı. Mürekkep dalgası kapalı (`NoSplash`).
- **Simge:** `lucide_icons_flutter` (`LucideIcons300`), vurgu renginde ince çizgi. Kahve ekipmanı çizimleri `LineGlyph`.
- **Vurgu:** tek parlak renk (`accent`, camgöbeği), ekranın %10'undan azı: etkin durum, gösterge yayı, birincil eylem. Uyarı ve hata `alert` (amber), her zaman simge ve metinle (KHV-HMI-035).
- **Yazı:** Chakra Petch (başlık büyük harf ve ışıklı, metin, dev okumalar), JetBrains Mono (11 px büyük harf etiket, hizalı sayı satırı). Gövde 16 sp; 11 px altı yok (KHV-HMI-028.2).
- **Köşe:** kesik köşe (`AppTokens.chamfer`): denetim 8 px, birincil eylem 14 px; yuvarlak hap biçimi yok.
- **Hareket:** `AppTokens.tactileSpring`; sekme ve seçimde `HapticFeedback.lightImpact`, birincil durum değişiminde `mediumImpact`.
- **Sıra:** önce token, sonra ana ekran, onaydan sonra diğer ekranlar; göç tamamlandı (2026-12-05). `test/ui/design_rules_test.dart` artık sıfır sınırdır: `design_rules_baseline.json` boş, yasak bileşen hiçbir dosyada kullanılamaz.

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
