# Sayfa ve öge izlenebilirliği

Bu dosya `python3 tool/ui_audit.py` ile üretilir; elle düzenlemeyin. CI güncel olmayan raporu reddeder (KB-034, KB-035).

Her sayfa `app/test/ui/pages_test.dart` kaydındaki ortak denetimden geçer: açılır ve başlığı görünür; 375 pt genişlikte ve en büyük yazı boyutunda taşmaz; sabit ögeler güvenli alanda; dokunulan her öge etiketli ve en az 48 dp; çekmece menü yok; geçiş en fazla 400 ms (KHV-HMI-025..029, HMI-031, KHV-NFR-008). Testin adı: `sayfa <rota>: ...`.

## Sayfalar

| Rota | Ekran | Sayfanın gereksinimi (kayıt) | Ekran sınıfı açıklaması | Ekrandaki etkileşimli öge (testli / toplam) |
| --- | --- | --- | --- | ---: |
| `/onboarding` | OnboardingScreen (`onboarding.dart`) | UC-01, KHV-FR-ONB-001, ONB-005, KHV-HMI-016, HMI-038 | KHV-FR-ONB-005, KHV-HMI-016, KHV-HMI-038, UC-01 | 2 / 2 |
| `/` | HomeScreen (`home.dart`) | UC-07, KHV-FR-RCP-011, RCP-012 | KB-026, KHV-FR-RCP-011, UC-01, UC-07 | 6 / 6 |
| `/recipe/:id` | RecipeDetailScreen (`recipe_detail.dart`) | KHV-FR-RCP-002, RCP-004, KHV-HMI-011 | KHV-FR-RCP-002, KHV-HMI-011 | 16 / 16 |
| `/calculator` | CalculatorScreen (`calculator.dart`) | KHV-FR-RCP-002, RCP-003 | KHV-FR-RCP-002, KHV-FR-RCP-003 | 0 / 0 |
| `/log` | LogScreen (`log.dart`) | UC-06, KHV-FR-LOG-001, LOG-002 | KHV-FR-LOG-001, UC-06 | 0 / 0 |
| `/log/new` | ManualBrewScreen (`log.dart`) | KHV-FR-LOG-006 | KHV-FR-LOG-006 | 1 / 1 |
| `/log/:id` | BrewDetailScreen (`log.dart`) | KHV-FR-LOG-001, LOG-003 | KHV-FR-LOG-001 | 8 / 8 |
| `/beans/new` | BeanEditScreen (`log.dart`) | KHV-FR-LOG-004 | KHV-FR-LOG-004 | 9 / 9 |
| `/beans/:id` | BeanEditScreen (`log.dart`) | KHV-FR-LOG-004, LOG-008 | KHV-FR-LOG-004 | 9 / 9 |
| `/equipment` | EquipmentScreen (`equipment.dart`) | UC-05, KHV-FR-EQP-001, EQP-002 | KB-017, KHV-FR-EQP-001, KHV-FR-EQP-006, UC-05 | 1 / 1 |
| `/settings` | SettingsScreen (`settings_screen.dart`) | KHV-FR-SET-001, SET-002 | KHV-FR-ONB-003, KHV-FR-SET-001 | 26 / 26 |
| `/settings/equipment` | EquipmentProfileScreen (`settings_screen.dart`) | KHV-FR-ONB-003, ONB-004 | KB-017, KHV-FR-ONB-003 | 5 / 5 |
| `/settings/maintenance` | MaintenanceScreen (`maintenance.dart`) | KHV-FR-ENG-001, ENG-002 | KHV-FR-ENG-001 | 9 / 9 |
| `/settings/scale` | ScaleScreen (`scale_screen.dart`) | KHV-FR-SCL-002, SCL-007 | KB-028, KHV-FR-SCL-007 | 9 / 9 |
| `/brew` | GuidedBrewScreen (`guided_brew.dart`) | UC-02, KHV-FR-BRW-001, BRW-002 | KHV-FR-BRW-001, KHV-HMI-001, UC-02 | 19 / 19 |
| `/taste/:id` | TasteScreen (`taste.dart`) | UC-03, KHV-FR-DIA-001, KHV-HMI-013 | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 | 13 / 13 |
| `/help` | HelpScreen (`help.dart`) | KHV-FR-HLP-001, HLP-002 | KHV-FR-HLP-001 | 1 / 1 |
| `/import/:payload` | ImportRecipeScreen (`import_recipe.dart`) | KHV-ARC-003, KHV-FR-SOC-003 | KHV-FR-SOC-003 | 1 / 1 |
| `/feedback` | FeedbackScreen (`feedback.dart`) | KHV-FR-HLP-003 | KHV-FR-HLP-003 | 3 / 3 |
| `/legal` | LegalScreen (`settings_screen.dart`) | KHV-NFR-037 | KHV-NFR-037 | 0 / 0 |

