# App Store'a ilk gönderim (1.0.0)

Bu dosya App Store Connect'e girilecek metinleri ve cevapları içerir. **[SEN]** ile işaretli adımları yalnız ürün sahibi yapabilir: Apple hesabı, imza ve onay ister.

## Adımlar

1. **[SEN]** Apple Developer Program üyeliği etkin olmalı (yıllık ücretli; yeni üyelikte kimlik doğrulaması günler sürebilir).
2. **[SEN]** Paket kimliği kararı: projede `com.evkahvesi.evKahvesi`. İlk yüklemeden sonra **değiştirilemez**.
3. **[SEN]** App Store Connect > Apps > + ile uygulama kaydı aç (ad, Türkçe, paket kimliği, SKU).
4. **[SEN]** Mac'te Xcode 26 veya üstü ile `app/ios/Runner.xcworkspace` aç; Signing & Capabilities > Team seç.
5. **[SEN]** `cd app && flutter build ipa --release`, sonra Transporter ile yükle.
6. **[SEN]** Aşağıdaki metinleri, ekran görüntülerini ve gizlilik cevaplarını gir; **Submit for Review**.

Gerçek bir iPhone'da en az bir tam demleme yapılmadan gönderilmez (`docs/kalite/yayin-kontrol-listesi.md`).

## Metinler

- **Ad (30):** Ev Kahvesi: Demleme Rehberi
- **Alt başlık (30):** V60, espresso, Türk kahvesi
- **Kategori:** Yiyecek ve İçecek
- **Yaş sınırı:** anketteki bütün soruların cevabı "Yok"
- **Fiyat:** Ücretsiz
- **Anahtar kelimeler (100):** kahve,demleme,v60,espresso,chemex,aeropress,french press,moka,türk kahvesi,tarif,zamanlayıcı,terazi

**Açıklama:**

> Elinizdeki ekipmanla daha iyi kahve.
>
> Ev Kahvesi demlerken yanınızda durur: ne zaman, ne kadar su dökeceğinizi söyler, siz döktükçe ekrandaki sürahi dolar.
>
> • 9 yöntem: V60, Chemex, espresso, French press, AeroPress, filtre kahve makinesi, moka pot, Türk kahvesi, cold brew
> • Adım adım rehber: büyük yazı, ses, titreşim ve sesli anlatım
> • Dökme temposu; BOOKOO Bluetooth teraziyle canlı ağırlık
> • Tadı söyleyin, bir sonraki demleme için öneri alın
> • Kahve köşeniz: ekipmanınıza özel püf noktaları ve bakım
> • Anılar: kiminle, nerede, nasıldı
>
> Hesap gerekmez. Kayıtlarınız yalnız telefonunuzda kalır.

## Gizlilik

- **App Privacy:** "Data Not Collected". Reklam, analitik ve topluluk bu sürümde kapalıdır (`bundle.json` `flags`). Biri açılırsa bu cevap ve `PrivacyInfo.xcprivacy` **aynı sürümde** güncellenir.
- **İzleme (ATT):** Hayır. İzin penceresi gösterilmez.
- **Gizlilik politikası adresi zorunludur:** **[SEN]** herkese açık bir adres gerekir.
- **Şifreleme:** `ITSAppUsesNonExemptEncryption = false` tanımlı; soru çıkmaz.

## İnceleme notu (App Review'a)

> The app works fully offline and needs no account. To try it: finish or skip onboarding, tap "Demlemeye başla" on the first screen, then "Demlemeyi başlat". Bluetooth is only used to read an optional BOOKOO coffee scale; without a scale every feature works by manual entry.

## Bilinen riskler

- `Info.plist` içindeki AdMob kimliği Google'ın **test** kimliğidir. Reklam kapalıyken SDK başlatılmaz; reklam açılmadan önce gerçek kimlikle değiştirilir.
- iPad de desteklenir olarak işaretli: Apple iPad'de de dener ve iPad ekran görüntüsü ister.
