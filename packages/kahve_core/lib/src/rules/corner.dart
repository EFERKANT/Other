import 'package:meta/meta.dart';

import '../model/brew_method.dart';
import '../model/equipment.dart';
import 'profile_rules.dart';

/// Kahvenin biçimi (KB-041, tanışma 3. adım).
enum CoffeeForm {
  /// Çekirdek.
  beans,

  /// Öğütülmüş.
  ground,

  /// Bilmiyorum.
  unknown,
}

/// Kavrum derecesi.
enum RoastPreference {
  /// Açık.
  light,

  /// Orta.
  medium,

  /// Koyu.
  dark,

  /// Bilmiyorum.
  unknown,
}

/// Nasıl içmeyi sever.
enum TastePreference {
  /// Sade.
  black,

  /// Sütlü.
  milky,

  /// Sert.
  strong,

  /// Yumuşak.
  mild,
}

/// Günde kaç fincan.
enum DailyCups {
  /// 1-2 fincan.
  oneOrTwo,

  /// 3-4 fincan.
  threeOrFour,

  /// Daha çok.
  more,
}

/// Kahve alışkanlığı.
enum CoffeeRoutine {
  /// Hafta içi aceleyle.
  rushed,

  /// Keyifle, acelesiz.
  leisurely,

  /// Misafirle.
  guests,
}

/// Kullanıcının kahvesi ve alışkanlığı (KB-041). Her alan isteğe bağlıdır;
/// `null` sorulmadı veya atlandı demektir.
@immutable
class CoffeeProfile {
  /// Bir kahve profili oluşturur.
  const CoffeeProfile({
    this.form,
    this.roast,
    this.taste,
    this.cups,
    this.routine,
  });

  /// JSON'dan okur; bilinmeyen değerler `null` sayılır.
  factory CoffeeProfile.fromJson(Map<String, Object?> j) {
    T? pick<T extends Enum>(List<T> values, Object? v) =>
        v is String ? values.asNameMap()[v] : null;
    return CoffeeProfile(
      form: pick(CoffeeForm.values, j['form']),
      roast: pick(RoastPreference.values, j['roast']),
      taste: pick(TastePreference.values, j['taste']),
      cups: pick(DailyCups.values, j['cups']),
      routine: pick(CoffeeRoutine.values, j['routine']),
    );
  }

  /// Boş profil.
  static const empty = CoffeeProfile();

  /// Kahvenin biçimi.
  final CoffeeForm? form;

  /// Kavrum.
  final RoastPreference? roast;

  /// Tat tercihi.
  final TastePreference? taste;

  /// Günlük fincan.
  final DailyCups? cups;

  /// Alışkanlık.
  final CoffeeRoutine? routine;

  /// Değiştirilmiş kopya.
  CoffeeProfile copyWith({
    CoffeeForm? form,
    RoastPreference? roast,
    TastePreference? taste,
    DailyCups? cups,
    CoffeeRoutine? routine,
  }) => CoffeeProfile(
    form: form ?? this.form,
    roast: roast ?? this.roast,
    taste: taste ?? this.taste,
    cups: cups ?? this.cups,
    routine: routine ?? this.routine,
  );

  /// JSON'a yazar.
  Map<String, Object?> toJson() => {
    if (form != null) 'form': form!.name,
    if (roast != null) 'roast': roast!.name,
    if (taste != null) 'taste': taste!.name,
    if (cups != null) 'cups': cups!.name,
    if (routine != null) 'routine': routine!.name,
  };

  @override
  bool operator ==(Object other) =>
      other is CoffeeProfile &&
      other.form == form &&
      other.roast == roast &&
      other.taste == taste &&
      other.cups == cups &&
      other.routine == routine;

  @override
  int get hashCode => Object.hash(form, roast, taste, cups, routine);
}

/// Kahve köşesindeki bir eşya türü (KB-041).
enum GearKind {
  /// Demleme aracı ([Gear.method] dolu).
  brewer,

  /// Öğütücü.
  grinder,

  /// Terazi.
  scale,

  /// Su ısıtıcı.
  kettle,

  /// Süt köpürtücü.
  milkFrother,
}

/// Köşedeki veya keşfedilecek bir eşya.
@immutable
class Gear {
  /// Bir eşya oluşturur.
  const Gear(this.kind, [this.method]);

  /// Kimlikten okur (`brewer:v60`, `grinder`...). Geçersizse `null`.
  static Gear? tryParse(String id) {
    final parts = id.split(':');
    final kind = GearKind.values.asNameMap()[parts.first];
    if (kind == null) return null;
    if (kind == GearKind.brewer) {
      if (parts.length != 2) return null;
      final m = BrewMethod.values.where((b) => b.id == parts[1]).firstOrNull;
      return m == null ? null : Gear(kind, m);
    }
    return parts.length == 1 ? Gear(kind) : null;
  }

  /// Tür.
  final GearKind kind;

  /// Demleme aracının yöntemi.
  final BrewMethod? method;

  /// Kalıcı kimlik; içerik paketindeki eşya sayfasının anahtarı.
  String get id => method == null ? kind.name : '${kind.name}:${method!.id}';

  @override
  bool operator ==(Object other) =>
      other is Gear && other.kind == kind && other.method == method;

  @override
  int get hashCode => Object.hash(kind, method);
}