## Ögeler

Sınıf: ögenin içinde bulunduğu ekran veya ortak bileşen. Test: ögenin metniyle geçtiği test ya da ögenin üstündeki `// test:` notu.

| Sınıf | Konum | Öge | Metin | Test | Gereksinim |
| --- | --- | --- | --- | --- | --- |
| BeanEditScreen | `log.dart:779` | TextButton | Vazgeç | çekirdek silme onay ister | KB-022, KHV-HMI-009 |
| BeanEditScreen | `log.dart:784` | FilledButton | Sil | çekirdek silme onay ister | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:819` | IconButton | Sil | çekirdek silme onay ister | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:829` | TextField | Ad | metin testte | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:837` | TextField | Kavurmacı | metin testte | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:845` | TextField | Menşe | metin testte | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:861` | ListTile | Kavurma tarihi | metin testte | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:904` | SwitchListTile | Bitti, arşivle | metin testte | KHV-FR-LOG-004 |
| BeanEditScreen | `log.dart:919` | FilledButton | Kaydet | yeni çekirdekte çift dokunuş | KHV-FR-LOG-004 |
| BrewDetailScreen | `log.dart:257` | IconButton | Paylaş | anıdaki adlar ve yer paylaşıma girmez | KB-031, KHV-ARC-006 |
| BrewDetailScreen | `log.dart:276` | IconButton | Notu düzenle | metin testte | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:281` | IconButton | Kaydı sil | metin testte | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:325` | FilledButton.tonal | Tadı değerlendir | metin testte | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:361` | FilledButton.icon | Aynı parametrelerle demle | metin testte | KHV-FR-LOG-003 |
| BrewDetailScreen | `log.dart:392` | TextField |  | anı notu düzenlenir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:395` | TextButton | Vazgeç | anı notu düzenlenir | KHV-FR-LOG-001 |
| BrewDetailScreen | `log.dart:400` | FilledButton | Kaydet | anı notu düzenlenir | KHV-FR-LOG-001 |
| EquipmentProfileScreen | `settings_screen.dart:532` | CheckboxListTile |  | ekipman profili ayarlardan düzenlenir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:552` | ListTile |  | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:573` | ListTile | Öğütücü modeli | metin testte | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:580` | SwitchListTile | Terazim var | metin testte | KB-017, KHV-FR-ONB-003 |
| EquipmentProfileScreen | `settings_screen.dart:598` | SwitchListTile | Su filtresi veya uygun şişe suyu kullanıyorum | metin testte | KB-017, KHV-FR-ONB-003 |
| EquipmentScreen | `equipment.dart:69` | ChoiceChip |  | ekipman rehberinde yöntem seçimi | KB-017, KHV-FR-EQP-001, KHV-FR-EQP-006, UC-05 |
| FeedbackScreen | `feedback.dart:89` | TextField |  | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:101` | CheckboxListTile | Uygulama sürümü, işletim sistemi ve cihaz modelini ekle | hata bildirimi; cihaz bilgisi yalnız onayla | KHV-FR-HLP-003 |
| FeedbackScreen | `feedback.dart:115` | FilledButton | Gönder | metin testte | KHV-FR-HLP-003 |
| GuidedBrewScreen | `guided_brew.dart:192` | TextField |  | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:201` | TextButton | Vazgeç | elle ağırlık girişinde Vazgeç | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:206` | FilledButton | Kaydet | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:328` | OutlinedButton | Şimdi değil | metin testte | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:335` | OutlinedButton | İzin ver | metin testte | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:376` | TextButton | Anladım | metin testte | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:473` | TextButton | Listeye dön | metin testte | KB-029, KHV-FR-BRW-001 |
| GuidedBrewScreen | `guided_brew.dart:477` | FilledButton | Yine de başlat | metin testte | KB-029, KHV-FR-BRW-001 |
| GuidedBrewScreen | `guided_brew.dart:647` | TextButton | Devam et | metin testte | KB-029, KHV-FR-BRW-007, KHV-HMI-009 |
| GuidedBrewScreen | `guided_brew.dart:652` | FilledButton | Kaydetmeden çık | kaydetmeden çıkış menüden ve onayla | KHV-HMI-009 |
| GuidedBrewScreen | `guided_brew.dart:780` | CheckboxListTile |  | hazırlık listesi hatırlatıcıdır | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:820` | TextButton.icon | Çekirdek ekle | kayıtlı çekirdek yoksa hazırlıktan | KHV-FR-LOG-004 |
| GuidedBrewScreen | `guided_brew.dart:839` | FilledButton.icon | Demlemeyi başlat | metin testte | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:971` | ActionChip |  | elle ağırlık girişi demleme kaydına | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:981` | ActionChip | Dara | metin testte | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1018` | HoldButton | Bitir | metin testte | KB-029 |
| GuidedBrewScreen | `guided_brew.dart:1023` | FilledButton.tonalIcon | Arka planda takip et | metin testte | KB-029 |
| GuidedBrewScreen | `guided_brew.dart:1109` | PopupMenuItem | Vazgeç, kaydetme | metin testte | KHV-FR-BRW-001, KHV-HMI-001, UC-02 |
| GuidedBrewScreen | `guided_brew.dart:1126` | GestureDetector |  | tam döngü: rehberli demleme | KHV-HMI-006 |
| HelpScreen | `help.dart:73` | SearchBar | Terim ara | yardım: sözlük araması | KHV-FR-HLP-001 |
| HomeScreen | `home.dart:99` | IconButton | Hesaplayıcı | metin testte | KB-026, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:105` | IconButton | Yardım ve sözlük | yardım: sözlük araması | KB-026, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:153` | ChoiceChip |  | kalabalıkta araç sınırı | KB-026, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:179` | ChoiceChip |  | ne demliyoruz: yöntem seçimi | KB-026, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:191` | SearchBar | Tarif veya yöntem ara | arama Türkçe karakterlere duyarsız | KB-026, KHV-FR-RCP-011, UC-01, UC-07 |
| HomeScreen | `home.dart:202` | ListTile |  | ana ekranda son iki anı | KB-026, KHV-FR-RCP-011, UC-01, UC-07 |
| ImportRecipeScreen | `import_recipe.dart:87` | FilledButton | Tariflerime ekle | metin testte | KHV-FR-SOC-003 |
| MaintenanceScreen | `maintenance.dart:29` | FloatingActionButton.extended | Bakım ekle | metin testte | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:72` | Switch |  | bakım görevi kapatılır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:104` | FilledButton.tonal | Bugün yaptım | metin testte | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:110` | TextButton | Vazgeç | elle eklenen bakım ekleme ve onaylı kaldırma | KB-031 |
| MaintenanceScreen | `maintenance.dart:124` | TextButton | Vazgeç | elle eklenen bakım ekleme ve onaylı kaldırma | KB-031 |
| MaintenanceScreen | `maintenance.dart:129` | FilledButton | Kaldır | metin testte | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:164` | TextField | Ne yapılacak? (ör. Kireç çözme) | elle eklenen bakım ekleme ve onaylı kaldırma | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:185` | TextButton | Vazgeç | bakım görevi kapatılır | KHV-FR-ENG-001 |
| MaintenanceScreen | `maintenance.dart:190` | FilledButton | Ekle | elle eklenen bakım ekleme ve onaylı kaldırma | KHV-FR-ENG-001 |
| ManualBrewScreen | `log.dart:571` | FilledButton | Kaydet ve tadı değerlendir | metin testte | KHV-FR-LOG-006 |
| OnboardingScreen | `onboarding.dart:107` | TextButton | Şimdilik atla | metin testte | KHV-HMI-028 |
| OnboardingScreen | `onboarding.dart:111` | FilledButton.icon | Devam | metin testte | KHV-HMI-028 |
| RecipeDetailScreen | `recipe_detail.dart:116` | IconButton |  | yıldız, miktar değiştirildikten | KB-016, KB-018, KB-030, KHV-FR-RCP-011 |
| RecipeDetailScreen | `recipe_detail.dart:136` | PopupMenuItem | Kendi tarifim olarak kaydet | metin testte | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:142` | PopupMenuItem | Paylaş | paylaşım kartı: görsel | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:144` | PopupMenuItem | Yeniden adlandır | paylaşım kartı: görsel | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:149` | PopupMenuItem | Sil | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:173` | SwitchListTile | Ayrıntılar | metin testte | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:238` | TextButton | Sıfırla | metin testte | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:244` | TextButton | Kaydet | düzenleme sürerken yeniden adlandırma | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:250` | FilledButton.icon | Rehberle demle | metin testte | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:275` | TextButton | Kal | metin testte | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:280` | FilledButton | Kaydetmeden çık | tarifte kaydedilmemiş değişiklik | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:488` | TextField |  | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:491` | TextButton | Vazgeç | tarif adı ve silme pencerelerinde Vazgeç | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:496` | FilledButton | Kaydet | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| RecipeDetailScreen | `recipe_detail.dart:566` | TextButton | Vazgeç | tarif adı ve silme pencerelerinde Vazgeç | KHV-FR-RCP-014 |
| RecipeDetailScreen | `recipe_detail.dart:571` | FilledButton | Sil | kendi tarifi yeniden adlandırılır ve silinir | KHV-FR-RCP-002, KHV-HMI-011 |
| ScaleScreen | `scale_screen.dart:226` | OutlinedButton | Eşleştirmeyi kaldır | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:254` | FilledButton | Bluetooth ile terazi ara | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:262` | FilledButton | Yeniden dene | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:296` | FilledButton | Destek talebi gönder | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:301` | OutlinedButton | Başka cihaz ara | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:309` | ListTile |  | izin açıklaması önce gösterilir | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:339` | OutlinedButton | Okunmuyor, vazgeç | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:362` | FilledButton | Evet, aynı | metin testte | KB-028, KHV-FR-SCL-007 |
| ScaleScreen | `scale_screen.dart:366` | OutlinedButton | Hayır, farklı | metin testte | KB-028, KHV-FR-SCL-007 |
| SettingsScreen | `settings_screen.dart:52` | ListTile | Demleme araçları | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:63` | ListTile | Terazi | metin testte | KB-028 |
| SettingsScreen | `settings_screen.dart:69` | ListTile | Profil seviyesi | metin testte | KB-028 |
| SettingsScreen | `settings_screen.dart:93` | SwitchListTile | Görsel (ekran rengi) | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:99` | SwitchListTile | Ses | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:105` | SwitchListTile | Titreşim | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:113` | SwitchListTile | Sessiz modda da sesli rehber | metin testte | KB-029, KHV-FR-BRW-012 |
| SettingsScreen | `settings_screen.dart:126` | SwitchListTile | Sesli adım komutu | metin testte | KB-029, KHV-ARC-006, KHV-FR-BRW-012 |
| SettingsScreen | `settings_screen.dart:143` | SwitchListTile |  | görsel uyarı ve bildirim türleri | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:156` | SwitchListTile | Sessiz saatler | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:177` | OutlinedButton |  | sessiz saatler: başlangıç saati | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:184` | OutlinedButton |  | sessiz saatler: başlangıç saati | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:191` | ListTile | Bakım hatırlatıcıları | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:224` | SwitchListTile | Anonim kullanım ölçümü | metin testte | KB-034, KHV-HMI-039, KHV-NFR-016 |
| SettingsScreen | `settings_screen.dart:234` | SwitchListTile | Çökme raporu | metin testte | KHV-HMI-039 |
| SettingsScreen | `settings_screen.dart:245` | ListTile | Verimi dışa aktar | metin testte | KB-031, KHV-ARC-006 |
| SettingsScreen | `settings_screen.dart:254` | ListTile | Yedekten geri yükle | metin testte | KB-031, KHV-ARC-006 |
| SettingsScreen | `settings_screen.dart:260` | ListTile | Tüm verimi sil | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:268` | ListTile | Yardım ve sözlük | ayarlardan yardım ve kullanım koşulları | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:273` | ListTile | Hata bildir veya öneri gönder | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:278` | ListTile | Kullanım koşulları ve emniyet beyanı | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:283` | ListTile | Açık kaynak lisansları | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:361` | TextButton | Vazgeç | yedek geri yüklemede Vazgeç | KHV-NFR-030 |
| SettingsScreen | `settings_screen.dart:365` | FilledButton | Geri yükle | metin testte | KHV-FR-ONB-003, KHV-FR-SET-001 |
| SettingsScreen | `settings_screen.dart:432` | TextButton | Vazgeç | tüm verimi sil onay ister | KHV-FR-SET-003 |
| SettingsScreen | `settings_screen.dart:436` | FilledButton | Kalıcı olarak sil | metin testte | KHV-FR-SET-003 |
| TasteScreen | `taste.dart:144` | FilterChip |  | anı: kişi ve yer eklenir | KB-032 |
| TasteScreen | `taste.dart:151` | ActionChip | Kişi ekle | metin testte | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:170` | ChoiceChip |  | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:175` | ActionChip | Başka yer | metin testte | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:197` | TextField |  | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:206` | TextButton | Vazgeç | kişi ekleme penceresinde Vazgeç | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:211` | FilledButton | Ekle | anı: kişi ve yer eklenir | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:432` | TextButton.icon | Emin değilim | metin testte | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:438` | CheckboxListTile | Hem ekşi hem acı | metin testte | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:449` | CheckboxListTile |  | "Hem ekşi hem acı", "Düz" | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:461` | CheckboxListTile |  | "Hem ekşi hem acı", "Düz" | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:480` | TextField | Aklında kalan (isteğe bağlı) | metin testte | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| TasteScreen | `taste.dart:490` | FilledButton | Öneriyi göster | metin testte | KHV-FR-BRW-008, KHV-FR-DIA-001, KHV-HMI-013, UC-03, UC-04 |
| EmptyState | `common.dart:276` | FilledButton |  | boş anılarda "İlk demlemeyi başlat" | KHV-HMI-028 |
| HoldButton | `common.dart:329` | HoldButton |  | Bitir basılı tutulunca | KHV-HMI-009, KHV-HMI-025 |
| NumberStepper | `common.dart:51` | TextField |  | sayı alanı: değere dokununca | KHV-HMI-012 |
| NumberStepper | `common.dart:60` | TextButton | Vazgeç | sayı alanı: değere dokununca | KHV-HMI-011 |
| NumberStepper | `common.dart:64` | FilledButton | Tamam | metin testte | KHV-HMI-011 |
| NumberStepper | `common.dart:101` | InkWell |  | sayı alanı: değere dokununca | KHV-HMI-011 |
| NumberStepper | `common.dart:129` | Slider |  | sayı alanı: değere dokununca | KHV-HMI-011 |
| TastePad | `taste.dart:643` | ChoiceChip |  | iki boyutlu tat alanı | KHV-HMI-013, KHV-HMI-031 |
| TermChip | `common.dart:175` | ActionChip |  | yardım: SSS ve terim açıklaması | KHV-FR-HLP-001, KHV-HMI-018 |
| _BeanList | `log.dart:597` | FloatingActionButton.extended | Çekirdek ekle | çekirdek formunda kavurmacı | KHV-FR-LOG-004 |
| _BeanList | `log.dart:618` | ListTile |  | bitmiş çekirdek arşivlenir | KHV-FR-LOG-004 |
| _BrewList | `log.dart:72` | FloatingActionButton.extended | Elle kaydet | metin testte | KB-032, KHV-FR-LOG-001, KHV-FR-LOG-002, KHV-FR-LOG-006 |
| _BrewList | `log.dart:137` | ListTile | Değerlendirilmedi | metin testte | KB-032, KHV-FR-LOG-001, KHV-FR-LOG-002, KHV-FR-LOG-006 |
| _FilterMenu | `log.dart:189` | MenuItemButton |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _FilterMenu | `log.dart:195` | FilterChip |  | günlük yönteme, çekirdeğe ve puana göre | KHV-FR-LOG-002 |
| _LongBrewCard | `home.dart:298` | ListTile |  | uzun demleme bitmeden açılınca | KHV-FR-BRW-010 |
| _LongBrewCard | `home.dart:303` | FilledButton.tonal |  | uzun demleme bitmeden açılınca | KHV-FR-BRW-010 |
| _MethodTile | `onboarding.dart:149` | InkWell |  | ilk açılış: yalnız araç sorulur | KHV-HMI-028 |
| _ModelNameSheet | `settings_screen.dart:642` | TextField | Aracınızın adı | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-004 |
| _ModelNameSheet | `settings_screen.dart:653` | FilledButton | Kaydet | araç adı serbest metinle girilir | KB-017, KHV-FR-ONB-004 |
| _Question | `recipe_detail.dart:647` | OutlinedButton |  | eksik ekipman soruları cevaplanınca | KHV-HMI-016 |
| _Questionnaire | `taste.dart:863` | OutlinedButton |  | "Emin değilim" üç soruyla | KHV-HMI-015 |
| _RecipeTile | `home.dart:256` | ListTile |  | tarif: doz değişince su ölçeklenir | UC-07 |
| _RecipeTile | `home.dart:270` | IconButton.filled |  | favori ana ekranda, tek dokunuşla başlar | UC-07 |
| _ResultCard | `taste.dart:806` | FilledButton |  | tam döngü: rehberli demleme | KHV-FR-DIA-005 |
| _ResultCard | `taste.dart:817` | OutlinedButton |  | puan verilmezse kayıt puansız kalır | KHV-FR-DIA-005 |
| _ScoreBar | `taste.dart:674` | IconButton |  | tam döngü: rehberli demleme | KB-029 |
| _ShareSheet | `share_card.dart:254` | FilledButton.icon | Paylaş | paylaşım kartı: görsel | KHV-FR-SOC-001 |
