# Gereksinim-test izlenebilirliği

Bu dosya `python3 tool/trace.py` ile üretilir; elle düzenlemeyin.
Kaynak: `docs/kalite/matris.csv` (paylaşılan izlenebilirlik matrisinin
anlık görüntüsü) ve test dosyalarındaki gereksinim kimlikleri.

| Modül | Gereksinim | MVP | Otomatik testte | Manuel/yarı otomatik | İstisna |
| --- | ---: | ---: | ---: | ---: | ---: |
| Kurulum | 5 | 5 | 5 | 0 | 0 |
| Tarif ve hesaplayıcı | 14 | 13 | 13 | 0 | 0 |
| Rehber mod | 13 | 13 | 12 | 7 | 0 |
| Tat teşhisi | 7 | 6 | 6 | 0 | 0 |
| Ekipman rehberi | 6 | 6 | 4 | 1 | 2 |
| Günlük ve çekirdek | 9 | 8 | 8 | 0 | 0 |
| Deneyim formu | 17 | 0 | 1 | 0 | 0 |
| İçerik | 9 | 9 | 3 | 7 | 1 |
| Fonksiyonel olmayan | 64 | 38 | 33 | 27 | 5 |
| HMI | 42 | 41 | 38 | 16 | 0 |
| Günlük kullanım | 9 | 7 | 7 | 1 | 0 |
| Sosyal | 14 | 6 | 9 | 4 | 0 |
| Altyapı | 7 | 7 | 7 | 2 | 0 |
| Ayarlar | 3 | 3 | 3 | 0 | 0 |
| Yardım | 3 | 3 | 3 | 0 | 0 |
| Yönetim paneli | 6 | 1 | 1 | 0 | 1 |
| Terazi | 10 | 10 | 9 | 8 | 0 |
| Profil | 5 | 0 | 4 | 0 | 0 |
| Etkinlik | 27 | 0 | 24 | 1 | 0 |
| Akış | 59 | 0 | 52 | 0 | 0 |

## Ayrıntı

