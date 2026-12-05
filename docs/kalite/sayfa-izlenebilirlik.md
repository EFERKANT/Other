# Sayfa ve öge izlenebilirliği

Bu dosya `python3 tool/ui_audit.py` ile üretilir; elle düzenlemeyin. CI güncel olmayan raporu reddeder (KB-034, KB-035).

Her sayfa `app/test/ui/pages_test.dart` kaydındaki ortak denetimden geçer: açılır ve başlığı görünür; 375 pt genişlikte ve en büyük yazı boyutunda taşmaz; sabit ögeler güvenli alanda; dokunulan her öge etiketli ve en az 48 dp; çekmece menü yok; geçiş en fazla 400 ms (KHV-HMI-025..029, HMI-031, KHV-NFR-008). Testin adı: `sayfa <rota>: ...`.

## Sayfalar

| Rota | Ekran | Sayfanın gereksinimi (kayıt) | Ekran sınıfı açıklaması | Ekrandaki etkileşimli öge (testli / toplam) |
| --- | --- | --- | --- | ---: |
| `/onboarding` | OnboardingScreen (`onboarding.dart`) | UC-01, KHV-FR-ONB-001, ONB-005, KHV-HMI-016, HMI-038 | KB-041, KHV-FR-ONB-002, KHV-FR-ONB-005, KHV-HMI-016, KHV-HMI-038, UC-01 | 4 / 4 |
| `/` | HomeScreen (`home.dart`) | UC-07, KHV-FR-RCP-011, RCP-012 | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 | 6 / 6 |
| `/recipe/:id` | RecipeDetailScreen (`recipe_detail.dart`) | KHV-FR-RCP-002, RCP-004, KHV-HMI-011 | KHV-FR-RCP-002, KHV-HMI-011 | 18 / 18 |
| `/calculator` | CalculatorScreen (`calculator.dart`) | KHV-FR-RCP-002, RCP-003 | KHV-FR-RCP-002, KHV-FR-RCP-003 | 1 / 1 |
| `/corner` | CornerScreen (`corner.dart`) | KB-041, UC-05, KHV-FR-EQP-001 | KB-017, KB-041, KHV-FR-EQP-006 | 3 / 3 |
| `/corner/edit` | EquipmentProfileScreen (`settings_screen.dart`) | KB-041, KHV-FR-ONB-003, ONB-004 | KB-017, KHV-FR-ONB-003 | 8 / 8 |
| `/corner/discover` | DiscoverScreen (`corner.dart`) | KB-041, KHV-FR-EQP-002, EQP-004, EQP-006 | KB-017, KB-041, KHV-FR-EQP-001, KHV-FR-EQP-006, UC-05 | 0 / 0 |
| `/corner/gear/:id` | GearScreen (`corner.dart`) | KB-041, KHV-FR-EQP-002 | KB-041, KHV-FR-EQP-002 | 2 / 2 |
| `/log` | LogScreen (`log.dart`) | UC-06, KHV-FR-LOG-001, LOG-002 | KHV-FR-LOG-001, UC-06 | 0 / 0 |
| `/log/new` | ManualBrewScreen (`log.dart`) | KHV-FR-LOG-006 | KHV-FR-LOG-006 | 3 / 3 |
| `/log/:id` | BrewDetailScreen (`log.dart`) | KHV-FR-LOG-001, LOG-003 | KHV-FR-LOG-001 | 8 / 8 |
| `/beans/new` | BeanEditScreen (`log.dart`) | KHV-FR-LOG-004 | KHV-FR-LOG-004 | 10 / 10 |
| `/beans/:id` | BeanEditScreen (`log.dart`) | KHV-FR-LOG-004, LOG-008 | KHV-FR-LOG-004 | 10 / 10 |
| `/settings` | SettingsScreen (`settings_screen.dart`) | KHV-FR-SET-001, SET-002 | KHV-FR-ONB-003, KHV-FR-SET-001 | 30 / 30 |
| `/settings/equipment` | EquipmentProfileScreen (`settings_screen.dart`) | KHV-FR-ONB-003, ONB-004 | KB-017, KHV-FR-ONB-003 | 8 / 8 |
| `/settings/maintenance` | MaintenanceScreen (`maintenance.dart`) | KHV-FR-ENG-001, ENG-002 | KHV-FR-ENG-001 | 9 / 9 |
| `/settings/scale` | ScaleScreen (`scale_screen.dart`) | KHV-FR-SCL-002, SCL-007 | KB-028, KHV-FR-SCL-007 | 9 / 9 |
| `/brew` | GuidedBrewScreen (`guided_brew.dart`) | UC-02, KHV-FR-BRW-001, BRW-002 | KHV-FR-BRW-001, KHV-HMI-001, UC-02 | 21 / 21 |
| `/taste/:id` | TasteScreen (`taste.dart`) | UC-03, KHV-FR-DIA-001, KHV-HMI-013 | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 | 13 / 13 |
| `/help` | HelpScreen (`help.dart`) | KHV-FR-HLP-001, HLP-002 | KHV-FR-HLP-001 | 2 / 2 |
| `/import/:payload` | ImportRecipeScreen (`import_recipe.dart`) | KHV-ARC-003, KHV-FR-SOC-003 | KHV-FR-SOC-003 | 1 / 1 |
| `/community` | CommunityScreen (`community.dart`) | KB-043, KHV-FR-FED-015, FED-017, FED-018 | KHV-FR-FED-001, KHV-FR-FED-015 | 4 / 4 |
| `/community/new` | ComposePostScreen (`community.dart`) | KB-043, KHV-FR-FED-001, FED-014 | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 | 4 / 4 |
| `/community/post/:id` | PostScreen (`community.dart`) | KB-043, KHV-FR-FED-024, FED-027 | KHV-FR-FED-024, KHV-HMI-040 | 4 / 4 |
| `/feedback` | FeedbackScreen (`feedback.dart`) | KHV-FR-HLP-003 | KHV-FR-HLP-003 | 4 / 4 |
| `/legal` | LegalScreen (`settings_screen.dart`) | KHV-NFR-037 | KHV-NFR-037 | 0 / 0 |

