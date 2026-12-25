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

## Arayüz dili (KB-047 "Tezgâh")

Uygulama: evde kahve demleyene elindeki ekipmanla eşlik eden yardımcı. Çatı: Flutter. **Ekranın kahramanı fotogerçekçi kahve sahnesidir; arayüz nötr ve sessizdir.** Renk, ışık ve doku fotoğraftan gelir, arayüz süslemesinden değil. Denenip reddedilenler geri getirilmez: krem zemin ve turuncu/kil vurgu (KB-045), film arayüzü: tarama çizgisi, parıltı, köşe çerçevesi, gösterge halkası, büyük harfli eşaralıklı etiket (KB-046), düz çizgi film çizimler (KB-026, KB-027).

- **Sahne:** `lib/ui/brew_scene.dart` (`BrewScene`, `SceneThumb`). Görseller `tool/scenes/render.py` (Blender Cycles) ve `build.py` ile üretilir, elle düzenlenmez: `python tool/scenes/build.py` (`pip install bpy pillow`). Kare yerleri (`REGIONS`) iki dosyada aynıdır (test). `assets/scenes` toplamı 12 MB altında.
- **Canlılık:** seviye ve tempo `kahve_core` `brewLevel` / `pourPace`; ekranda ayrıca hesaplanmaz. Sürekli hareketler (buhar, kamera) "hareketi azalt" ayarında, `AmbientMotion.enabled = false` iken ve duraklatınca durur.
- **Işık (KB-048):** gündüz temasında aydınlık sabah sahnesi (`assets/scenes/day`), gecede akşam sahnesi; palet temaya uyar. Dinlenme sahnesi geniş kadrajdır (`BrewScene(wide: true)`); ekipmanın bütünü görünür. Paylaşım kartı hep gecedir (`photoTheme`).
- **Fotoğraf üstünde yazı:** zemine eriyen perde (gece koyu, gündüz açık); çıplak fotoğraf üstüne yazı konmaz (KHV-HMI-034). Rehber modda yazı sıvı yüzeyini örtmez.
- **Tek kaynak:** renk, aralık, köşe, yay ve yazı stilleri yalnız `lib/theme/app_tokens.dart` (`AppTokens`). `Color(...)` ve `BoxShadow` başka dosyada yazılmaz (test). `ColorScheme.fromSeed` yok.
- **Krom:** `AppBar`, `NavigationBar`, `ListTile`, `Card`, `AlertDialog`, `showDialog` ve süssüz `showModalBottomSheet` kullanılmaz; yerlerine `lib/ui/tactile.dart`: `HudBar`, `HudTile`, `HudSwitchTile`, `HudCheckTile`, `HudPanel`, `HudExpansion`, `showHudSheet`, `showHudDialog` + `HudDialog`. Mürekkep dalgası kapalı (`NoSplash`).
- **Simge:** `lucide_icons_flutter` (`LucideIcons300`), ince çizgi. Ekipman satırında fotoğraf (`SceneThumb`), yöntem dışı eşyada `LineGlyph`.
- **Vurgu:** zeminin karşıtı (gece açık, gündüz koyu); ekranda tek dolu birincil eylem. Uyarı ve hata `alert` (amber), her zaman simge ve metinle (KHV-HMI-035).
- **Yazı:** Figtree; sayılar eşit genişlikli (`AppTokens.tabular`). Etiketler cümle düzeninde, büyük harfe çevrilmez. Gövde 16 sp; 11 px altı yok (KHV-HMI-028.2).
- **Köşe:** sürekli eğri (`AppTokens.shape`): denetim 14, panel 20, alttan açılan 28; hap biçimi yok.
- **Hareket:** `AppTokens.tactileSpring`; sekme ve seçimde `HapticFeedback.lightImpact`, birincil durum değişiminde `mediumImpact`.
- `test/ui/design_rules_test.dart` sıfır sınırdır: `design_rules_baseline.json` boş, yasak bileşen hiçbir dosyada kullanılamaz.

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