| Gereksinim | Öncelik | Otomasyon | Durum | Test dosyaları / gerekçe |
| --- | --- | --- | --- | --- |
| KHV-FR-ONB-001 | MVP | Otomatik | Testte | `app/test/ui/onboarding_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-ONB-002 | MVP | Otomatik | Testte | `app/test/ui/measures_test.dart`, `app/test/ui/onboarding_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-ONB-003 | MVP | Otomatik | Testte | `app/test/ui/corner_test.dart`, `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-ONB-004 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-ONB-005 | MVP | Otomatik | Testte | `app/test/ui/onboarding_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-001 | MVP | Otomatik | Testte | `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-002 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-RCP-003 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-004 | MVP | Otomatik | Testte | `app/test/ui/measures_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-005 | MVP | Otomatik | Testte | `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-006 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-RCP-007 | MVP | Otomatik | Testte | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-008 | MVP | Otomatik | Testte | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-009 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-BRW-001 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-BRW-002 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-BRW-003 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-FR-BRW-004 | MVP | Manuel | Manuel kontrol | Cihaz (test planı) |
| KHV-FR-BRW-005 | MVP | Manuel | Testte | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-006 | MVP | Otomatik | Testte | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-007 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart` |
| KHV-FR-BRW-008 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-DIA-001 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-DIA-002 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/dial_in_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-DIA-003 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/dial_in_test.dart` |
| KHV-FR-DIA-004 | MVP | Otomatik | Testte | `packages/kahve_core/test/dial_in_test.dart` |
| KHV-FR-DIA-005 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/dial_in_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-DIA-006 | MVP | Otomatik | Testte | `app/test_stres/veri_stres_test.dart`, `packages/kahve_core/test/dial_in_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-DIA-007 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-EQP-001 | MVP | Otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-EQP-002 | MVP | Otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-EQP-003 | MVP | Otomatik | İstisna | Ürün sahibi kararı (2026-11-25): marka/model kataloğu reklam izlenimi verdiği için kaldırıldı; ekipman rehberi yalnız kriter anlatır (KB-017). Gereksinim dokümanında madde güncellenmeli. |
| KHV-FR-EQP-004 | MVP | Otomatik | Testte | `app/test/ui/corner_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/corner_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-EQP-005 | MVP | Otomatik | İstisna | Ürün sahibi kararı (2026-11-25): katalog modeli sayfası katalogla birlikte kaldırıldı (KB-017). Gereksinim dokümanında madde güncellenmeli. |
| KHV-FR-EQP-006 | MVP | Yarı otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-LOG-001 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-LOG-002 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart`, `app/test_stres/arayuz_stres_test.dart` |
| KHV-FR-LOG-003 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-LOG-004 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-LOG-005 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-001 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-002 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-003 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-004 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-005 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-006 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-007 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-COM-008 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-009 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-010 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-011 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-012 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-013 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-014 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-015 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-016 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-COM-017 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-CNT-001 | MVP | Manuel | Testte | `packages/kahve_core/test/misc_test.dart` |
| KHV-CNT-002 | MVP | Otomatik | Testte | `packages/kahve_core/test/misc_test.dart` |
| KHV-CNT-003 | MVP | Manuel | Manuel kontrol | İçerik incelemesi (test planı) |
| KHV-CNT-004 | MVP | Yarı otomatik | İstisna | Ürün sahibi kararı (2026-11-25): doğrulama tarihi tutulacak katalog kaydı kalmadı (KB-017). Gereksinim dokümanında madde güncellenmeli. |
| KHV-CNT-005 | MVP | Manuel | Manuel kontrol | İçerik incelemesi (test planı) |
| KHV-CNT-006 | MVP | Otomatik | Testte | `packages/kahve_core/test/misc_test.dart` |
| KHV-NFR-001 | MVP | Yarı otomatik | Testte | `app/integration_test/performans_test.dart`, `app/test/ui/brew_scene_test.dart` |
| KHV-NFR-002 | MVP | Yarı otomatik | Testte | `packages/kahve_core/test_stres/timer_stres_test.dart` |
| KHV-NFR-003 | MVP | Manuel | Testte | `app/test_stres/arayuz_stres_test.dart`, `packages/kahve_core/test/brew_timer_test.dart`, `packages/kahve_core/test_stres/timer_stres_test.dart` |
| KHV-NFR-004 | MVP | Yarı otomatik | Testte | `app/test/ui/ads_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-NFR-005 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-006 | MVP | Yarı otomatik | Testte | `app/test/ui/requirements_test.dart` |
| KHV-NFR-007 | MVP | Yarı otomatik | Testte | `app/test/ui/requirements_test.dart` |
| KHV-NFR-008 | MVP | Yarı otomatik | Testte | `app/test/ui/pages_test.dart` |
| KHV-NFR-009 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_scene_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-NFR-010 | MVP / S2 | Otomatik | Testte | `app/test/ui/screens_test.dart` |
| KHV-NFR-011 | MVP | Otomatik | İstisna | Uygulama sürümü olmadan içerik güncellemesi sunucu/CMS gerektirir; ContentBundle sürümlü ve doğrulamalı olduğu için istemci tarafı hazır. |
| KHV-NFR-012 | MVP | Otomatik | Testte | `app/test/ui/onboarding_test.dart` |
| KHV-NFR-013 | S2 | Manuel | Manuel kontrol | Hukuki inceleme + Entegrasyon (test planı) |
| KHV-NFR-014 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-015 | MVP | Yarı otomatik | Testte | `app/test/ui/requirements_test.dart` |
| KHV-NFR-016 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-017 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart` |
| KHV-NFR-018 | MVP | Manuel | Manuel kontrol | Kod incelemesi (test planı) |
| KHV-NFR-019 | MVP | Otomatik | Testte | `.github/workflows/ci.yml` |
| KHV-NFR-020 | MVP | Otomatik | Testte | `.github/workflows/ci.yml` |
| KHV-NFR-021 | MVP | Otomatik | Testte | `.github/workflows/ci.yml` |
| KHV-NFR-022 | MVP | Manuel | Manuel kontrol | Kod incelemesi (test planı) |
| KHV-HMI-001 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/brew_scene_test.dart`, `packages/kahve_core/test/brew_level_test.dart` |
| KHV-HMI-002 | MVP | Manuel | Manuel kontrol | Kullanılabilirlik (test planı) |
| KHV-HMI-003 | MVP | Otomatik | Testte | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-004 | MVP | Otomatik | Testte | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-005 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/requirements_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-006 | MVP | Otomatik | Testte | `app/test_stres/arayuz_stres_test.dart` |
| KHV-HMI-007 | MVP | Manuel | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-HMI-008 | S2 | Manuel | Manuel kontrol | Cihaz (test planı) |
| KHV-HMI-009 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_flow_test.dart`, `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/tactile_test.dart`, `app/test_stres/arayuz_stres_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-010 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-011 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-012 | MVP | Otomatik | Testte | `app/test/ui/memories_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-HMI-013 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-HMI-014 | MVP | Manuel | Manuel kontrol | İçerik incelemesi (test planı) |
| KHV-HMI-015 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-HMI-016 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/onboarding_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-HMI-017 | MVP | Otomatik | Testte | `packages/kahve_core/test/misc_test.dart` |
| KHV-HMI-018 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart` |
| KHV-HMI-019 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-020 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-021 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart` |
| KHV-HMI-022 | MVP | Manuel | Testte | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-023 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/drafts_test.dart` |
| KHV-HMI-024 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_flow_test.dart` |
| KHV-HMI-025 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-HMI-026 | MVP | Yarı otomatik | Testte | `app/test/ui/pages_test.dart` |
| KHV-HMI-027 | MVP | Yarı otomatik | Testte | `app/test/ui/corner_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-HMI-028 | MVP | Otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-029 | MVP | Yarı otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-HMI-030 | MVP | Yarı otomatik | Testte | `app/test/ui/requirements_test.dart` |
| KHV-HMI-031 | MVP | Yarı otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_scene_test.dart`, `app/test/ui/line_icons_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-HMI-032 | MVP | Otomatik | Testte | `app/test/ui/corner_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-033 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/design_rules_test.dart`, `app/test/ui/tactile_test.dart` |
| KHV-HMI-034 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_scene_test.dart` |
| KHV-HMI-035 | MVP | Yarı otomatik | Testte | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-036 | MVP | Otomatik | Testte | `app/test/ui/accessibility_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-HMI-037 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-HMI-038 | MVP | Otomatik | Testte | `app/test/ui/ads_test.dart`, `app/test/ui/onboarding_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-HMI-039 | MVP | Yarı otomatik | Testte | `app/test/ui/ads_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-HMI-040 | MVP | Yarı otomatik | Testte | `app/test/ui/drafts_test.dart` |
| KHV-HMI-041 | MVP | Manuel | Manuel kontrol | Kullanılabilirlik (test planı) |
| KHV-NFR-023 | MVP | Yarı otomatik | Testte | `app/integration_test/performans_test.dart`, `app/test_stres/arayuz_stres_test.dart`, `app/test_stres/veri_stres_test.dart` |
| KHV-NFR-024 | MVP | Manuel | Manuel kontrol | Test planı incelemesi (test planı) |
| KHV-NFR-025 | MVP | Manuel | Manuel kontrol | Sürüm geçidi (test planı) |
| KHV-FR-ENG-001 | MVP | Otomatik | Testte | `app/test/state/engagement_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-002 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-003 | MVP | Otomatik | Testte | `app/test/data/database_test.dart`, `app/test_stres/veri_stres_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-ENG-004 | MVP | Otomatik | Testte | `app/test/state/engagement_test.dart`, `app/test_stres/veri_stres_test.dart` |
| KHV-FR-ENG-005 | MVP | Otomatik | Testte | `app/test/state/engagement_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-ENG-006 | S2 | Manuel | Manuel kontrol | Cihaz (test planı) |
| KHV-FR-ENG-007 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-ENG-008 | MVP | Otomatik | Testte | `app/test/state/engagement_test.dart`, `app/test/ui/elements_test.dart`, `app/test_stres/veri_stres_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-SOC-001 | MVP | Otomatik | Testte | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-002 | MVP | Manuel | Testte | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-003 | MVP | Yarı otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-SOC-004 | MVP | Otomatik | Testte | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-SOC-005 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-SOC-006 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-SOC-007 | S3 adayı | Yarı otomatik | Manuel kontrol | Entegrasyon (test planı) |
| KHV-FR-SOC-008 | S3 adayı | Manuel | Manuel kontrol | Sistem testi (test planı) |
| KHV-ARC-001 | MVP | Otomatik | Testte | `app/test/data/portability_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-ARC-002 | MVP | Yarı otomatik | Testte | `app/test/data/portability_test.dart` |
| KHV-ARC-003 | MVP | Yarı otomatik | Testte | `app/test/ui/drafts_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-ARC-004 | MVP | Otomatik | Testte | `app/test/data/database_test.dart`, `app/test/data/portability_test.dart` |
| KHV-ARC-005 | MVP | Otomatik | Testte | `packages/kahve_core/test/notifications_test.dart` |
| KHV-ARC-006 | MVP | Otomatik | Testte | `app/test/ui/ads_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-RCP-010 | MVP | Otomatik | Testte | `app/test/ui/memories_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-011 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-RCP-012 | MVP | Otomatik | Testte | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-013 | MVP | Otomatik | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-FR-RCP-014 | MVP | Otomatik | Testte | `app/test/data/database_test.dart` |
| KHV-FR-BRW-009 | MVP | Yarı otomatik | Testte | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/brew_timer_test.dart`, `packages/kahve_core/test_stres/timer_stres_test.dart` |
| KHV-FR-BRW-010 | MVP | Otomatik | Testte | `app/test/ui/platform_features_test.dart` |
| KHV-FR-BRW-011 | MVP | Yarı otomatik | Testte | `app/test/data/database_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-012 | MVP | Manuel | Testte | `app/test/ui/brew_flow_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-FR-BRW-013 | MVP | Manuel | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-FR-LOG-006 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-LOG-007 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart` |
| KHV-FR-LOG-008 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-LOG-009 | MVP | Otomatik | Testte | `app/test/data/database_test.dart` |
| KHV-FR-SET-001 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-SET-002 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-SET-003 | MVP | Otomatik | Testte | `app/test/data/database_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-FR-HLP-001 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-HLP-002 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-HLP-003 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-FR-ENG-009 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-SOC-009 | MVP | Otomatik | Testte | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/misc_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-SOC-010 | MVP | Otomatik | Testte | `app/test/ui/memories_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-CNT-007 | MVP | Manuel | Manuel kontrol | İçerik incelemesi (test planı) |
| KHV-CNT-008 | MVP | Manuel | Manuel kontrol | İçerik incelemesi (test planı) |
| KHV-CNT-009 | MVP | Manuel | Manuel kontrol | İçerik incelemesi (test planı) |
| KHV-FR-ADM-001 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-ADM-002 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-ADM-003 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-ADM-004 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-ADM-005 | MVP | Otomatik | İstisna | İçerik yönetim arayüzü sunucu altyapısı kararına bağlı (Bölüm 10 açık konu: Firebase/Supabase/özel API). İçerik şimdilik tool/build_content.py ile sürümlenip uygulamaya gömülüyor. |
| KHV-NFR-026 | MVP | Yarı otomatik | Testte | `packages/kahve_core/test/misc_test.dart` |
| KHV-NFR-027 | MVP | Otomatik | İstisna | Değişen içerik kayıtlarının indirilmesi sunucu/CMS gerektirir (KHV-NFR-011 ile aynı karar). |
| KHV-NFR-028 | MVP | Otomatik | Testte | `app/test/data/database_test.dart`, `app/test/data/migration_test.dart` |
| KHV-NFR-029 | MVP | Otomatik | İstisna | Desteklenen minimum sürüm bilgisi sunucudan okunur; sunucu altyapısı seçilmedi. |
| KHV-NFR-030 | MVP | Manuel | Testte | `app/test/data/database_test.dart`, `app/test/data/portability_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart`, `app/test_stres/veri_stres_test.dart` |
| KHV-NFR-031 | MVP | Otomatik | Testte | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-NFR-032 | MVP | Otomatik | Testte | `.github/workflows/ci.yml`, `app/test/ui/brew_scene_test.dart` |
| KHV-NFR-033 | MVP | Otomatik | İstisna | Çökme raporlama servisi seçilmedi (ör. Sentry/Crashlytics). Servis seçilene kadar rıza anahtarı gizli (özellik bayrağı crashReports); açıldığında varsayılan kapalı (elements_test; KB-034). |
| KHV-NFR-038 | S2 | Yarı otomatik | Manuel kontrol | Cihaz + Güvenlik (test planı) |
| KHV-NFR-039 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-034 | MVP | Yarı otomatik | Testte | `app/test/ui/ads_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-NFR-035 | MVP | Manuel | Manuel kontrol | Sürüm geçidi (test planı) |
| KHV-NFR-036 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-NFR-037 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-NFR-040 | MVP | Otomatik | Testte | `.github/workflows/ci.yml` |
| KHV-NFR-041 | MVP | Otomatik | Testte | `.github/workflows/ci.yml` |
| KHV-NFR-042 | MVP | Otomatik | Testte | `.github/workflows/ci.yml` |
| KHV-NFR-043 | MVP | Manuel | Manuel kontrol | Sürüm geçidi (test planı) |
| KHV-NFR-044 | MVP | Otomatik | İstisna | Analitik servisi seçilmedi. Olay kaydı (KHV-ARC-004) ve rıza ayarı hazır; ölçütler servis seçilince bağlanır. |
| KHV-HMI-042 | MVP | Otomatik | Testte | `app/test/ui/crud_test.dart` |
| KHV-ARC-007 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-001 | MVP | Manuel | Testte | `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-002 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-003 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-004 | MVP | Yarı otomatik | Testte | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/brew_level_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-005 | MVP | Yarı otomatik | Testte | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-006 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-007 | MVP | Yarı otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-008 | MVP | Manuel | Manuel kontrol | Cihaz (test planı) |
| KHV-FR-SCL-009 | MVP | Otomatik | Testte | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-010 | MVP | Yarı otomatik | Testte | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-NFR-045 | S2 | Manuel | Manuel kontrol | Hukuki inceleme + Sürüm geçidi (test planı) |
| KHV-FR-PRO-001 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-002 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-003 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-004 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-PRO-005 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-011 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-012 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-013 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-SOC-014 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-001 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-002 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-003 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-004 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-005 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-006 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-007 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-008 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-009 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-010 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-011 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-012 | S2 | Yarı otomatik | Manuel kontrol | Hukuki inceleme + Widget (test planı) |
| KHV-FR-EVT-013 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-ADM-006 | S2 | Otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-NFR-046 | S2 | Yarı otomatik | Testte | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-FED-001 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-002 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-003 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-004 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-005 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-006 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-007 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-008 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-009 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-010 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-011 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-012 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-013 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-014 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-015 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-016 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-017 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-018 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-019 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-020 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-021 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-022 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-023 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-024 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-025 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-026 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-027 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-028 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-029 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-030 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-031 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-032 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-033 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-034 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-035 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-036 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-037 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-038 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-039 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-040 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-041 | S2 | Otomatik | Testte | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-042 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-043 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-044 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-045 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-046 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-047 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-EVT-014 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-015 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-016 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-017 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-018 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-019 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-020 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-021 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-022 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-023 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-EVT-024 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-EVT-025 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-026 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-047 | S2 | Yarı otomatik | Manuel kontrol | Sunucu (emülatör) (test planı) |
| KHV-NFR-048 | S2 | Otomatik | Testte | `app/test/data/firebase_boundary_test.dart` |
| KHV-NFR-049 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-050 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-051 | S2 | Manuel | Manuel kontrol | Doküman incelemesi (test planı) |
| KHV-NFR-052 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-053 | S2 | Yarı otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-054 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-055 | S2 | Manuel | Manuel kontrol | Doküman incelemesi (test planı) |
| KHV-NFR-056 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-057 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-058 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-059 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-048 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-049 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-050 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-051 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-052 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-053 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-054 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-055 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-056 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-057 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-FED-058 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-059 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-060 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-061 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-062 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-063 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-NFR-064 | S2 | Otomatik | Sonraki sürüm |  |
| KHV-FR-EVT-027 | S2 | Otomatik | Testte | `packages/kahve_core/test/feed_test.dart` |

## Atomik maddeler

Kaynak: `docs/kalite/gereksinimler.csv` (`tool/req_lint.py` atomikliği denetler). Bileşik maddeler alt kimliklere ayrılmıştır (ör. KHV-FR-EVT-004.2).

581 atomik maddeden 311 tanesi testte.

| Atomik madde | Üst madde | Öncelik | Doğrulama | Durum |
| --- | --- | --- | --- | --- |
| KHV-FR-ONB-001.1 | KHV-FR-ONB-001 | MVP | T | `app/test/ui/onboarding_test.dart` |
| KHV-FR-ONB-001.2 | KHV-FR-ONB-001 | MVP | T | Testsiz |
| KHV-FR-ONB-001.3 | KHV-FR-ONB-001 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-FR-ONB-001.4 | KHV-FR-ONB-001 | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/onboarding_test.dart` |
| KHV-FR-ONB-001.5 | KHV-FR-ONB-001 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-FR-ONB-002 | - | MVP | T | `app/test/ui/measures_test.dart`, `app/test/ui/onboarding_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-ONB-003 | - | MVP | T | `app/test/ui/corner_test.dart`, `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-ONB-004.1 | KHV-FR-ONB-004 | MVP | T | Testsiz |
| KHV-FR-ONB-004.2 | KHV-FR-ONB-004 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-ONB-005.1 | KHV-FR-ONB-005 | MVP | T | `app/test/ui/onboarding_test.dart` |
| KHV-FR-ONB-005.2 | KHV-FR-ONB-005 | MVP | T | `app/test/ui/onboarding_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-001 | - | MVP | T+İ | `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-002 | - | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-RCP-003 | - | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-004 | - | MVP | T | `app/test/ui/measures_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-005 | - | MVP | T | `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-006 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-RCP-007.1 | KHV-FR-RCP-007 | MVP | T | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-007.2 | KHV-FR-RCP-007 | MVP | T | Testsiz |
| KHV-FR-RCP-008 | - | MVP | T | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-009.1 | KHV-FR-RCP-009 | S2 | T | Testsiz |
| KHV-FR-RCP-009.2 | KHV-FR-RCP-009 | S2 | T | Testsiz |
| KHV-FR-BRW-001 | - | MVP | T | `app/test/ui/brew_flow_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-BRW-002.1 | KHV-FR-BRW-002 | MVP | T | `app/test/ui/brew_flow_test.dart` |
| KHV-FR-BRW-002.2 | KHV-FR-BRW-002 | MVP | T | Testsiz |
| KHV-FR-BRW-002.3 | KHV-FR-BRW-002 | MVP | T | Testsiz |
| KHV-FR-BRW-003.1 | KHV-FR-BRW-003 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-FR-BRW-003.2 | KHV-FR-BRW-003 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-FR-BRW-003.3 | KHV-FR-BRW-003 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-FR-BRW-004 | - | MVP | T | Testsiz |
| KHV-FR-BRW-005.1 | KHV-FR-BRW-005 | MVP | T | Testsiz |
| KHV-FR-BRW-005.2 | KHV-FR-BRW-005 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-BRW-006.1 | KHV-FR-BRW-006 | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-006.2 | KHV-FR-BRW-006 | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-006.3 | KHV-FR-BRW-006 | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-007.1 | KHV-FR-BRW-007 | MVP | T | `app/test/ui/brew_flow_test.dart` |
| KHV-FR-BRW-007.2 | KHV-FR-BRW-007 | MVP | T | `app/test/ui/brew_flow_test.dart` |
| KHV-FR-BRW-008.1 | KHV-FR-BRW-008 | MVP | T | Testsiz |
| KHV-FR-BRW-008.2 | KHV-FR-BRW-008 | MVP | T | `app/test/ui/scale_test.dart` |
| KHV-FR-BRW-008.3 | KHV-FR-BRW-008 | MVP | T | `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-BRW-008.4 | KHV-FR-BRW-008 | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-DIA-001 | - | MVP | T | `app/test/ui/brew_flow_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-DIA-002 | - | MVP | T | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/dial_in_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-DIA-003 | - | MVP | T | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/dial_in_test.dart` |
| KHV-FR-DIA-004 | - | MVP | T | `packages/kahve_core/test/dial_in_test.dart` |
| KHV-FR-DIA-005 | - | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/dial_in_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-DIA-006 | - | MVP | T | `app/test_stres/veri_stres_test.dart`, `packages/kahve_core/test/dial_in_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-DIA-007 | - | S2 | T | Testsiz |
| KHV-FR-EQP-001 | - | MVP | T | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-EQP-002 | - | MVP | T+İ | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-EQP-003 | - | MVP | T | Testsiz |
| KHV-FR-EQP-004 | - | MVP | T | `app/test/ui/corner_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart`, `packages/kahve_core/test/corner_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-EQP-005.1 | KHV-FR-EQP-005 | MVP | T | Testsiz |
| KHV-FR-EQP-005.2 | KHV-FR-EQP-005 | MVP | T | Testsiz |
| KHV-FR-EQP-006 | - | MVP | İ+T | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-LOG-001 | - | MVP | T | `app/test/ui/brew_flow_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-LOG-002 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart`, `app/test_stres/arayuz_stres_test.dart` |
| KHV-FR-LOG-003 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-LOG-004.1 | KHV-FR-LOG-004 | MVP | T | Testsiz |
| KHV-FR-LOG-004.2 | KHV-FR-LOG-004 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-FR-LOG-005 | - | S2 | T | Testsiz |
| KHV-FR-COM-001 | - | S2 | T | Testsiz |
| KHV-FR-COM-002 | - | S2 | T | Testsiz |
| KHV-FR-COM-003.1 | KHV-FR-COM-003 | S2 | T | Testsiz |
| KHV-FR-COM-003.2 | KHV-FR-COM-003 | S2 | T | Testsiz |
| KHV-FR-COM-004.1 | KHV-FR-COM-004 | S2 | T | Testsiz |
| KHV-FR-COM-004.2 | KHV-FR-COM-004 | S2 | T | Testsiz |
| KHV-FR-COM-005 | - | S2 | T | Testsiz |
| KHV-FR-COM-006.1 | KHV-FR-COM-006 | S2 | T | Testsiz |
| KHV-FR-COM-006.2 | KHV-FR-COM-006 | S2 | T | Testsiz |
| KHV-FR-COM-006.3 | KHV-FR-COM-006 | S2 | T | Testsiz |
| KHV-FR-COM-007.1 | KHV-FR-COM-007 | S2 | T | Testsiz |
| KHV-FR-COM-007.2 | KHV-FR-COM-007 | S2 | T | Testsiz |
| KHV-FR-COM-008.1 | KHV-FR-COM-008 | S2 | T | Testsiz |
| KHV-FR-COM-008.2 | KHV-FR-COM-008 | S2 | T | Testsiz |
| KHV-FR-COM-009 | - | S2 | T | Testsiz |
| KHV-FR-COM-010 | - | S2 | T | Testsiz |
| KHV-FR-COM-011 | - | S2 | T | Testsiz |
| KHV-FR-COM-012.1 | KHV-FR-COM-012 | S2 | T | Testsiz |
| KHV-FR-COM-012.2 | KHV-FR-COM-012 | S2 | T | Testsiz |
| KHV-FR-COM-013.1 | KHV-FR-COM-013 | S2 | T | Testsiz |
| KHV-FR-COM-013.2 | KHV-FR-COM-013 | S2 | T | Testsiz |
| KHV-FR-COM-013.3 | KHV-FR-COM-013 | S2 | T | Testsiz |
| KHV-FR-COM-014.1 | KHV-FR-COM-014 | S2 | T | Testsiz |
| KHV-FR-COM-014.2 | KHV-FR-COM-014 | S2 | T | Testsiz |
| KHV-FR-COM-014.3 | KHV-FR-COM-014 | S2 | T | Testsiz |
| KHV-FR-COM-015.1 | KHV-FR-COM-015 | S2 | T | Testsiz |
| KHV-FR-COM-015.2 | KHV-FR-COM-015 | S2 | T | Testsiz |
| KHV-FR-COM-016.1 | KHV-FR-COM-016 | S2 | T | Testsiz |
| KHV-FR-COM-016.2 | KHV-FR-COM-016 | S2 | T | Testsiz |
| KHV-FR-COM-016.3 | KHV-FR-COM-016 | S2 | T | Testsiz |
| KHV-FR-COM-017 | - | S2 | T | Testsiz |
| KHV-CNT-001 | - | MVP | İ+G | `packages/kahve_core/test/misc_test.dart` |
| KHV-CNT-002 | - | MVP | T+İ | `packages/kahve_core/test/misc_test.dart` |
| KHV-CNT-003 | - | MVP | İ | Testsiz |
| KHV-CNT-004.1 | KHV-CNT-004 | MVP | İ+T | Testsiz |
| KHV-CNT-004.2 | KHV-CNT-004 | MVP | İ | Testsiz |
| KHV-CNT-005.1 | KHV-CNT-005 | MVP | İ | Testsiz |
| KHV-CNT-005.2 | KHV-CNT-005 | MVP | İ | Testsiz |
| KHV-CNT-005.3 | KHV-CNT-005 | MVP | İ | Testsiz |
| KHV-CNT-006 | - | MVP | T+İ | `packages/kahve_core/test/misc_test.dart` |
| KHV-NFR-001 | - | MVP | T | `app/integration_test/performans_test.dart`, `app/test/ui/brew_scene_test.dart` |
| KHV-NFR-002 | - | MVP | T | `packages/kahve_core/test_stres/timer_stres_test.dart` |
| KHV-NFR-003 | - | MVP | T | `app/test_stres/arayuz_stres_test.dart`, `packages/kahve_core/test/brew_timer_test.dart`, `packages/kahve_core/test_stres/timer_stres_test.dart` |
| KHV-NFR-004 | - | MVP | T | `app/test/ui/ads_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-NFR-005.1 | KHV-NFR-005 | S2 | T | Testsiz |
| KHV-NFR-005.2 | KHV-NFR-005 | S2 | T | Testsiz |
| KHV-NFR-005.3 | KHV-NFR-005 | S2 | T | Testsiz |
| KHV-NFR-006.1 | KHV-NFR-006 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-NFR-006.2 | KHV-NFR-006 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-NFR-007.1 | KHV-NFR-007 | MVP | T+İ | `app/test/ui/requirements_test.dart` |
| KHV-NFR-007.2 | KHV-NFR-007 | MVP | T+G | `app/test/ui/requirements_test.dart` |
| KHV-NFR-008.1 | KHV-NFR-008 | MVP | T | `app/test/ui/pages_test.dart` |
| KHV-NFR-008.2 | KHV-NFR-008 | MVP | T | Testsiz |
| KHV-NFR-008.3 | KHV-NFR-008 | MVP | T | Testsiz |
| KHV-NFR-009.1 | KHV-NFR-009 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-NFR-009.2 | KHV-NFR-009 | MVP | T | `app/test/ui/accessibility_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-NFR-010.1 | KHV-NFR-010 | MVP / S2 | T+İ | Testsiz |
| KHV-NFR-010.2 | KHV-NFR-010 | MVP / S2 | T+İ | Testsiz |
| KHV-NFR-010.3 | KHV-NFR-010 | MVP / S2 | T+İ | Testsiz |
| KHV-NFR-011 | - | MVP | T | Testsiz |
| KHV-NFR-012.1 | KHV-NFR-012 | MVP | T | `app/test/ui/onboarding_test.dart` |
| KHV-NFR-012.2 | KHV-NFR-012 | MVP | T | Testsiz |
| KHV-NFR-013.1 | KHV-NFR-013 | S2 | İ+T | Testsiz |
| KHV-NFR-013.2 | KHV-NFR-013 | S2 | T+İ | Testsiz |
| KHV-NFR-013.3 | KHV-NFR-013 | S2 | İ+T | Testsiz |
| KHV-NFR-014.1 | KHV-NFR-014 | S2 | T | Testsiz |
| KHV-NFR-014.2 | KHV-NFR-014 | S2 | T | Testsiz |
| KHV-NFR-014.3 | KHV-NFR-014 | S2 | T | Testsiz |
| KHV-NFR-015.1 | KHV-NFR-015 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-NFR-015.2 | KHV-NFR-015 | MVP | T | Testsiz |
| KHV-NFR-016 | - | S2 | A | Testsiz |
| KHV-NFR-017 | - | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-NFR-018.1 | KHV-NFR-018 | MVP | İ | Testsiz |
| KHV-NFR-018.2 | KHV-NFR-018 | MVP | İ | Testsiz |
| KHV-NFR-019.1 | KHV-NFR-019 | MVP | T | Testsiz |
| KHV-NFR-019.2 | KHV-NFR-019 | MVP | T | Testsiz |
| KHV-NFR-020.1 | KHV-NFR-020 | MVP | T | Testsiz |
| KHV-NFR-020.2 | KHV-NFR-020 | MVP | T | Testsiz |
| KHV-NFR-021 | - | MVP | T+İ | `.github/workflows/ci.yml` |
| KHV-NFR-022 | - | MVP | İ | Testsiz |
| KHV-HMI-001.1 | KHV-HMI-001 | MVP | T | `app/test/ui/brew_flow_test.dart` |
| KHV-HMI-001.2 | KHV-HMI-001 | MVP | T | Testsiz |
| KHV-HMI-001.3 | KHV-HMI-001 | MVP | T | Testsiz |
| KHV-HMI-001.4 | KHV-HMI-001 | MVP | T | Testsiz |
| KHV-HMI-002 | - | MVP | G | Testsiz |
| KHV-HMI-003.1 | KHV-HMI-003 | MVP | T | Testsiz |
| KHV-HMI-003.2 | KHV-HMI-003 | MVP | T | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-003.3 | KHV-HMI-003 | MVP | T | Testsiz |
| KHV-HMI-004.1 | KHV-HMI-004 | MVP | T | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-004.2 | KHV-HMI-004 | MVP | T | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-005.1 | KHV-HMI-005 | MVP | T | `app/test/ui/requirements_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-005.2 | KHV-HMI-005 | MVP | T | `app/test/ui/screens_test.dart` |
| KHV-HMI-006 | - | MVP | T | `app/test_stres/arayuz_stres_test.dart` |
| KHV-HMI-007 | - | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-HMI-008 | - | S2 | T | Testsiz |
| KHV-HMI-009.1 | KHV-HMI-009 | MVP | T | `app/test/ui/brew_flow_test.dart` |
| KHV-HMI-009.2 | KHV-HMI-009 | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-010 | - | MVP | T | `app/test/ui/brew_flow_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-011.1 | KHV-HMI-011 | MVP | T | Testsiz |
| KHV-HMI-011.2 | KHV-HMI-011 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-HMI-011.3 | KHV-HMI-011 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-HMI-011.4 | KHV-HMI-011 | MVP | T | Testsiz |
| KHV-HMI-012 | - | MVP | T | `app/test/ui/memories_test.dart`, `packages/kahve_core/test/calculator_test.dart` |
| KHV-HMI-013.1 | KHV-HMI-013 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-013.2 | KHV-HMI-013 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-013.3 | KHV-HMI-013 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-013.4 | KHV-HMI-013 | MVP | T | Testsiz |
| KHV-HMI-014 | - | MVP | İ | Testsiz |
| KHV-HMI-015.1 | KHV-HMI-015 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-HMI-015.2 | KHV-HMI-015 | MVP | T | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-HMI-016.1 | KHV-HMI-016 | MVP | T | Testsiz |
| KHV-HMI-016.2 | KHV-HMI-016 | MVP | T | Testsiz |
| KHV-HMI-016.3 | KHV-HMI-016 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-HMI-017.1 | KHV-HMI-017 | MVP | T | Testsiz |
| KHV-HMI-017.2 | KHV-HMI-017 | MVP | T | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-HMI-017.3 | KHV-HMI-017 | MVP | T | `app/test/ui/screens_test.dart` |
| KHV-HMI-018 | - | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-HMI-019 | - | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-020.1 | KHV-HMI-020 | MVP | T | Testsiz |
| KHV-HMI-020.2 | KHV-HMI-020 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-021.1 | KHV-HMI-021 | MVP | T+İ | `app/test/ui/brew_flow_test.dart` |
| KHV-HMI-021.2 | KHV-HMI-021 | MVP | T+İ | Testsiz |
| KHV-HMI-021.3 | KHV-HMI-021 | MVP | T+İ | Testsiz |
| KHV-HMI-022 | - | MVP | T | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-HMI-023 | - | MVP | T | `app/test/ui/brew_flow_test.dart`, `app/test/ui/drafts_test.dart` |
| KHV-HMI-024.1 | KHV-HMI-024 | MVP | T | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_flow_test.dart`, `app/test/ui/brew_scene_test.dart`, `app/test/ui/tactile_test.dart` |
| KHV-HMI-024.2 | KHV-HMI-024 | MVP | T | Testsiz |
| KHV-HMI-025.1 | KHV-HMI-025 | MVP | T | `app/test/ui/accessibility_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/tactile_test.dart` |
| KHV-HMI-025.2 | KHV-HMI-025 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-025.3 | KHV-HMI-025 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-026.1 | KHV-HMI-026 | MVP | T | `app/test/ui/pages_test.dart`, `app/test/ui/tactile_test.dart` |
| KHV-HMI-026.2 | KHV-HMI-026 | MVP | T | Testsiz |
| KHV-HMI-026.3 | KHV-HMI-026 | MVP | T | Testsiz |
| KHV-HMI-026.4 | KHV-HMI-026 | MVP | T | `app/test/ui/pages_test.dart` |
| KHV-HMI-027.1 | KHV-HMI-027 | MVP | T+İ | `app/test/ui/requirements_test.dart` |
| KHV-HMI-027.2 | KHV-HMI-027 | MVP | T+İ | `app/test/ui/requirements_test.dart` |
| KHV-HMI-027.3 | KHV-HMI-027 | MVP | T+İ | `app/test/ui/pages_test.dart` |
| KHV-HMI-027.4 | KHV-HMI-027 | MVP | T+İ | `app/test/ui/requirements_test.dart` |
| KHV-HMI-028.1 | KHV-HMI-028 | MVP | T | Testsiz |
| KHV-HMI-028.2 | KHV-HMI-028 | MVP | T | Testsiz |
| KHV-HMI-028.3 | KHV-HMI-028 | MVP | T | Testsiz |
| KHV-HMI-028.4 | KHV-HMI-028 | MVP | T | `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-028.5 | KHV-HMI-028 | MVP | T | Testsiz |
| KHV-HMI-029.1 | KHV-HMI-029 | MVP | T | Testsiz |
| KHV-HMI-029.2 | KHV-HMI-029 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-HMI-029.3 | KHV-HMI-029 | MVP | T | `app/test/ui/pages_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-HMI-030.1 | KHV-HMI-030 | MVP | T | `app/test/ui/requirements_test.dart` |
| KHV-HMI-030.2 | KHV-HMI-030 | MVP | T | Testsiz |
| KHV-HMI-031.1 | KHV-HMI-031 | MVP | T | Testsiz |
| KHV-HMI-031.2 | KHV-HMI-031 | MVP | G | Testsiz |
| KHV-HMI-031.3 | KHV-HMI-031 | MVP | G | Testsiz |
| KHV-HMI-032 | - | MVP | T | `app/test/ui/corner_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-HMI-033.1 | KHV-HMI-033 | MVP | T+İ | Testsiz |
| KHV-HMI-033.2 | KHV-HMI-033 | MVP | İ | Testsiz |
| KHV-HMI-033.3 | KHV-HMI-033 | MVP | T+İ | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-034 | - | MVP | T | `app/test/ui/accessibility_test.dart`, `app/test/ui/brew_scene_test.dart` |
| KHV-HMI-035.1 | KHV-HMI-035 | MVP | İ+T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-035.2 | KHV-HMI-035 | MVP | İ+T | Testsiz |
| KHV-HMI-036.1 | KHV-HMI-036 | MVP | T | `app/test/ui/accessibility_test.dart`, `app/test/ui/requirements_test.dart` |
| KHV-HMI-036.2 | KHV-HMI-036 | MVP | T | `app/test/ui/accessibility_test.dart` |
| KHV-HMI-036.3 | KHV-HMI-036 | MVP | T | Testsiz |
| KHV-HMI-037.1 | KHV-HMI-037 | MVP | T | Testsiz |
| KHV-HMI-037.2 | KHV-HMI-037 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-HMI-037.3 | KHV-HMI-037 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-HMI-037.4 | KHV-HMI-037 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-HMI-038 | - | MVP | T | `app/test/ui/ads_test.dart`, `app/test/ui/onboarding_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-HMI-039.1 | KHV-HMI-039 | MVP | T+İ | Testsiz |
| KHV-HMI-039.2 | KHV-HMI-039 | MVP | T+İ | `app/test/ui/ads_test.dart` |
| KHV-HMI-039.3 | KHV-HMI-039 | MVP | T+İ | `app/test/ui/elements_test.dart` |
| KHV-HMI-039.4 | KHV-HMI-039 | MVP | İ | Testsiz |
| KHV-HMI-040.1 | KHV-HMI-040 | MVP | T | `app/test/ui/drafts_test.dart` |
| KHV-HMI-040.2 | KHV-HMI-040 | MVP | T | `app/test/ui/drafts_test.dart` |
| KHV-HMI-041.1 | KHV-HMI-041 | MVP | İ | Testsiz |
| KHV-HMI-041.2 | KHV-HMI-041 | MVP | G | Testsiz |
| KHV-HMI-041.3 | KHV-HMI-041 | MVP | A | Testsiz |
| KHV-HMI-041.4 | KHV-HMI-041 | MVP | İ | Testsiz |
| KHV-NFR-023.1 | KHV-NFR-023 | MVP | T | Testsiz |
| KHV-NFR-023.2 | KHV-NFR-023 | MVP | T | Testsiz |
| KHV-NFR-023.3 | KHV-NFR-023 | MVP | T | Testsiz |
| KHV-NFR-023.4 | KHV-NFR-023 | MVP | A | Testsiz |
| KHV-NFR-023.5 | KHV-NFR-023 | MVP | T+İ | Testsiz |
| KHV-NFR-024 | - | MVP | İ | Testsiz |
| KHV-NFR-025 | - | MVP | İ | Testsiz |
| KHV-FR-ENG-001.1 | KHV-FR-ENG-001 | MVP | T | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-001.2 | KHV-FR-ENG-001 | MVP | T | Testsiz |
| KHV-FR-ENG-001.3 | KHV-FR-ENG-001 | MVP | T | Testsiz |
| KHV-FR-ENG-002.1 | KHV-FR-ENG-002 | MVP | T | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-002.2 | KHV-FR-ENG-002 | MVP | T | `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-003.1 | KHV-FR-ENG-003 | MVP | T | Testsiz |
| KHV-FR-ENG-003.2 | KHV-FR-ENG-003 | MVP | T | `app/test/data/database_test.dart`, `app/test_stres/veri_stres_test.dart` |
| KHV-FR-ENG-004 | - | MVP | T | `app/test/state/engagement_test.dart`, `app/test_stres/veri_stres_test.dart` |
| KHV-FR-ENG-005 | - | MVP | T | `app/test/state/engagement_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-ENG-006 | - | S2 | T | Testsiz |
| KHV-FR-ENG-007 | - | S2 | T | Testsiz |
| KHV-FR-ENG-008.1 | KHV-FR-ENG-008 | MVP | T | `app/test/ui/elements_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-008.2 | KHV-FR-ENG-008 | MVP | T | `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-ENG-008.3 | KHV-FR-ENG-008 | MVP | T | `app/test/state/engagement_test.dart`, `app/test_stres/veri_stres_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-SOC-001.1 | KHV-FR-SOC-001 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-001.2 | KHV-FR-SOC-001 | MVP | T | Testsiz |
| KHV-FR-SOC-001.3 | KHV-FR-SOC-001 | MVP | T | Testsiz |
| KHV-FR-SOC-002 | - | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-003.1 | KHV-FR-SOC-003 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-003.2 | KHV-FR-SOC-003 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-003.3 | KHV-FR-SOC-003 | MVP | G | Testsiz |
| KHV-FR-SOC-004 | - | MVP | T | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-SOC-005 | - | S2 | T | Testsiz |
| KHV-FR-SOC-006.1 | KHV-FR-SOC-006 | S2 | T | Testsiz |
| KHV-FR-SOC-006.2 | KHV-FR-SOC-006 | S2 | T | Testsiz |
| KHV-FR-SOC-007.1 | KHV-FR-SOC-007 | S3 adayı | T | Testsiz |
| KHV-FR-SOC-007.2 | KHV-FR-SOC-007 | S3 adayı | T | Testsiz |
| KHV-FR-SOC-008 | - | S3 adayı | G | Testsiz |
| KHV-ARC-001 | - | MVP | T | `app/test/data/portability_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-ARC-002 | - | MVP | A+T | `app/test/data/portability_test.dart` |
| KHV-ARC-003 | - | MVP | T | `app/test/ui/drafts_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-ARC-004 | - | MVP | T | `app/test/data/database_test.dart`, `app/test/data/portability_test.dart` |
| KHV-ARC-005 | - | MVP | T | `packages/kahve_core/test/notifications_test.dart` |
| KHV-ARC-006 | - | MVP | T | `app/test/ui/ads_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-RCP-010.1 | KHV-FR-RCP-010 | MVP | T | `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-010.2 | KHV-FR-RCP-010 | MVP | T | `packages/kahve_core/test/calculator_test.dart` |
| KHV-FR-RCP-011.1 | KHV-FR-RCP-011 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-RCP-011.2 | KHV-FR-RCP-011 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-RCP-012.1 | KHV-FR-RCP-012 | MVP | T | Testsiz |
| KHV-FR-RCP-012.2 | KHV-FR-RCP-012 | MVP | T | `app/test/ui/screens_test.dart`, `packages/kahve_core/test/misc_test.dart` |
| KHV-FR-RCP-013.1 | KHV-FR-RCP-013 | MVP | T | Testsiz |
| KHV-FR-RCP-013.2 | KHV-FR-RCP-013 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-RCP-013.3 | KHV-FR-RCP-013 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-RCP-013.4 | KHV-FR-RCP-013 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-RCP-014.1 | KHV-FR-RCP-014 | MVP | T | `app/test/data/database_test.dart` |
| KHV-FR-RCP-014.2 | KHV-FR-RCP-014 | MVP | T | Testsiz |
| KHV-FR-BRW-009.1 | KHV-FR-BRW-009 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-BRW-009.2 | KHV-FR-BRW-009 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-BRW-010.1 | KHV-FR-BRW-010 | MVP | T | Testsiz |
| KHV-FR-BRW-010.2 | KHV-FR-BRW-010 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-BRW-011.1 | KHV-FR-BRW-011 | MVP | T | Testsiz |
| KHV-FR-BRW-011.2 | KHV-FR-BRW-011 | MVP | T | `packages/kahve_core/test/brew_timer_test.dart` |
| KHV-FR-BRW-011.3 | KHV-FR-BRW-011 | MVP | T | Testsiz |
| KHV-FR-BRW-012.1 | KHV-FR-BRW-012 | MVP | T | Testsiz |
| KHV-FR-BRW-012.2 | KHV-FR-BRW-012 | MVP | T | Testsiz |
| KHV-FR-BRW-012.3 | KHV-FR-BRW-012 | MVP | T | `app/test/ui/elements_test.dart` |
| KHV-FR-BRW-013.1 | KHV-FR-BRW-013 | MVP | T | Testsiz |
| KHV-FR-BRW-013.2 | KHV-FR-BRW-013 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-LOG-006 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-LOG-007.1 | KHV-FR-LOG-007 | MVP | T | Testsiz |
| KHV-FR-LOG-007.2 | KHV-FR-LOG-007 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-LOG-007.3 | KHV-FR-LOG-007 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-LOG-008.1 | KHV-FR-LOG-008 | MVP | T | Testsiz |
| KHV-FR-LOG-008.2 | KHV-FR-LOG-008 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-LOG-008.3 | KHV-FR-LOG-008 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-FR-LOG-008.4 | KHV-FR-LOG-008 | MVP | T | Testsiz |
| KHV-FR-LOG-009.1 | KHV-FR-LOG-009 | MVP | T | `app/test/data/database_test.dart` |
| KHV-FR-LOG-009.2 | KHV-FR-LOG-009 | MVP | T | Testsiz |
| KHV-FR-SET-001 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-SET-002 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-SET-003 | - | MVP | T | `app/test/data/database_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-FR-HLP-001.1 | KHV-FR-HLP-001 | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/screens_test.dart` |
| KHV-FR-HLP-001.2 | KHV-FR-HLP-001 | MVP | T | `app/test/ui/screens_test.dart` |
| KHV-FR-HLP-001.3 | KHV-FR-HLP-001 | MVP | T | Testsiz |
| KHV-FR-HLP-002 | - | MVP | T+İ | `app/test/ui/crud_test.dart`, `app/test/ui/pages_test.dart` |
| KHV-FR-HLP-003.1 | KHV-FR-HLP-003 | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart` |
| KHV-FR-HLP-003.2 | KHV-FR-HLP-003 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-ENG-009 | - | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/notifications_test.dart` |
| KHV-FR-SOC-009.1 | KHV-FR-SOC-009 | MVP | T | `packages/kahve_core/test/misc_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-SOC-009.2 | KHV-FR-SOC-009 | MVP | T | `packages/kahve_core/test/misc_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-SOC-009.3 | KHV-FR-SOC-009 | MVP | T | `app/test/ui/platform_features_test.dart`, `packages/kahve_core/test/misc_test.dart`, `packages/kahve_core/test_stres/kural_stres_test.dart` |
| KHV-FR-SOC-009.4 | KHV-FR-SOC-009 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-FR-SOC-010.1 | KHV-FR-SOC-010 | MVP | T | Testsiz |
| KHV-FR-SOC-010.2 | KHV-FR-SOC-010 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-CNT-007 | - | MVP | İ+G | Testsiz |
| KHV-CNT-008.1 | KHV-CNT-008 | MVP | İ | Testsiz |
| KHV-CNT-008.2 | KHV-CNT-008 | MVP | İ | Testsiz |
| KHV-CNT-009 | - | MVP | İ+G | Testsiz |
| KHV-FR-ADM-001.1 | KHV-FR-ADM-001 | S2 | T | Testsiz |
| KHV-FR-ADM-001.2 | KHV-FR-ADM-001 | S2 | T | Testsiz |
| KHV-FR-ADM-001.3 | KHV-FR-ADM-001 | S2 | T | Testsiz |
| KHV-FR-ADM-002 | - | S2 | T | Testsiz |
| KHV-FR-ADM-003 | - | S2 | T | Testsiz |
| KHV-FR-ADM-004 | - | S2 | T | Testsiz |
| KHV-FR-ADM-005.1 | KHV-FR-ADM-005 | MVP | T | Testsiz |
| KHV-FR-ADM-005.2 | KHV-FR-ADM-005 | MVP | T | Testsiz |
| KHV-NFR-026.1 | KHV-NFR-026 | MVP | T | Testsiz |
| KHV-NFR-026.2 | KHV-NFR-026 | MVP | T | Testsiz |
| KHV-NFR-027.1 | KHV-NFR-027 | MVP | T | Testsiz |
| KHV-NFR-027.2 | KHV-NFR-027 | MVP | T | Testsiz |
| KHV-NFR-027.3 | KHV-NFR-027 | MVP | T | Testsiz |
| KHV-NFR-028.1 | KHV-NFR-028 | MVP | T | `app/test/data/database_test.dart` |
| KHV-NFR-028.2 | KHV-NFR-028 | MVP | T | `app/test/data/migration_test.dart` |
| KHV-NFR-028.3 | KHV-NFR-028 | MVP | T | Testsiz |
| KHV-NFR-029.1 | KHV-NFR-029 | MVP | T | Testsiz |
| KHV-NFR-029.2 | KHV-NFR-029 | MVP | T | Testsiz |
| KHV-NFR-029.3 | KHV-NFR-029 | MVP | T | Testsiz |
| KHV-NFR-030.1 | KHV-NFR-030 | MVP | T | Testsiz |
| KHV-NFR-030.2 | KHV-NFR-030 | MVP | T | `app/test/ui/platform_features_test.dart` |
| KHV-NFR-030.3 | KHV-NFR-030 | MVP | T | `app/test/data/database_test.dart`, `app/test/data/portability_test.dart`, `app/test/ui/platform_features_test.dart`, `app/test_stres/veri_stres_test.dart` |
| KHV-NFR-031.1 | KHV-NFR-031 | MVP | T | Testsiz |
| KHV-NFR-031.2 | KHV-NFR-031 | MVP | T | `packages/kahve_core/test/misc_test.dart` |
| KHV-NFR-032 | - | MVP | T | `.github/workflows/ci.yml`, `app/test/ui/brew_scene_test.dart` |
| KHV-NFR-033.1 | KHV-NFR-033 | MVP | T | Testsiz |
| KHV-NFR-033.2 | KHV-NFR-033 | MVP | T | Testsiz |
| KHV-NFR-033.3 | KHV-NFR-033 | MVP | T | Testsiz |
| KHV-NFR-038 | - | S2 | T | Testsiz |
| KHV-NFR-039.1 | KHV-NFR-039 | S2 | T | Testsiz |
| KHV-NFR-039.2 | KHV-NFR-039 | S2 | T | Testsiz |
| KHV-NFR-034.1 | KHV-NFR-034 | MVP | T+İ | `app/test/ui/requirements_test.dart` |
| KHV-NFR-034.2 | KHV-NFR-034 | MVP | İ+T | Testsiz |
| KHV-NFR-035.1 | KHV-NFR-035 | MVP | İ | Testsiz |
| KHV-NFR-035.2 | KHV-NFR-035 | MVP | İ | Testsiz |
| KHV-NFR-036 | - | MVP | T | `app/test/ui/crud_test.dart`, `app/test/ui/elements_test.dart` |
| KHV-NFR-037.1 | KHV-NFR-037 | MVP | T+İ | Testsiz |
| KHV-NFR-037.2 | KHV-NFR-037 | MVP | T+İ | Testsiz |
| KHV-NFR-037.3 | KHV-NFR-037 | MVP | T+İ | Testsiz |
| KHV-NFR-040 | - | MVP | İ+T | `.github/workflows/ci.yml` |
| KHV-NFR-041.1 | KHV-NFR-041 | MVP | T | Testsiz |
| KHV-NFR-041.2 | KHV-NFR-041 | MVP | T | Testsiz |
| KHV-NFR-041.3 | KHV-NFR-041 | MVP | T | Testsiz |
| KHV-NFR-042 | - | MVP | T | `.github/workflows/ci.yml` |
| KHV-NFR-043.1 | KHV-NFR-043 | MVP | İ | Testsiz |
| KHV-NFR-043.2 | KHV-NFR-043 | MVP | İ | Testsiz |
| KHV-NFR-044 | - | MVP | T | Testsiz |
| KHV-HMI-042.1 | KHV-HMI-042 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-HMI-042.2 | KHV-HMI-042 | MVP | T | `app/test/ui/crud_test.dart` |
| KHV-HMI-042.3 | KHV-HMI-042 | MVP | T | Testsiz |
| KHV-ARC-007.1 | KHV-ARC-007 | MVP | T+İ | Testsiz |
| KHV-ARC-007.2 | KHV-ARC-007 | MVP | T+İ | `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-001 | - | MVP | İ | `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-002.1 | KHV-FR-SCL-002 | MVP | T | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-002.2 | KHV-FR-SCL-002 | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-003.1 | KHV-FR-SCL-003 | MVP | T | `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-003.2 | KHV-FR-SCL-003 | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart` |
| KHV-FR-SCL-003.3 | KHV-FR-SCL-003 | MVP | T | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-004.1 | KHV-FR-SCL-004 | MVP | T | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-004.2 | KHV-FR-SCL-004 | MVP | T | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart` |
| KHV-FR-SCL-004.3 | KHV-FR-SCL-004 | MVP | T | `packages/kahve_core/test/ble_scale_test.dart` |
| KHV-FR-SCL-005.1 | KHV-FR-SCL-005 | MVP | T | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-005.2 | KHV-FR-SCL-005 | MVP | T | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-FR-SCL-005.3 | KHV-FR-SCL-005 | MVP | T | `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-006.1 | KHV-FR-SCL-006 | MVP | T | `app/test/ui/elements_test.dart`, `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-006.2 | KHV-FR-SCL-006 | MVP | T | Testsiz |
| KHV-FR-SCL-006.3 | KHV-FR-SCL-006 | MVP | T | `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-007.1 | KHV-FR-SCL-007 | MVP | T+İ | `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-007.2 | KHV-FR-SCL-007 | MVP | T+İ | `app/test/ui/scale_test.dart` |
| KHV-FR-SCL-007.3 | KHV-FR-SCL-007 | MVP | T+İ | Testsiz |
| KHV-FR-SCL-008.1 | KHV-FR-SCL-008 | MVP | T | Testsiz |
| KHV-FR-SCL-008.2 | KHV-FR-SCL-008 | MVP | T | Testsiz |
| KHV-FR-SCL-009.1 | KHV-FR-SCL-009 | MVP | T | Testsiz |
| KHV-FR-SCL-009.2 | KHV-FR-SCL-009 | MVP | T | Testsiz |
| KHV-FR-SCL-010 | - | MVP | T+İ | `app/test/ui/scale_test.dart`, `packages/kahve_core/test/ble_scale_test.dart`, `packages/kahve_core/test/scale_test.dart` |
| KHV-NFR-045.1 | KHV-NFR-045 | S2 | İ | Testsiz |
| KHV-NFR-045.2 | KHV-NFR-045 | S2 | İ | Testsiz |
| KHV-NFR-045.3 | KHV-NFR-045 | S2 | İ | Testsiz |
| KHV-FR-PRO-001.1 | KHV-FR-PRO-001 | S2 | T | Testsiz |
| KHV-FR-PRO-001.2 | KHV-FR-PRO-001 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-001.3 | KHV-FR-PRO-001 | S2 | T | Testsiz |
| KHV-FR-PRO-001.4 | KHV-FR-PRO-001 | S2 | T | Testsiz |
| KHV-FR-PRO-002.1 | KHV-FR-PRO-002 | S2 | T | Testsiz |
| KHV-FR-PRO-002.2 | KHV-FR-PRO-002 | S2 | T | Testsiz |
| KHV-FR-PRO-002.3 | KHV-FR-PRO-002 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-002.4 | KHV-FR-PRO-002 | S2 | T+İ | Testsiz |
| KHV-FR-PRO-003.1 | KHV-FR-PRO-003 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-003.2 | KHV-FR-PRO-003 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-003.3 | KHV-FR-PRO-003 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-PRO-004.1 | KHV-FR-PRO-004 | S2 | T | Testsiz |
| KHV-FR-PRO-004.2 | KHV-FR-PRO-004 | S2 | T | Testsiz |
| KHV-FR-PRO-004.3 | KHV-FR-PRO-004 | S2 | T | Testsiz |
| KHV-FR-PRO-004.4 | KHV-FR-PRO-004 | S2 | T | Testsiz |
| KHV-FR-PRO-005.1 | KHV-FR-PRO-005 | S2 | T | Testsiz |
| KHV-FR-PRO-005.2 | KHV-FR-PRO-005 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-011.1 | KHV-FR-SOC-011 | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-SOC-011.2 | KHV-FR-SOC-011 | S2 | T | Testsiz |
| KHV-FR-SOC-011.3 | KHV-FR-SOC-011 | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-SOC-012.1 | KHV-FR-SOC-012 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-012.2 | KHV-FR-SOC-012 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-012.3 | KHV-FR-SOC-012 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-012.4 | KHV-FR-SOC-012 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-013.1 | KHV-FR-SOC-013 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-013.2 | KHV-FR-SOC-013 | S2 | T | Testsiz |
| KHV-FR-SOC-013.3 | KHV-FR-SOC-013 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-014.1 | KHV-FR-SOC-014 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-SOC-014.2 | KHV-FR-SOC-014 | S2 | T | Testsiz |
| KHV-FR-EVT-001.1 | KHV-FR-EVT-001 | S2 | T | Testsiz |
| KHV-FR-EVT-001.2 | KHV-FR-EVT-001 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-001.3 | KHV-FR-EVT-001 | S2 | T | Testsiz |
| KHV-FR-EVT-001.4 | KHV-FR-EVT-001 | S2 | T | Testsiz |
| KHV-FR-EVT-001.5 | KHV-FR-EVT-001 | S2 | T | Testsiz |
| KHV-FR-EVT-002.1 | KHV-FR-EVT-002 | S2 | T | Testsiz |
| KHV-FR-EVT-002.2 | KHV-FR-EVT-002 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-003.1 | KHV-FR-EVT-003 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-003.2 | KHV-FR-EVT-003 | S2 | T | Testsiz |
| KHV-FR-EVT-003.3 | KHV-FR-EVT-003 | S2 | T | Testsiz |
| KHV-FR-EVT-004.1 | KHV-FR-EVT-004 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-004.2 | KHV-FR-EVT-004 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-004.3 | KHV-FR-EVT-004 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-004.4 | KHV-FR-EVT-004 | S2 | T | Testsiz |
| KHV-FR-EVT-004.5 | KHV-FR-EVT-004 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-005.1 | KHV-FR-EVT-005 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-005.2 | KHV-FR-EVT-005 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-005.3 | KHV-FR-EVT-005 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-006.1 | KHV-FR-EVT-006 | S2 | T | Testsiz |
| KHV-FR-EVT-006.2 | KHV-FR-EVT-006 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-007.1 | KHV-FR-EVT-007 | S2 | T | Testsiz |
| KHV-FR-EVT-007.2 | KHV-FR-EVT-007 | S2 | T | Testsiz |
| KHV-FR-EVT-007.3 | KHV-FR-EVT-007 | S2 | T | Testsiz |
| KHV-FR-EVT-008.1 | KHV-FR-EVT-008 | S2 | T | Testsiz |
| KHV-FR-EVT-008.2 | KHV-FR-EVT-008 | S2 | T | Testsiz |
| KHV-FR-EVT-008.3 | KHV-FR-EVT-008 | S2 | T | `app/test/ui/community_test.dart` |
| KHV-FR-EVT-008.4 | KHV-FR-EVT-008 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-008.5 | KHV-FR-EVT-008 | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-008.6 | KHV-FR-EVT-008 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-009.1 | KHV-FR-EVT-009 | S2 | T | Testsiz |
| KHV-FR-EVT-009.2 | KHV-FR-EVT-009 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-009.3 | KHV-FR-EVT-009 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-009.4 | KHV-FR-EVT-009 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-010.1 | KHV-FR-EVT-010 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-010.2 | KHV-FR-EVT-010 | S2 | T | Testsiz |
| KHV-FR-EVT-010.3 | KHV-FR-EVT-010 | S2 | İ | Testsiz |
| KHV-FR-EVT-011.1 | KHV-FR-EVT-011 | S2 | T | Testsiz |
| KHV-FR-EVT-011.2 | KHV-FR-EVT-011 | S2 | T | Testsiz |
| KHV-FR-EVT-012.1 | KHV-FR-EVT-012 | S2 | İ | Testsiz |
| KHV-FR-EVT-012.2 | KHV-FR-EVT-012 | S2 | T | Testsiz |
| KHV-FR-EVT-012.3 | KHV-FR-EVT-012 | S2 | İ | Testsiz |
| KHV-FR-EVT-013.1 | KHV-FR-EVT-013 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-EVT-013.2 | KHV-FR-EVT-013 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-ADM-006.1 | KHV-FR-ADM-006 | S2 | T | Testsiz |
| KHV-FR-ADM-006.2 | KHV-FR-ADM-006 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-ADM-006.3 | KHV-FR-ADM-006 | S2 | T | Testsiz |
| KHV-FR-ADM-006.4 | KHV-FR-ADM-006 | S2 | T | Testsiz |
| KHV-NFR-046.1 | KHV-NFR-046 | S2 | T | Testsiz |
| KHV-NFR-046.2 | KHV-NFR-046 | S2 | T | Testsiz |
| KHV-NFR-046.3 | KHV-NFR-046 | S2 | T+İ | Testsiz |
| KHV-NFR-046.4 | KHV-NFR-046 | S2 | T | `packages/kahve_core/test/community_test.dart` |
| KHV-FR-FED-001 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-002 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-003 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-004 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-005 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-006 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-007 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-008 | - | S2 | T | Testsiz |
| KHV-FR-FED-009 | - | S2 | T | Testsiz |
| KHV-FR-FED-010 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-011 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-012 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-013 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-014 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-015 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-016 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-017 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-018 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-019 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-020 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-021 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-022 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-023 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-024 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-025 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-026 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-027 | - | S2 | T | `app/test/ui/community_test.dart`, `app/test/ui/pages_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-028 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-029 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-030 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-031 | - | S2 | T | Testsiz |
| KHV-FR-FED-032 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-033 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-034 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-035 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-036 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-037 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-038 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-039 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-040 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-041 | - | S2 | T | `app/test/ui/community_test.dart`, `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-042 | - | S2 | T | Testsiz |
| KHV-FR-FED-043 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-044 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-045 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-046 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-047 | - | S2 | T | Testsiz |
| KHV-FR-EVT-014 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-015 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-016 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-017 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-018 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-019 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-020 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-021 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-022 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-023 | - | S2 | T | Testsiz |
| KHV-FR-EVT-024 | - | S2 | T | Testsiz |
| KHV-FR-EVT-025 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-EVT-026 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-047 | - | S2 | İ+T | Testsiz |
| KHV-NFR-048 | - | S2 | T | `app/test/data/firebase_boundary_test.dart` |
| KHV-NFR-049 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-050 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-051 | - | S2 | İ | Testsiz |
| KHV-NFR-052 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-053 | - | S2 | İ+T | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-054 | - | S2 | T | Testsiz |
| KHV-NFR-055 | - | S2 | İ | Testsiz |
| KHV-NFR-056 | - | S2 | T | Testsiz |
| KHV-NFR-057 | - | S2 | T | Testsiz |
| KHV-NFR-058 | - | S2 | T | Testsiz |
| KHV-NFR-059 | - | S2 | T | Testsiz |
| KHV-FR-FED-048 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-049 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-050 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-051 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-052 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-053 | - | S2 | T | Testsiz |
| KHV-FR-FED-054 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-055 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-056 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-057 | - | S2 | T | Testsiz |
| KHV-FR-FED-058 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-FR-FED-059 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
| KHV-NFR-060 | - | S2 | T | Testsiz |
| KHV-NFR-061 | - | S2 | İ+T | Testsiz |
| KHV-NFR-062 | - | S2 | İ+T | Testsiz |
| KHV-NFR-063 | - | S2 | T | Testsiz |
| KHV-NFR-064 | - | S2 | T | Testsiz |
| KHV-FR-EVT-027 | - | S2 | T | `packages/kahve_core/test/feed_test.dart` |