## Ögeler

Sınıf: ögenin içinde bulunduğu ekran veya ortak bileşen. Test: ögenin metniyle geçtiği test ya da ögenin üstündeki `// test:` notu.

| Sınıf | Konum | Öge | Metin | Test | Gereksinim |
| --- | --- | --- | --- | --- | --- |
| BeanEditScreen | `log.dart:791` | TextButton | Vazgeç | çekirdek silme onay ister | KB-022, KHV-HMI-009 |
| BeanEditScreen | `log.dart:796` | FilledButton | Sil | çekirdek silme onay ister | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:831` | IconButton | Sil | çekirdek silme onay ister | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:841` | TextField | Ad | metin testte: Ad | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:849` | TextField | Kavurmacı | metin testte: Kavurmacı | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:857` | TextField | Menşe | metin testte: Menşe | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:866` | SegmentedButton |  | çekirdekte kavurma derecesi | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:874` | HudTile | Kavurma tarihi | metin testte: Kavurma tarihi | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:917` | HudSwitchTile | Bitti, arşivle | metin testte: Bitti, arşivle | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:932` | FilledButton | Kaydet | yeni çekirdekte çift dokunuş | KHV-FR-LOG-004 |
| BrewDetailScreen | `log.dart:262` | IconButton | Paylaş | anıdaki adlar ve yer paylaşıma girmez | KB-031, KHV-ARC-006 |
| BrewDetailScreen | `log.dart:281` | IconButton | Notu düzenle | metin testte: Notu düzenle | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:286` | IconButton | Kaydı sil | metin testte: Kaydı sil | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:330` | FilledButton.tonal | Tadı değerlendir | metin testte: Tadı değerlendir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:366` | FilledButton.icon | Aynı parametrelerle demle | metin testte: Aynı parametrelerle demle | KHV-FR-LOG-003 |
| BrewDetailScreen | `log.dart:397` | TextField |  | anı notu düzenlenir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:400` | TextButton | Vazgeç | anı notu düzenlenir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:405` | FilledButton | Kaydet | anı notu düzenlenir | KHV-FR-LOG-001 |
| CalculatorScreen | `calculator.dart:96` | SegmentedButton | Kahve | metin testte: Oran | KHV-FR-RCP-002, KHV-FR-RCP-003 |
| CommunityScreen | `community.dart:70` | FloatingActionButton.extended | Paylaş | topluluk: paylaşım yayımlanır | KHV-FR-FED-001, KHV-FR-FED-015 |
| CommunityScreen | `community.dart:87` | SegmentedButton | Herkes | topluluk: takip görünümü | KHV-FR-FED-001, KHV-FR-FED-015 |
| CommunityScreen | `community.dart:114` | ChoiceChip |  | topluluk: yönteme göre süzülür | KHV-FR-FED-001, KHV-FR-FED-015 |
| CommunityScreen | `community.dart:144` | OutlinedButton | Daha fazla | topluluk: sayfa sayfa yüklenir | KHV-FR-FED-001, KHV-FR-FED-015 |
| ComposePostScreen | `community.dart:633` | TextField | Bugün ne demlediniz? | topluluk: paylaşım yayımlanır | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 |
| ComposePostScreen | `community.dart:645` | TextField | Kahvenin adı (isteğe bağlı) | topluluk: paylaşım yayımlanır | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 |
| ComposePostScreen | `community.dart:654` | HudSwitchTile | Son demlememi ekle | topluluk: demleme kaydı eklenir | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 |
| ComposePostScreen | `community.dart:677` | FilledButton | Yayımla | topluluk: paylaşım yayımlanır | KHV-HMI-035 |
| CornerScreen | `corner.dart:34` | IconButton | Köşemi düzenle | köşem: eşyalar, püf ve bugün | KB-017, KB-041, KHV-FR-EQP-006 |
| CornerScreen | `corner.dart:72` | HudTile |  | köşem: eşyalar, püf ve bugün | KB-017, KB-041, KHV-FR-EQP-006 |
| CornerScreen | `corner.dart:83` | HudTile | Köşenizde olmayan araçlar, ne işe yaradıkları | köşem: keşfet | KB-017, KB-041, KHV-FR-EQP-006 |
| EquipmentProfileScreen | `settings_screen.dart:558` | HudCheckTile |  | ekipman profili ayarlardan düzenlenir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:578` | HudTile |  | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:586` | TactileChoice |  | öğütücü ve kettle seçimi | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:592` | HudTile | Öğütücü modeli | metin testte: Öğütücü modeli | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:599` | HudSwitchTile | Terazim var | metin testte: Terazim var | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:606` | TactileChoice |  | öğütücü ve kettle seçimi | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:612` | HudSwitchTile | Süt köpürtücüm var | süt köpürtücü köşeye eklenir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:617` | HudSwitchTile | Su filtresi veya uygun şişe suyu kullanıyorum | metin testte: Su filtresi veya uygun şişe suyu kullanıyorum | KB-017, KHV-FR-ONB-003 |
| FeedbackScreen | `feedback.dart:80` | SegmentedButton | Hata | metin testte: Öneri | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:90` | TextField |  | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:102` | HudCheckTile | Uygulama sürümü, işletim sistemi ve cihaz modelini ekle | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:117` | FilledButton | Gönder | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| GearScreen | `corner.dart:228` | FilledButton.icon | Bununla demle | metin testte: Bununla demle | KB-041, KHV-FR-EQP-002 |
| GearScreen | `corner.dart:234` | FilledButton.icon | Köşeme ekle | metin testte: Köşeme ekle | KB-041, KHV-FR-EQP-002 |
| GuidedBrewScreen | `guided_brew.dart:193` | TextField |  | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:202` | TextButton | Vazgeç | elle ağırlık girişinde Vazgeç | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:207` | FilledButton | Kaydet | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:330` | OutlinedButton | Şimdi değil | metin testte: Şimdi değil | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:338` | OutlinedButton | İzin ver | ön izin ekranı ilk demlemede bir kez | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:379` | TextButton | Anladım | metin testte: Anladım | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:476` | TextButton | Listeye dön | metin testte: Listeye dön | KB-029, KHV-FR-BRW-001 |
| GuidedBrewScreen | `guided_brew.dart:480` | FilledButton | Yine de başlat | metin testte: Yine de başlat | KB-029, KHV-FR-BRW-001 |
| GuidedBrewScreen | `guided_brew.dart:650` | TextButton | Devam et | metin testte: Devam et | KB-029, KHV-FR-BRW-007, KHV-HMI-009 |
| GuidedBrewScreen | `guided_brew.dart:655` | FilledButton | Kaydetmeden çık | kaydetmeden çıkış menüden ve onayla | KHV-HMI-009 |
| GuidedBrewScreen | `guided_brew.dart:783` | HudCheckTile |  | hazırlık listesi hatırlatıcıdır | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:803` | DropdownButtonFormField | Kullanılan çekirdek (isteğe bağlı) | bitmiş çekirdek arşivlenir | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:824` | TextButton.icon | Çekirdek ekle | kayıtlı çekirdek yoksa hazırlıktan | KHV-FR-LOG-004 |
| GuidedBrewScreen | `guided_brew.dart:843` | FilledButton.icon | Demlemeyi başlat | metin testte: Demlemeyi başlat | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:975` | ActionChip |  | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:985` | ActionChip | Dara | metin testte: Dara | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1023` | HoldButton | Bitir | Bitir basılı tutulunca | KB-029 |
| GuidedBrewScreen | `guided_brew.dart:1028` | FilledButton.tonalIcon | Arka planda takip et | metin testte: Arka planda takip et | KB-029 |
| GuidedBrewScreen | `guided_brew.dart:1111` | PopupMenuButton | Diğer işlemler | kaydetmeden çıkış menüden ve onayla | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1116` | PopupMenuItem | Vazgeç, kaydetme | metin testte: Vazgeç, kaydetme | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1133` | GestureDetector |  | tam döngü: rehberli demleme | KHV-HMI-006 |
| HelpScreen | `help.dart:66` | HudExpansion |  | yardım: SSS ve terim açıklaması | KHV-FR-HLP-001 |
| HelpScreen | `help.dart:71` | SearchBar | Terim ara | yardım: sözlük araması | KHV-FR-HLP-001 |
| HomeScreen | `home.dart:121` | TactileIconButton | Topluluk | topluluk: akış hesapsız okunur | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:127` | TactileIconButton | Hesaplayıcı | hesaplayıcı | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:133` | TactileIconButton | Yardım ve sözlük | yardım: sözlük araması | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:145` | TactileChoice |  | kalabalıkta araç sınırı | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:157` | TactileChoice |  | ne demliyoruz: yöntem seçimi | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:174` | TextField | Tarif veya yöntem ara | arama Türkçe karakterlere duyarsız | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| ImportRecipeScreen | `import_recipe.dart:88` | FilledButton | Tariflerime ekle | metin testte: Tariflerime ekle | KHV-FR-SOC-003 |
| MaintenanceScreen | `maintenance.dart:30` | FloatingActionButton.extended | Bakım ekle | metin testte: Bakım ekle | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:73` | HudSwitch |  | bakım görevi kapatılır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:105` | FilledButton.tonal | Bugün yaptım | metin testte: Bugün yaptım | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:111` | TextButton | Vazgeç | elle eklenen bakım ekleme ve onaylı kaldırma | KB-031 |
| MaintenanceScreen | `maintenance.dart:125` | TextButton | Vazgeç | elle eklenen bakım ekleme ve onaylı kaldırma | KB-031 |
| MaintenanceScreen | `maintenance.dart:130` | FilledButton | Kaldır | metin testte: Kaldır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:165` | TextField | Ne yapılacak? (ör. Kireç çözme) | elle eklenen bakım ekleme ve onaylı kaldırma | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:186` | TextButton | Vazgeç | bakım görevi kapatılır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:191` | FilledButton | Ekle | elle eklenen bakım ekleme ve onaylı kaldırma | KHV-FR-ENG-001 |
| ManualBrewScreen | `log.dart:517` | DropdownButtonFormField | Yöntem | elle kayıt taslağı | KB-036, KHV-HMI-040 |
| ManualBrewScreen | `log.dart:563` | DropdownButtonFormField | Çekirdek (isteğe bağlı) | elle kayıt taslağı | KHV-FR-LOG-006 |
| ManualBrewScreen | `log.dart:583` | FilledButton | Kaydet ve tadı değerlendir | metin testte: Kaydet ve tadı değerlendir | KHV-FR-LOG-006 |
| OnboardingScreen | `onboarding.dart:155` | TextButton | Şimdilik atla | metin testte: Şimdilik atla | KHV-HMI-028 |
| OnboardingScreen | `onboarding.dart:161` | TextButton | Geri | tanışma: yardımcı ekipman ve kahve sorulur | KHV-HMI-028 |
| OnboardingScreen | `onboarding.dart:166` | FilledButton.icon | Devam | metin testte: Devam | KB-041, KHV-FR-ONB-002, KHV-FR-ONB-005, KHV-HMI-016, KHV-HMI-038, UC-01 |
| OnboardingScreen | `onboarding.dart:174` | FilledButton.icon | Köşemi kur | metin testte: Köşemi kur | KB-041, KHV-FR-ONB-002, KHV-FR-ONB-005, KHV-HMI-016, KHV-HMI-038, UC-01 |
| PostScreen | `community.dart:474` | HudTile | Yorumu sil | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| PostScreen | `community.dart:479` | IconButton | Yorumu sil | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| PostScreen | `community.dart:507` | TextField | Yorum yaz | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| PostScreen | `community.dart:517` | IconButton | Gönder | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| RecipeDetailScreen | `recipe_detail.dart:130` | IconButton |  | yıldız, miktar değiştirildikten | KB-016, KB-018, KB-030, KHV-FR-RCP-011 |
| RecipeDetailScreen | `recipe_detail.dart:143` | PopupMenuButton | Diğer işlemler | kendi tarifi yeniden adlandırılır ve silinir | KB-018, KHV-FR-RCP-011 |
| RecipeDetailScreen | `recipe_detail.dart:154` | PopupMenuItem | Kendi tarifim olarak kaydet | metin testte: Kendi tarifim olarak kaydet | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:160` | PopupMenuItem | Paylaş | paylaşım kartı: görsel | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:162` | PopupMenuItem | Yeniden adlandır | paylaşım kartı: görsel | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:167` | PopupMenuItem | Sil | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:194` | TextButton |  | yeni başlayana kaşık ve su bardağı | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:200` | HudSwitchTile | Ayrıntılar | metin testte: Ayrıntılar | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:284` | TextButton | Sıfırla | metin testte: Sıfırla | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:290` | TextButton | Kaydet | düzenleme sürerken yeniden adlandırma | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:296` | FilledButton.icon | Rehberle demle | metin testte: Rehberle demle | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:321` | TextButton | Kal | metin testte: Kal | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:326` | FilledButton | Kaydetmeden çık | tarifte kaydedilmemiş değişiklik | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:562` | TextField |  | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:565` | TextButton | Vazgeç | tarif adı ve silme pencerelerinde Vazgeç | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:570` | FilledButton | Kaydet | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:640` | TextButton | Vazgeç | tarif adı ve silme pencerelerinde Vazgeç | KHV-FR-RCP-014 |
| RecipeDetailScreen | `recipe_detail.dart:645` | FilledButton | Sil | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| ScaleScreen | `scale_screen.dart:227` | OutlinedButton | Eşleştirmeyi kaldır | metin testte: Eşleştirmeyi kaldır | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:255` | FilledButton | Bluetooth ile terazi ara | metin testte: Bluetooth ile terazi ara | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:263` | FilledButton | Yeniden dene | metin testte: Yeniden dene | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:297` | FilledButton | Destek talebi gönder | metin testte: Destek talebi gönder | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:302` | OutlinedButton | Başka cihaz ara | metin testte: Başka cihaz ara | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:310` | HudTile |  | izin açıklaması önce gösterilir | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:340` | OutlinedButton | Okunmuyor, vazgeç | metin testte: Okunmuyor, vazgeç | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:363` | FilledButton | Evet, aynı | metin testte: Evet, aynı | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:367` | OutlinedButton | Hayır, farklı | metin testte: Hayır, farklı | KB-028, KHV-FR-SCL-007 |
| SettingsScreen | `settings_screen.dart:55` | HudTile | Demleme araçları | metin testte: Demleme araçları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:66` | HudTile | Terazi | metin testte: Terazi | KB-028 |
| SettingsScreen | `settings_screen.dart:72` | HudTile | Profil seviyesi | metin testte: Profil seviyesi | KB-028 |
| SettingsScreen | `settings_screen.dart:84` | SegmentedButton | Sistem | metin testte: Sistem, Koyu | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:96` | HudSwitchTile | Görsel (ekran rengi) | metin testte: Görsel (ekran rengi) | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:102` | HudSwitchTile | Ses | metin testte: Ses | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:108` | HudSwitchTile | Titreşim | metin testte: Titreşim | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:116` | HudSwitchTile | Sessiz modda da sesli rehber | metin testte: Sessiz modda da sesli rehber | KB-029, KHV-FR-BRW-012 |
| SettingsScreen | `settings_screen.dart:129` | HudSwitchTile | Sesli adım komutu | metin testte: Sesli adım komutu | KB-029, KHV-ARC-006, KHV-FR-BRW-012 |
| SettingsScreen | `settings_screen.dart:146` | HudSwitchTile |  | görsel uyarı ve bildirim türleri | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:159` | HudSwitchTile | Sessiz saatler | metin testte: Sessiz saatler | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:180` | OutlinedButton |  | sessiz saatler: başlangıç saati | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:187` | OutlinedButton |  | sessiz saatler: başlangıç saati | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:194` | HudTile | Bakım hatırlatıcıları | metin testte: Bakım hatırlatıcıları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:233` | HudSwitchTile | Kişiselleştirilmiş reklam | metin testte: Kişiselleştirilmiş reklam | KB-038, KB-039, KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:249` | HudSwitchTile | Anonim kullanım ölçümü | metin testte: Anonim kullanım ölçümü | KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:259` | HudSwitchTile | Çökme raporu | metin testte: Çökme raporu | KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:270` | HudTile | Verimi dışa aktar | metin testte: Verimi dışa aktar | KB-031, KHV-ARC-006 |
| SettingsScreen | `settings_screen.dart:279` | HudTile | Yedekten geri yükle | metin testte: Yedekten geri yükle | KB-031, KHV-ARC-006 |
| SettingsScreen | `settings_screen.dart:285` | HudTile | Tüm verimi sil | metin testte: Tüm verimi sil | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:293` | HudTile | Yardım ve sözlük | ayarlardan yardım ve kullanım koşulları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:298` | HudTile | Hata bildir veya öneri gönder | metin testte: Hata bildir veya öneri gönder | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:303` | HudTile | Kullanım koşulları ve emniyet beyanı | metin testte: Kullanım koşulları ve emniyet beyanı | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:308` | HudTile | Açık kaynak lisansları | metin testte: Açık kaynak lisansları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:386` | TextButton | Vazgeç | yedek geri yüklemede Vazgeç | KHV-NFR-030 |
| SettingsScreen | `settings_screen.dart:390` | FilledButton | Geri yükle | metin testte: Geri yükle | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:429` | SimpleDialogOption | Otomatik (ekipmana göre) | metin testte: Otomatik (ekipmana göre) | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:435` | SimpleDialogOption |  | tek ayarlar ekranı ve elle profil seçimi | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:458` | TextButton | Vazgeç | tüm verimi sil onay ister | KHV-FR-SET-003 |
| SettingsScreen | `settings_screen.dart:462` | FilledButton | Kalıcı olarak sil | metin testte: Kalıcı olarak sil | KHV-FR-SET-003 |
| TasteScreen | `taste.dart:145` | FilterChip |  | anı: kişi ve yer eklenir | KB-032 |
| TasteScreen | `taste.dart:152` | ActionChip | Kişi ekle | metin testte: Kişi ekle | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:171` | ChoiceChip |  | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:176` | ActionChip | Başka yer | metin testte: Başka yer | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:198` | TextField |  | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:207` | TextButton | Vazgeç | kişi ekleme penceresinde Vazgeç | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:212` | FilledButton | Ekle | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:433` | TextButton.icon | Emin değilim | metin testte: Emin değilim | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:439` | HudCheckTile | Hem ekşi hem acı | metin testte: Hem ekşi hem acı | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:450` | HudCheckTile |  | "Hem ekşi hem acı", "Düz" | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:462` | HudCheckTile |  | "Hem ekşi hem acı", "Düz" | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:481` | TextField | Aklında kalan (isteğe bağlı) | metin testte: Aklında kalan (isteğe bağlı) | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:491` | FilledButton | Öneriyi göster | metin testte: Öneriyi göster | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| AdPersonalizationCard | `ad_slot.dart:164` | OutlinedButton | Hayır | kişiselleştirme sorusunda "Hayır" seçilince | KB-039, KHV-HMI-039 |
| AdPersonalizationCard | `ad_slot.dart:169` | OutlinedButton | Evet | kişiselleştirme sorusunda "Evet" seçilince | KB-039, KHV-HMI-039 |
| EmptyState | `common.dart:277` | FilledButton |  | boş anılarda "İlk demlemeyi başlat" | KHV-HMI-028 |
| HudBar | `tactile.dart:977` | TactileIconButton | Geri | alt sayfa başlığı | KB-046, KHV-HMI-026 |
| HudCheckTile | `tactile.dart:1227` | HudTile |  | onay kutulu satır | KB-046, KHV-HMI-025 |
| HudCheckTile | `tactile.dart:1234` | Checkbox |  | onay kutulu satır | KB-046, KHV-HMI-025 |
| HudExpansion | `tactile.dart:1433` | HudTile |  | açılır soru | KB-046, KHV-HMI-025 |
| HudSwitch | `tactile.dart:1126` | PressScale |  | HUD anahtarı | KB-046, KHV-HMI-025 |
| HudSwitchTile | `tactile.dart:1193` | HudTile |  | HUD anahtarı | KB-046, KHV-HMI-025 |
| HudSwitchTile | `tactile.dart:1200` | HudSwitch |  | HUD anahtarı | KB-046, KHV-HMI-025 |
| HudTile | `tactile.dart:1102` | PressScale |  | HUD satırı | KB-046 |
| NumberStepper | `common.dart:53` | TextField |  | sayı alanı: değere dokununca | KHV-HMI-012 |
| NumberStepper | `common.dart:62` | TextButton | Vazgeç | sayı alanı: değere dokununca | KHV-HMI-011 |
| NumberStepper | `common.dart:66` | FilledButton | Tamam | metin testte: Tamam | KHV-HMI-011 |
| NumberStepper | `common.dart:103` | PressScale |  | sayı alanı: değere dokununca | KHV-HMI-011 |
| NumberStepper | `common.dart:130` | Slider |  | sayı alanı: değere dokununca | KHV-HMI-011 |
| PostCard | `community.dart:265` | PopupMenuButton | Paylaşım işlemleri | topluluk: paylaşım menüsü | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:272` | PopupMenuItem | Sil | topluluk: paylaşım menüsü | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:274` | PopupMenuItem | Takip et | topluluk: paylaşım menüsü | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:278` | PopupMenuItem | Şikayet et | metin testte: Şikayet et | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:282` | PopupMenuItem | Engelle | metin testte: Engelle | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:311` | IconButton |  | topluluk: beğeni | KHV-HMI-028 |
| PostCard | `community.dart:324` | TextButton.icon |  | topluluk: yorum yazılır | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PressScale | `tactile.dart:112` | GestureDetector |  | dokunsal parçalar: basınca küçülür | KB-045, KHV-HMI-024 |
| TactileButton | `tactile.dart:266` | PressScale |  | dokunsal parçalar: düğme | KB-045, KB-046 |
| TactileChoiceItem | `tactile.dart:358` | PressScale |  | dokunsal parçalar: seçim | KB-046 |
| TactileIconButton | `tactile.dart:161` | PressScale |  | dokunsal parçalar: simge düğmesi | KB-045, KHV-HMI-025 |
| TactileNavBar | `tactile.dart:503` | PressScale |  | alt gezinme 4 hedefli | KB-045, KB-046, KHV-HMI-027 |
| TastePad | `taste.dart:560` | RawGestureDetector | Dengeli | iki boyutlu tat alanı: sürükleme ekseni | KHV-HMI-013 |
| TastePad | `taste.dart:645` | ChoiceChip |  | iki boyutlu tat alanı | KHV-HMI-013, KHV-HMI-031 |
| TermChip | `common.dart:176` | ActionChip |  | yardım: SSS ve terim açıklaması | KHV-FR-HLP-001, KHV-HMI-018 |
| _AdPrivacyOptionsTile | `settings_screen.dart:649` | HudTile | Google reklam tercihleri | metin testte: Google reklam tercihleri | KB-038 |
| _BeanList | `log.dart:609` | FloatingActionButton.extended | Çekirdek ekle | çekirdek formunda kavurmacı | KHV-FR-LOG-004 |
| _BeanList | `log.dart:630` | HudTile |  | bitmiş çekirdek arşivlenir | KHV-FR-LOG-004 |
| _BrewList | `log.dart:74` | FloatingActionButton.extended | Elle kaydet | metin testte: Elle kaydet | KB-032, KHV-FR-LOG-001, KHV-FR-LOG-002, KHV-FR-LOG-006 |
| _BrewList | `log.dart:139` | HudTile | Değerlendirilmedi | metin testte: Değerlendirilmedi | KB-032, KHV-FR-LOG-001, KHV-FR-LOG-002, KHV-FR-LOG-006 |
| _FilterMenu | `log.dart:190` | MenuAnchor |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _FilterMenu | `log.dart:194` | MenuItemButton |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _FilterMenu | `log.dart:200` | FilterChip |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _GearTile | `corner.dart:340` | HudTile |  | köşem: eşyalar, püf ve bugün | KB-041 |
| _LongBrewRow | `home.dart:585` | TactileButton |  | uzun demleme bitmeden açılınca | KHV-FR-BRW-010 |
| _MemoryRow | `home.dart:500` | PressScale |  | ana ekranda son iki anı | KB-032 |
| _MethodTile | `onboarding.dart:410` | PressScale |  | ilk açılış: araçlar sorulur | KB-041, KHV-HMI-028 |
| _ModelNameSheet | `settings_screen.dart:690` | TextField | Aracınızın adı | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-004 |
| _ModelNameSheet | `settings_screen.dart:701` | FilledButton | Kaydet | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-004 |
| _NextBrew | `home.dart:348` | PressScale |  | rehberle demle: sıradaki tarif | KHV-HMI-028 |
| _Question | `onboarding.dart:365` | ChoiceChip |  | tanışma: yardımcı ekipman ve kahve sorulur | KB-041 |
| _Question | `recipe_detail.dart:721` | OutlinedButton |  | eksik ekipman soruları cevaplanınca | KHV-HMI-016 |
| _Questionnaire | `taste.dart:872` | OutlinedButton |  | "Emin değilim" üç soruyla | KHV-HMI-015 |
| _RecipeRow | `home.dart:419` | PressScale |  | tarif: doz değişince su ölçeklenir | UC-07 |
| _RecipeRow | `home.dart:457` | TactileIconButton |  | favori ana ekranda, tek dokunuşla başlar | UC-07 |
| _ResultCard | `taste.dart:815` | FilledButton |  | tam döngü: rehberli demleme | KHV-FR-DIA-005 |
| _ResultCard | `taste.dart:826` | OutlinedButton |  | puan verilmezse kayıt puansız kalır | KHV-FR-DIA-005 |
| _ScoreBar | `taste.dart:676` | IconButton |  | tam döngü: rehberli demleme | KB-029 |
| _ShareSheet | `share_card.dart:233` | SegmentedButton |  | paylaşım kartı: görsel | KHV-FR-SOC-001 |
| _ShareSheet | `share_card.dart:265` | FilledButton.icon | Paylaş | paylaşım kartı: görsel | KHV-FR-SOC-001 |
| pickReportReason | `community.dart:360` | HudTile |  | topluluk: paylaşım menüsü | KHV-FR-FED-032 |