/// Köşedeki eşyalar: önce demleme araçları, sonra yardımcılar (KB-041).
/// Öğütücüsü "yok", terazisi veya köpürtücüsü olmayanlar köşede görünmez.
List<Gear> ownedGear(EquipmentProfile e) => [
  for (final m in BrewMethod.values)
    if (e.brewers.contains(m)) Gear(GearKind.brewer, m),
  if (e.grinder != null && e.grinder != GrinderType.none)
    const Gear(GearKind.grinder),
  if (e.scaleConfirmed) const Gear(GearKind.scale),
  if (e.kettle != null) const Gear(GearKind.kettle),
  if (e.hasMilkFrother ?? false) const Gear(GearKind.milkFrother),
];

/// Keşfet: köşede olmayan eşyalar. Köşeye en çok katkısı olan (bir sonraki
/// öneri, KHV-FR-EQP-004) başta; sonra eksik yardımcılar, sonra yeni
/// demleme araçları. Marka ve model yoktur (KB-017).
List<Gear> discoverGear(EquipmentProfile e) {
  final helpers = <Gear>[
    if (e.grinder == null || !e.grinder!.isBurr) const Gear(GearKind.grinder),
    if (!e.scaleConfirmed) const Gear(GearKind.scale),
    if (!(e.kettle?.isGooseneck ?? false)) const Gear(GearKind.kettle),
    if (!(e.hasMilkFrother ?? false)) const Gear(GearKind.milkFrother),
  ];
  final next = switch (nextPurchase(e, usesFreshBeans: true)) {
    PurchaseItem.burrGrinder ||
    PurchaseItem.espressoGrinder => const Gear(GearKind.grinder),
    PurchaseItem.scale => const Gear(GearKind.scale),
    PurchaseItem.gooseneckKettle => const Gear(GearKind.kettle),
    _ => null,
  };
  return [
    if (next != null && helpers.contains(next)) next,
    for (final g in helpers)
      if (g != next) g,
    for (final m in BrewMethod.values)
      if (!e.brewers.contains(m)) Gear(GearKind.brewer, m),
  ];
}

/// Keşfet'te öne çıkan eşya: köşeye en çok katkısı olan (KB-041).
Gear? topContribution(EquipmentProfile e) {
  final list = discoverGear(e);
  final next = nextPurchase(e, usesFreshBeans: true);
  if (next == null || next == PurchaseItem.waterFilter) return null;
  return list.isEmpty || list.first.kind == GearKind.brewer ? null : list.first;
}

/// Köşeye özel püf noktası (KB-041). Metinler arayüzde; burada yalnız hangi
/// durumda hangisinin geçerli olduğu.
enum CornerTip {
  /// İnce ağızlı ısıtıcı olmadan elle döküm: kaşığın sırtından dök.
  pourOverWithoutGooseneck,

  /// Öğütülmüş kahveyi doğru sakla.
  storeGroundCoffee,

  /// Bıçaklı öğütücüde kısa vuruşlar.
  bladeGrinderPulses,

  /// Terazi yok: ölçü kaşığını hep aynı doldur.
  consistentSpoon,

  /// French press için kaba öğütüm.
  frenchPressCoarse,

  /// Cezvede kısık ateş.
  turkishLowHeat,

  /// Köpürtücü olmadan süt köpüğü.
  milkWithoutFrother,

  /// Koyu kavrumda daha serin su.
  darkRoastCooler,

  /// Açık kavrumda daha sıcak su.
  lightRoastHotter,

  /// Acele sabahlar için akşamdan hazırlık.
  prepTheNightBefore,
}

/// Elindekine ve kahvene göre püf noktaları, önem sırasıyla. [method]
/// verilirse yalnız o demlemeyle ilgili olanlar (KB-041).
List<CornerTip> cornerTips(
  EquipmentProfile e,
  CoffeeProfile c, {
  BrewMethod? method,
}) {
  bool uses(BrewMethod m) =>
      method == null ? e.brewers.contains(m) : method == m;
  final pourOver = uses(BrewMethod.v60) || uses(BrewMethod.chemex);
  final brewsWithWater = method == null
      ? e.brewers.any((m) => m != BrewMethod.coldBrew)
      : method != BrewMethod.coldBrew;
  return [
    if (pourOver && e.kettle != null && !e.kettle!.isGooseneck)
      CornerTip.pourOverWithoutGooseneck,
    if (uses(BrewMethod.turkish)) CornerTip.turkishLowHeat,
    if (uses(BrewMethod.frenchPress) && (e.grinder?.isBurr ?? false))
      CornerTip.frenchPressCoarse,
    if (e.grinder == GrinderType.blade) CornerTip.bladeGrinderPulses,
    if (e.hasScale == false) CornerTip.consistentSpoon,
    if (c.form == CoffeeForm.ground || e.grinder == GrinderType.none)
      CornerTip.storeGroundCoffee,
    if (brewsWithWater && c.roast == RoastPreference.dark)
      CornerTip.darkRoastCooler,
    if (brewsWithWater && c.roast == RoastPreference.light)
      CornerTip.lightRoastHotter,
    if (method == null &&
        c.taste == TastePreference.milky &&
        !(e.hasMilkFrother ?? false))
      CornerTip.milkWithoutFrother,
    if (method == null && c.routine == CoffeeRoutine.rushed)
      CornerTip.prepTheNightBefore,
  ];
}
