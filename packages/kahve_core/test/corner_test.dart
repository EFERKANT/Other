import 'package:kahve_core/kahve_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('kahve profili (KB-041)', () {
    test('JSON gidiş-dönüş; boş alan yazılmaz, bilinmeyen değer yok sayılır '
        '(KB-041)', () {
      const c = CoffeeProfile(
        form: CoffeeForm.beans,
        roast: RoastPreference.medium,
        taste: TastePreference.milky,
        cups: DailyCups.threeOrFour,
        routine: CoffeeRoutine.rushed,
      );
      expect(CoffeeProfile.fromJson(c.toJson()), c);
      expect(CoffeeProfile.empty.toJson(), isEmpty);
      expect(
        CoffeeProfile.fromJson(const {'form': 'yok', 'roast': 3}),
        CoffeeProfile.empty,
      );
      expect(
        c.copyWith(roast: RoastPreference.dark).roast,
        RoastPreference.dark,
      );
      expect(c.hashCode, CoffeeProfile.fromJson(c.toJson()).hashCode);
    });

    test('süt köpürtücü ekipman profilinde saklanır; eski kayıtta sorulmamış '
        'sayılır (KB-041)', () {
      const e = EquipmentProfile(hasMilkFrother: true);
      expect(EquipmentProfile.fromJson(e.toJson()), e);
      expect(EquipmentProfile.fromJson(const {}).hasMilkFrother, isNull);
      expect(e.copyWith(hasScale: true).hasMilkFrother, isTrue);
    });
  });

  group('köşe ve keşfet (KB-041)', () {
    const e = EquipmentProfile(
      brewers: {BrewMethod.v60, BrewMethod.turkish},
      grinder: GrinderType.handBurr,
      hasScale: false,
      kettle: KettleType.standard,
      hasMilkFrother: false,
    );

    test('köşede önce demleme araçları, sonra sahip olunan yardımcılar; '
        'olmayan görünmez (KB-041)', () {
      expect(ownedGear(e).map((g) => g.id), [
        'brewer:v60',
        'brewer:turkish',
        'grinder',
        'kettle',
      ]);
      expect(
        ownedGear(
          const EquipmentProfile(
            grinder: GrinderType.none,
            hasScale: true,
            hasMilkFrother: true,
          ),
        ).map((g) => g.id),
        ['scale', 'milkFrother'],
      );
    });

    test('keşfet: köşeye en çok katkısı olan başta, sahip olunan araç yok '
        '(KB-041, KHV-FR-EQP-004)', () {
      final d = discoverGear(e);
      expect(d.first, const Gear(GearKind.scale));
      expect(topContribution(e), const Gear(GearKind.scale));
      expect(d, isNot(contains(const Gear(GearKind.brewer, BrewMethod.v60))));
      expect(d, contains(const Gear(GearKind.brewer, BrewMethod.mokaPot)));
      expect(d, contains(const Gear(GearKind.kettle)), reason: 'gooseneck yok');
      expect(d.toSet(), hasLength(d.length), reason: 'tekrar yok');
      const full = EquipmentProfile(
        brewers: {BrewMethod.v60},
        grinder: GrinderType.electricBurr,
        hasScale: true,
        kettle: KettleType.gooseneck,
        hasWaterFilter: true,
        hasMilkFrother: true,
      );
      expect(topContribution(full), isNull);
      expect(
        discoverGear(full).every((g) => g.kind == GearKind.brewer),
        isTrue,
      );
    });

    test('eşya kimliği gidiş-dönüş; geçersiz kimlik reddedilir (KB-041)', () {
      for (final g in [...ownedGear(e), ...discoverGear(e)]) {
        expect(Gear.tryParse(g.id), g);
      }
      expect(Gear.tryParse('brewer'), isNull);
      expect(Gear.tryParse('brewer:yok'), isNull);
      expect(Gear.tryParse('scale:v60'), isNull);
      expect(Gear.tryParse('zil'), isNull);
    });
  });

  group('köşeye özel püf (KB-041)', () {
    test('ince ağızlı ısıtıcı olmadan V60: kaşık sırtı; cezve: kısık ateş; '
        'terazi yok: aynı kaşık (KB-041)', () {
      const e = EquipmentProfile(
        brewers: {BrewMethod.v60, BrewMethod.turkish},
        grinder: GrinderType.handBurr,
        hasScale: false,
        kettle: KettleType.standard,
      );
      expect(cornerTips(e, CoffeeProfile.empty), [
        CornerTip.pourOverWithoutGooseneck,
        CornerTip.turkishLowHeat,
        CornerTip.consistentSpoon,
      ]);
      expect(cornerTips(e, CoffeeProfile.empty, method: BrewMethod.turkish), [
        CornerTip.turkishLowHeat,
        CornerTip.consistentSpoon,
      ]);
      expect(
        cornerTips(
          e.copyWith(kettle: KettleType.gooseneck),
          CoffeeProfile.empty,
          method: BrewMethod.v60,
        ),
        isNot(contains(CornerTip.pourOverWithoutGooseneck)),
      );
    });

    test('kahveye ve alışkanlığa göre püfler (KB-041)', () {
      const e = EquipmentProfile(
        brewers: {BrewMethod.frenchPress},
        grinder: GrinderType.blade,
        hasScale: true,
      );
      expect(
        cornerTips(
          e,
          const CoffeeProfile(
            form: CoffeeForm.ground,
            roast: RoastPreference.dark,
            taste: TastePreference.milky,
            routine: CoffeeRoutine.rushed,
          ),
        ),
        [
          CornerTip.bladeGrinderPulses,
          CornerTip.storeGroundCoffee,
          CornerTip.darkRoastCooler,
          CornerTip.milkWithoutFrother,
          CornerTip.prepTheNightBefore,
        ],
      );
      expect(
        cornerTips(
          e.copyWith(grinder: GrinderType.handBurr, hasMilkFrother: true),
          const CoffeeProfile(
            roast: RoastPreference.light,
            taste: TastePreference.milky,
          ),
        ),
        [CornerTip.frenchPressCoarse, CornerTip.lightRoastHotter],
      );
      expect(
        cornerTips(
          const EquipmentProfile(brewers: {BrewMethod.coldBrew}),
          const CoffeeProfile(roast: RoastPreference.dark),
          method: BrewMethod.coldBrew,
        ),
        isEmpty,
        reason: 'soğuk demlemede su sıcaklığı püfü yok',
      );
    });
  });

  group('eşya sayfaları (KB-041)', () {
    test('pakette her eşyanın tek sayfası var; boş metin, marka ve bağlantı '
        'yok (KB-041, KB-017)', () {
      final b = loadBundle();
      for (final m in BrewMethod.values) {
        expect(
          b.gearContent(Gear(GearKind.brewer, m)),
          isNotNull,
          reason: m.id,
        );
      }
      for (final c in b.gear) {
        final texts = [
          c.summary,
          c.contribution,
          ...c.tips,
          ...c.mistakes,
          ...c.care,
          ...c.makes,
        ];
        expect(texts.every((t) => t.trim().isNotEmpty), isTrue);
        expect(c.mistakes, isNotEmpty, reason: c.gear.id);
        expect(c.care, isNotEmpty, reason: c.gear.id);
        expect(c.makes, isNotEmpty, reason: c.gear.id);
        expect(
          texts.any((t) => t.contains('http') || t.contains('TL')),
          isFalse,
        );
        if (c.gear.kind != GearKind.brewer) {
          expect(c.tips, isNotEmpty, reason: c.gear.id);
        }
      }
    });

    test('eksik veya geçersiz eşya sayfası paketi reddeder (KB-041)', () {
      final j = loadBundleJson();
      final gear = [...(j['gear']! as List)]..removeLast();
      expect(
        () => ContentBundle.fromJson({...j, 'gear': gear}),
        throwsFormatException,
      );
      expect(
        () => ContentBundle.fromJson({
          ...j,
          'gear': [
            ...gear,
            {'id': 'zil', 'summary': 'x', 'contribution': 'y'},
          ],
        }),
        throwsFormatException,
      );
    });
  });
}
