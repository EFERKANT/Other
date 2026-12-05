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
| BeanEditScreen | `log.dart:790` | TextButton | Vazgeç | çekirdek silme onay ister | KB-022, KHV-HMI-009 |
| BeanEditScreen | `log.dart:795` | FilledButton | Sil | çekirdek silme onay ister | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:830` | IconButton | Sil | çekirdek silme onay ister | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:840` | TextField | Ad | metin testte: Ad | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:848` | TextField | Kavurmacı | metin testte: Kavurmacı | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:856` | TextField | Menşe | metin testte: Menşe | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:865` | SegmentedButton |  | çekirdekte kavurma derecesi | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:873` | ListTile | Kavurma tarihi | metin testte: Kavurma tarihi | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:916` | SwitchListTile | Bitti, arşivle | metin testte: Bitti, arşivle | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:931` | FilledButton | Kaydet | yeni çekirdekte çift dokunuş | KHV-FR-LOG-004 |
| BrewDetailScreen | `log.dart:261` | IconButton | Paylaş | anıdaki adlar ve yer paylaşıma girmez | KB-031, KHV-ARC-006 |
| BrewDetailScreen | `log.dart:280` | IconButton | Notu düzenle | metin testte: Notu düzenle | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:285` | IconButton | Kaydı sil | metin testte: Kaydı sil | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:329` | FilledButton.tonal | Tadı değerlendir | metin testte: Tadı değerlendir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:365` | FilledButton.icon | Aynı parametrelerle demle | metin testte: Aynı parametrelerle demle | KHV-FR-LOG-003 |
| BrewDetailScreen | `log.dart:396` | TextField |  | anı notu düzenlenir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:399` | TextButton | Vazgeç | anı notu düzenlenir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:404` | FilledButton | Kaydet | anı notu düzenlenir | KHV-FR-LOG-001 |
| CalculatorScreen | `calculator.dart:95` | SegmentedButton | Kahve | metin testte: Oran | KHV-FR-RCP-002, KHV-FR-RCP-003 |
| CommunityScreen | `community.dart:69` | FloatingActionButton.extended | Paylaş | topluluk: paylaşım yayımlanır | KHV-FR-FED-001, KHV-FR-FED-015 |
| CommunityScreen | `community.dart:86` | SegmentedButton | Herkes | topluluk: takip görünümü | KHV-FR-FED-001, KHV-FR-FED-015 |
| CommunityScreen | `community.dart:113` | ChoiceChip |  | topluluk: yönteme göre süzülür | KHV-FR-FED-001, KHV-FR-FED-015 |
| CommunityScreen | `community.dart:143` | OutlinedButton | Daha fazla | topluluk: sayfa sayfa yüklenir | KHV-FR-FED-001, KHV-FR-FED-015 |
| ComposePostScreen | `community.dart:626` | TextField | Bugün ne demlediniz? | topluluk: paylaşım yayımlanır | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 |
| ComposePostScreen | `community.dart:638` | TextField | Kahvenin adı (isteğe bağlı) | topluluk: paylaşım yayımlanır | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 |
| ComposePostScreen | `community.dart:647` | SwitchListTile | Son demlememi ekle | topluluk: demleme kaydı eklenir | KHV-FR-FED-001, KHV-FR-FED-008, KHV-HMI-040 |
| ComposePostScreen | `community.dart:670` | FilledButton | Yayımla | topluluk: paylaşım yayımlanır | KHV-HMI-035 |
| CornerScreen | `corner.dart:33` | IconButton | Köşemi düzenle | köşem: eşyalar, püf ve bugün | KB-017, KB-041, KHV-FR-EQP-006 |
| CornerScreen | `corner.dart:71` | ListTile |  | köşem: eşyalar, püf ve bugün | KB-017, KB-041, KHV-FR-EQP-006 |
| CornerScreen | `corner.dart:82` | ListTile | Köşenizde olmayan araçlar, ne işe yaradıkları | köşem: keşfet | KB-017, KB-041, KHV-FR-EQP-006 |
| EquipmentProfileScreen | `settings_screen.dart:557` | CheckboxListTile |  | ekipman profili ayarlardan düzenlenir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:577` | ListTile |  | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:591` | RadioListTile |  | öğütücü ve kettle seçimi | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:599` | ListTile | Öğütücü modeli | metin testte: Öğütücü modeli | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:606` | SwitchListTile | Terazim var | metin testte: Terazim var | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:618` | RadioListTile |  | öğütücü ve kettle seçimi | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:626` | SwitchListTile | Süt köpürtücüm var | süt köpürtücü köşeye eklenir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:631` | SwitchListTile | Su filtresi veya uygun şişe suyu kullanıyorum | metin testte: Su filtresi veya uygun şişe suyu kullanıyorum | KB-017, KHV-FR-ONB-003 |
| FeedbackScreen | `feedback.dart:79` | SegmentedButton | Hata | metin testte: Öneri | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:89` | TextField |  | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:101` | CheckboxListTile | Uygulama sürümü, işletim sistemi ve cihaz modelini ekle | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:116` | FilledButton | Gönder | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| GearScreen | `corner.dart:227` | FilledButton.icon | Bununla demle | metin testte: Bununla demle | KB-041, KHV-FR-EQP-002 |
| GearScreen | `corner.dart:233` | FilledButton.icon | Köşeme ekle | metin testte: Köşeme ekle | KB-041, KHV-FR-EQP-002 |
| GuidedBrewScreen | `guided_brew.dart:192` | TextField |  | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:201` | TextButton | Vazgeç | elle ağırlık girişinde Vazgeç | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:206` | FilledButton | Kaydet | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:329` | OutlinedButton | Şimdi değil | metin testte: Şimdi değil | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:337` | OutlinedButton | İzin ver | ön izin ekranı ilk demlemede bir kez | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:378` | TextButton | Anladım | metin testte: Anladım | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:475` | TextButton | Listeye dön | metin testte: Listeye dön | KB-029, KHV-FR-BRW-001 |
| GuidedBrewScreen | `guided_brew.dart:479` | FilledButton | Yine de başlat | metin testte: Yine de başlat | KB-029, KHV-FR-BRW-001 |
| GuidedBrewScreen | `guided_brew.dart:649` | TextButton | Devam et | metin testte: Devam et | KB-029, KHV-FR-BRW-007, KHV-HMI-009 |
| GuidedBrewScreen | `guided_brew.dart:654` | FilledButton | Kaydetmeden çık | kaydetmeden çıkış menüden ve onayla | KHV-HMI-009 |
| GuidedBrewScreen | `guided_brew.dart:782` | CheckboxListTile |  | hazırlık listesi hatırlatıcıdır | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:802` | DropdownButtonFormField | Kullanılan çekirdek (isteğe bağlı) | bitmiş çekirdek arşivlenir | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:823` | TextButton.icon | Çekirdek ekle | kayıtlı çekirdek yoksa hazırlıktan | KHV-FR-LOG-004 |
| GuidedBrewScreen | `guided_brew.dart:842` | FilledButton.icon | Demlemeyi başlat | metin testte: Demlemeyi başlat | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:974` | ActionChip |  | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:984` | ActionChip | Dara | metin testte: Dara | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1022` | HoldButton | Bitir | Bitir basılı tutulunca | KB-029 |
| GuidedBrewScreen | `guided_brew.dart:1027` | FilledButton.tonalIcon | Arka planda takip et | metin testte: Arka planda takip et | KB-029 |
| GuidedBrewScreen | `guided_brew.dart:1110` | PopupMenuButton | Diğer işlemler | kaydetmeden çıkış menüden ve onayla | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1114` | PopupMenuItem | Vazgeç, kaydetme | metin testte: Vazgeç, kaydetme | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1131` | GestureDetector |  | tam döngü: rehberli demleme | KHV-HMI-006 |
| HelpScreen | `help.dart:65` | ExpansionTile |  | yardım: SSS ve terim açıklaması | KHV-FR-HLP-001 |
| HelpScreen | `help.dart:74` | SearchBar | Terim ara | yardım: sözlük araması | KHV-FR-HLP-001 |
| HomeScreen | `home.dart:121` | TactileIconButton | Topluluk | topluluk: akış hesapsız okunur | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:127` | TactileIconButton | Hesaplayıcı | hesaplayıcı | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:133` | TactileIconButton | Yardım ve sözlük | yardım: sözlük araması | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:145` | TactileChoice |  | kalabalıkta araç sınırı | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:157` | TactileChoice |  | ne demliyoruz: yöntem seçimi | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:174` | TextField | Tarif veya yöntem ara | arama Türkçe karakterlere duyarsız | KB-032, KB-045, KB-046, KHV-FR-RCP-011, UC-01, UC-07 |
| ImportRecipeScreen | `import_recipe.dart:87` | FilledButton | Tariflerime ekle | metin testte: Tariflerime ekle | KHV-FR-SOC-003 |
| MaintenanceScreen | `maintenance.dart:29` | FloatingActionButton.extended | Bakım ekle | metin testte: Bakım ekle | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:72` | Switch |  | bakım görevi kapatılır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:104` | FilledButton.tonal | Bugün yaptım | metin testte: Bugün yaptım | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:110` | TextButton | Vazgeç | elle eklenen bakım ekleme ve onaylı kaldırma | KB-031 |
| MaintenanceScreen | `maintenance.dart:124` | TextButton | Vazgeç | elle eklenen bakım ekleme ve onaylı kaldırma | KB-031 |
| MaintenanceScreen | `maintenance.dart:129` | FilledButton | Kaldır | metin testte: Kaldır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:164` | TextField | Ne yapılacak? (ör. Kireç çözme) | elle eklenen bakım ekleme ve onaylı kaldırma | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:185` | TextButton | Vazgeç | bakım görevi kapatılır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:190` | FilledButton | Ekle | elle eklenen bakım ekleme ve onaylı kaldırma | KHV-FR-ENG-001 |
| ManualBrewScreen | `log.dart:516` | DropdownButtonFormField | Yöntem | elle kayıt taslağı | KB-036, KHV-HMI-040 |
| ManualBrewScreen | `log.dart:562` | DropdownButtonFormField | Çekirdek (isteğe bağlı) | elle kayıt taslağı | KHV-FR-LOG-006 |
| ManualBrewScreen | `log.dart:582` | FilledButton | Kaydet ve tadı değerlendir | metin testte: Kaydet ve tadı değerlendir | KHV-FR-LOG-006 |
| OnboardingScreen | `onboarding.dart:154` | TextButton | Şimdilik atla | metin testte: Şimdilik atla | KHV-HMI-028 |
| OnboardingScreen | `onboarding.dart:160` | TextButton | Geri | tanışma: yardımcı ekipman ve kahve sorulur | KHV-HMI-028 |
| OnboardingScreen | `onboarding.dart:165` | FilledButton.icon | Devam | metin testte: Devam | KB-041, KHV-FR-ONB-002, KHV-FR-ONB-005, KHV-HMI-016, KHV-HMI-038, UC-01 |
| OnboardingScreen | `onboarding.dart:173` | FilledButton.icon | Köşemi kur | metin testte: Köşemi kur | KB-041, KHV-FR-ONB-002, KHV-FR-ONB-005, KHV-HMI-016, KHV-HMI-038, UC-01 |
| PostScreen | `community.dart:467` | ListTile | Yorumu sil | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| PostScreen | `community.dart:472` | IconButton | Yorumu sil | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| PostScreen | `community.dart:500` | TextField | Yorum yaz | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| PostScreen | `community.dart:510` | IconButton | Gönder | topluluk: yorum yazılır | KHV-FR-FED-024, KHV-HMI-040 |
| RecipeDetailScreen | `recipe_detail.dart:129` | IconButton |  | yıldız, miktar değiştirildikten | KB-016, KB-018, KB-030, KHV-FR-RCP-011 |
| RecipeDetailScreen | `recipe_detail.dart:140` | PopupMenuButton | Diğer işlemler | kendi tarifi yeniden adlandırılır ve silinir | KB-016, KB-018, KHV-FR-RCP-011 |
| RecipeDetailScreen | `recipe_detail.dart:150` | PopupMenuItem | Kendi tarifim olarak kaydet | metin testte: Kendi tarifim olarak kaydet | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:156` | PopupMenuItem | Paylaş | paylaşım kartı: görsel | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:158` | PopupMenuItem | Yeniden adlandır | paylaşım kartı: görsel | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:163` | PopupMenuItem | Sil | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:190` | TextButton |  | yeni başlayana kaşık ve su bardağı | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:196` | SwitchListTile | Ayrıntılar | metin testte: Ayrıntılar | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:280` | TextButton | Sıfırla | metin testte: Sıfırla | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:286` | TextButton | Kaydet | düzenleme sürerken yeniden adlandırma | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:292` | FilledButton.icon | Rehberle demle | metin testte: Rehberle demle | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:317` | TextButton | Kal | metin testte: Kal | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:322` | FilledButton | Kaydetmeden çık | tarifte kaydedilmemiş değişiklik | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:558` | TextField |  | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:561` | TextButton | Vazgeç | tarif adı ve silme pencerelerinde Vazgeç | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:566` | FilledButton | Kaydet | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:636` | TextButton | Vazgeç | tarif adı ve silme pencerelerinde Vazgeç | KHV-FR-RCP-014 |
| RecipeDetailScreen | `recipe_detail.dart:641` | FilledButton | Sil | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| ScaleScreen | `scale_screen.dart:226` | OutlinedButton | Eşleştirmeyi kaldır | metin testte: Eşleştirmeyi kaldır | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:254` | FilledButton | Bluetooth ile terazi ara | metin testte: Bluetooth ile terazi ara | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:262` | FilledButton | Yeniden dene | metin testte: Yeniden dene | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:296` | FilledButton | Destek talebi gönder | metin testte: Destek talebi gönder | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:301` | OutlinedButton | Başka cihaz ara | metin testte: Başka cihaz ara | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:309` | ListTile |  | izin açıklaması önce gösterilir | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:339` | OutlinedButton | Okunmuyor, vazgeç | metin testte: Okunmuyor, vazgeç | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:362` | FilledButton | Evet, aynı | metin testte: Evet, aynı | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:366` | OutlinedButton | Hayır, farklı | metin testte: Hayır, farklı | KB-028, KHV-FR-SCL-007 |
| SettingsScreen | `settings_screen.dart:54` | ListTile | Demleme araçları | metin testte: Demleme araçları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:65` | ListTile | Terazi | metin testte: Terazi | KB-028 |
| SettingsScreen | `settings_screen.dart:71` | ListTile | Profil seviyesi | metin testte: Profil seviyesi | KB-028 |
| SettingsScreen | `settings_screen.dart:83` | SegmentedButton | Sistem | metin testte: Sistem, Koyu | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:95` | SwitchListTile | Görsel (ekran rengi) | metin testte: Görsel (ekran rengi) | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:101` | SwitchListTile | Ses | metin testte: Ses | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:107` | SwitchListTile | Titreşim | metin testte: Titreşim | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:115` | SwitchListTile | Sessiz modda da sesli rehber | metin testte: Sessiz modda da sesli rehber | KB-029, KHV-FR-BRW-012 |
| SettingsScreen | `settings_screen.dart:128` | SwitchListTile | Sesli adım komutu | metin testte: Sesli adım komutu | KB-029, KHV-ARC-006, KHV-FR-BRW-012 |
| SettingsScreen | `settings_screen.dart:145` | SwitchListTile |  | görsel uyarı ve bildirim türleri | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:158` | SwitchListTile | Sessiz saatler | metin testte: Sessiz saatler | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:179` | OutlinedButton |  | sessiz saatler: başlangıç saati | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:186` | OutlinedButton |  | sessiz saatler: başlangıç saati | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:193` | ListTile | Bakım hatırlatıcıları | metin testte: Bakım hatırlatıcıları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:232` | SwitchListTile | Kişiselleştirilmiş reklam | metin testte: Kişiselleştirilmiş reklam | KB-038, KB-039, KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:248` | SwitchListTile | Anonim kullanım ölçümü | metin testte: Anonim kullanım ölçümü | KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:258` | SwitchListTile | Çökme raporu | metin testte: Çökme raporu | KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:269` | ListTile | Verimi dışa aktar | metin testte: Verimi dışa aktar | KB-031, KHV-ARC-006 |
| SettingsScreen | `settings_screen.dart:278` | ListTile | Yedekten geri yükle | metin testte: Yedekten geri yükle | KB-031, KHV-ARC-006 |
| SettingsScreen | `settings_screen.dart:284` | ListTile | Tüm verimi sil | metin testte: Tüm verimi sil | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:292` | ListTile | Yardım ve sözlük | ayarlardan yardım ve kullanım koşulları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:297` | ListTile | Hata bildir veya öneri gönder | metin testte: Hata bildir veya öneri gönder | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:302` | ListTile | Kullanım koşulları ve emniyet beyanı | metin testte: Kullanım koşulları ve emniyet beyanı | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:307` | ListTile | Açık kaynak lisansları | metin testte: Açık kaynak lisansları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:385` | TextButton | Vazgeç | yedek geri yüklemede Vazgeç | KHV-NFR-030 |
| SettingsScreen | `settings_screen.dart:389` | FilledButton | Geri yükle | metin testte: Geri yükle | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:428` | SimpleDialogOption | Otomatik (ekipmana göre) | metin testte: Otomatik (ekipmana göre) | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:434` | SimpleDialogOption |  | tek ayarlar ekranı ve elle profil seçimi | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:457` | TextButton | Vazgeç | tüm verimi sil onay ister | KHV-FR-SET-003 |
| SettingsScreen | `settings_screen.dart:461` | FilledButton | Kalıcı olarak sil | metin testte: Kalıcı olarak sil | KHV-FR-SET-003 |
| TasteScreen | `taste.dart:144` | FilterChip |  | anı: kişi ve yer eklenir | KB-032 |
| TasteScreen | `taste.dart:151` | ActionChip | Kişi ekle | metin testte: Kişi ekle | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:170` | ChoiceChip |  | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:175` | ActionChip | Başka yer | metin testte: Başka yer | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:197` | TextField |  | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:206` | TextButton | Vazgeç | kişi ekleme penceresinde Vazgeç | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:211` | FilledButton | Ekle | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:432` | TextButton.icon | Emin değilim | metin testte: Emin değilim | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:438` | CheckboxListTile | Hem ekşi hem acı | metin testte: Hem ekşi hem acı | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:449` | CheckboxListTile |  | "Hem ekşi hem acı", "Düz" | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:461` | CheckboxListTile |  | "Hem ekşi hem acı", "Düz" | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:480` | TextField | Aklında kalan (isteğe bağlı) | metin testte: Aklında kalan (isteğe bağlı) | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:490` | FilledButton | Öneriyi göster | metin testte: Öneriyi göster | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| AdPersonalizationCard | `ad_slot.dart:163` | OutlinedButton | Hayır | kişiselleştirme sorusunda "Hayır" seçilince | KB-039, KHV-HMI-039 |
| AdPersonalizationCard | `ad_slot.dart:168` | OutlinedButton | Evet | kişiselleştirme sorusunda "Evet" seçilince | KB-039, KHV-HMI-039 |
| EmptyState | `common.dart:276` | FilledButton |  | boş anılarda "İlk demlemeyi başlat" | KHV-HMI-028 |
| HoldButton | `common.dart:329` | HoldButton |  | Bitir basılı tutulunca | KHV-HMI-009, KHV-HMI-025 |
| NumberStepper | `common.dart:51` | TextField |  | sayı alanı: değere dokununca | KHV-HMI-012 |
| NumberStepper | `common.dart:60` | TextButton | Vazgeç | sayı alanı: değere dokununca | KHV-HMI-011 |
| NumberStepper | `common.dart:64` | FilledButton | Tamam | metin testte: Tamam | KHV-HMI-011 |
| NumberStepper | `common.dart:101` | InkWell |  | sayı alanı: değere dokununca | KHV-HMI-011 |
| NumberStepper | `common.dart:129` | Slider |  | sayı alanı: değere dokununca | KHV-HMI-011 |
| PostCard | `community.dart:264` | PopupMenuButton | Paylaşım işlemleri | topluluk: paylaşım menüsü | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:270` | PopupMenuItem | Sil | topluluk: paylaşım menüsü | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:272` | PopupMenuItem | Takip et | topluluk: paylaşım menüsü | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:276` | PopupMenuItem | Şikayet et | metin testte: Şikayet et | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:280` | PopupMenuItem | Engelle | metin testte: Engelle | KHV-FR-EVT-008, KHV-FR-FED-006, KHV-FR-FED-030 |
| PostCard | `community.dart:309` | IconButton |  | topluluk: beğeni | KHV-HMI-028 |
| PostCard | `community.dart:317` | TextButton.icon |  | topluluk: yorum yazılır | KHV-HMI-028 |
| PressScale | `tactile.dart:111` | GestureDetector |  | dokunsal parçalar: basınca küçülür | KB-045, KHV-HMI-024 |
| TactileButton | `tactile.dart:265` | PressScale |  | dokunsal parçalar: düğme | KB-045, KB-046 |
| TactileChoiceItem | `tactile.dart:357` | PressScale |  | dokunsal parçalar: seçim | KB-046 |
| TactileIconButton | `tactile.dart:160` | PressScale |  | dokunsal parçalar: simge düğmesi | KB-045, KHV-HMI-025 |
| TactileNavBar | `tactile.dart:502` | PressScale |  | alt gezinme 4 hedefli | KB-045, KB-046, KHV-HMI-027 |
| TastePad | `taste.dart:559` | RawGestureDetector | Dengeli | iki boyutlu tat alanı: sürükleme ekseni | KHV-HMI-013 |
| TastePad | `taste.dart:644` | ChoiceChip |  | iki boyutlu tat alanı | KHV-HMI-013, KHV-HMI-031 |
| TermChip | `common.dart:175` | ActionChip |  | yardım: SSS ve terim açıklaması | KHV-FR-HLP-001, KHV-HMI-018 |
| _AdPrivacyOptionsTile | `settings_screen.dart:663` | ListTile | Google reklam tercihleri | metin testte: Google reklam tercihleri | KB-038 |
| _BeanList | `log.dart:608` | FloatingActionButton.extended | Çekirdek ekle | çekirdek formunda kavurmacı | KHV-FR-LOG-004 |
| _BeanList | `log.dart:629` | ListTile |  | bitmiş çekirdek arşivlenir | KHV-FR-LOG-004 |
| _BrewList | `log.dart:73` | FloatingActionButton.extended | Elle kaydet | metin testte: Elle kaydet | KB-032, KHV-FR-LOG-001, KHV-FR-LOG-002, KHV-FR-LOG-006 |
| _BrewList | `log.dart:138` | ListTile | Değerlendirilmedi | metin testte: Değerlendirilmedi | KB-032, KHV-FR-LOG-001, KHV-FR-LOG-002, KHV-FR-LOG-006 |
| _FilterMenu | `log.dart:189` | MenuAnchor |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _FilterMenu | `log.dart:193` | MenuItemButton |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _FilterMenu | `log.dart:199` | FilterChip |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _GearTile | `corner.dart:345` | ListTile |  | köşem: eşyalar, püf ve bugün | KB-041 |
| _LongBrewRow | `home.dart:585` | TactileButton |  | uzun demleme bitmeden açılınca | KHV-FR-BRW-010 |
| _MemoryRow | `home.dart:500` | PressScale |  | ana ekranda son iki anı | KB-032 |
| _MethodTile | `onboarding.dart:416` | InkWell |  | ilk açılış: araçlar sorulur | KB-041, KHV-HMI-028 |
| _ModelNameSheet | `settings_screen.dart:704` | TextField | Aracınızın adı | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-004 |
| _ModelNameSheet | `settings_screen.dart:715` | FilledButton | Kaydet | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-004 |
| _NextBrew | `home.dart:348` | PressScale |  | rehberle demle: sıradaki tarif | KHV-HMI-028 |
| _Question | `onboarding.dart:364` | ChoiceChip |  | tanışma: yardımcı ekipman ve kahve sorulur | KB-041 |
| _Question | `recipe_detail.dart:717` | OutlinedButton |  | eksik ekipman soruları cevaplanınca | KHV-HMI-016 |
| _Questionnaire | `taste.dart:864` | OutlinedButton |  | "Emin değilim" üç soruyla | KHV-HMI-015 |
| _RecipeRow | `home.dart:419` | PressScale |  | tarif: doz değişince su ölçeklenir | UC-07 |
| _RecipeRow | `home.dart:457` | TactileIconButton |  | favori ana ekranda, tek dokunuşla başlar | UC-07 |
| _ResultCard | `taste.dart:807` | FilledButton |  | tam döngü: rehberli demleme | KHV-FR-DIA-005 |
| _ResultCard | `taste.dart:818` | OutlinedButton |  | puan verilmezse kayıt puansız kalır | KHV-FR-DIA-005 |
| _ScoreBar | `taste.dart:675` | IconButton |  | tam döngü: rehberli demleme | KB-029 |
| _ShareSheet | `share_card.dart:224` | SegmentedButton |  | paylaşım kartı: görsel | KHV-FR-SOC-001 |
| _ShareSheet | `share_card.dart:256` | FilledButton.icon | Paylaş | paylaşım kartı: görsel | KHV-FR-SOC-001 |
| pickReportReason | `community.dart:353` | ListTile |  | topluluk: paylaşım menüsü | KHV-FR-FED-032 |
