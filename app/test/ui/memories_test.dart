import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:ev_kahvesi/data/database.dart';
import 'package:ev_kahvesi/ui/share_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Sohbet 2. aşama: "Bugün kiminle?" ve anılar (KB-032).
void main() {
  testWidgets('"Bir arkadaşla" tarifi iki kişiye ölçekler; ölçekleme '
      'düzenleme sayılmaz (KB-032, KHV-FR-RCP-010)', (tester) async {
    await setUpEnv(tester, settings: v60User);
    await stepTo(tester, choice('Bir arkadaşla'));
    await tester.tap(choice('Bir arkadaşla'));
    await settle(tester);
    await tapRecipe(tester, 'V60 başlangıç');
    await settle(tester);
    // Fincan hacmi 200 ml: iki kişi 400 g su, oran korunur.
    await stepTo(tester, find.text('400 g'));
    expect(find.text('400 g'), findsWidgets);
    expect(find.text('Sıfırla'), findsNothing, reason: 'düzenleme değil');
    await tester.tap(find.text('Rehberle demle'));
    await settle(tester);
    expect(find.textContaining('400 g su'), findsOneWidget);
    // Çıkışta "kaydedilmedi" sorusu çıkmaz.
    await tester.binding.handlePopRoute();
    await settle(tester, 30);
    await tester.binding.handlePopRoute();
    await settle(tester, 30);
    expect(find.text('Değişiklikler kaydedilmedi'), findsNothing);
    await stepTo(tester, find.text('Bugün kiminle?'));
    expect(find.text('Bugün kiminle?'), findsOneWidget);
  });

  testWidgets('anı: kişi ve yer eklenir, Anılar listesinde ve ayrıntıda '
      'görünür, ad sonraki anıda önerilir (KB-032)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    Future<void> openNewTasting() async {
      await tester.tap(tab('Anılar').last);
      await settle(tester);
      await tester.tap(find.text('Elle kaydet'));
      await settle(tester);
      await tester.tap(find.text('Kaydet ve tadı değerlendir'));
      await settle(tester);
    }

    Future<void> reveal(Finder f) async {
      if (f.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          f,
          200,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(f);
      await settle(tester);
    }

    await openNewTasting();
    await reveal(find.text('Kişi ekle'));
    await tester.tap(find.text('Kişi ekle'));
    await settle(tester);
    expect(find.text('Yalnız bu telefonda saklanır.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Ad'), 'Elif');
    await tester.tap(find.widgetWithText(FilledButton, 'Ekle'));
    await settle(tester);
    await reveal(find.widgetWithText(ChoiceChip, 'Balkonda'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Balkonda'));
    await settle(tester);
    await reveal(find.text('Öneriyi göster'));
    await tester.tap(find.text('Öneriyi göster'));
    await settle(tester);
    await reveal(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await settle(tester, 10);

    final b = (await tester.runAsync(() => env.db.watchBrews().first))!.single;
    expect(jsonDecode(b.companionsJson), ['Elif']);
    expect(b.place, 'Balkonda');

    // Anılar listesi ve ayrıntı.
    await tester.tap(tab('Anılar').last);
    await settle(tester);
    expect(find.textContaining('Elif ile · Balkonda'), findsOneWidget);
    await tester.tap(find.textContaining('Elif ile · Balkonda'));
    await settle(tester);
    await reveal(find.text('Kiminle'));
    expect(find.text('Elif'), findsOneWidget);
    expect(find.text('Balkonda'), findsOneWidget);

    // Sonraki anıda ad öneri olarak gelir, seçili değildir.
    await tester.binding.handlePopRoute();
    await settle(tester, 30);
    await openNewTasting();
    await reveal(find.widgetWithText(FilterChip, 'Elif'));
    final chip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Elif'),
    );
    expect(chip.selected, isFalse);
  });

  testWidgets('anıdaki adlar ve yer paylaşıma girmez (KB-032, '
      'KHV-FR-SOC-010)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    final v60 = bundle.recipes.firstWhere((r) => r.id == 'sys-v60');
    await env.db.insertBrew(
      BrewsCompanion.insert(
        id: 'a1',
        brewedAt: DateTime(2026, 11, 27),
        recipeId: v60.id,
        lineageId: v60.id,
        methodId: 'v60',
        recipeJson: jsonEncode(v60.toJson()),
        score: const Value(5),
        companionsJson: const Value('["Elif","Can"]'),
        place: const Value('Balkonda'),
      ),
    );
    await tester.tap(tab('Anılar').last);
    await settle(tester);
    await tester.tap(find.textContaining('Elif, Can ile'));
    await settle(tester);
    await tester.tap(find.byTooltip('Paylaş'));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byType(ShareCard),
        matching: find.textContaining('Elif'),
      ),
      findsNothing,
      reason: 'kartta yok',
    );
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Paylaş'));
      for (var i = 0; i < 50 && env.sharer.files.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await settle(tester);
    final (_, _, text) = env.sharer.files.single;
    final payload = text!.split('/r/').last;
    final shared =
        text + utf8.decode(base64Url.decode(base64Url.normalize(payload)));
    for (final secret in ['Elif', 'Can', 'Balkonda']) {
      expect(shared, isNot(contains(secret)), reason: secret);
    }
  });

  testWidgets('kalabalıkta araç sınırı aşılırsa aralık uyarısı gösterilir, '
      'engellenmez (KB-032, KHV-HMI-012)', (tester) async {
    // Büyük fincan: 4 × 400 ml su V60 doz sınırını (80 g) aşar.
    await setUpEnv(tester, settings: v60User.copyWith(cupMl: 400));
    // Dar telefonda da üç seçenek ekranda (kaydırmadan) görünür.
    final crowd = choice('Kalabalık');
    expect(
      tester.getRect(crowd).right,
      lessThanOrEqualTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
      ),
    );
    await stepTo(tester, crowd);
    await tester.tap(crowd);
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('V60 başlangıç'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapRecipe(tester, 'V60 başlangıç');
    await settle(tester);
    await stepTo(tester, find.text('1600 g'));
    expect(find.text('1600 g'), findsWidgets);
    await stepTo(
      tester,
      find.text('Bu miktar yöntem için alışılmışın dışında.'),
    );
    expect(
      find.text('Bu miktar yöntem için alışılmışın dışında.'),
      findsWidgets,
    );
    expect(find.text('Rehberle demle'), findsOneWidget, reason: 'engel yok');
  });

  testWidgets('listede olmayan yer yazılabilir (KB-032)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    await tester.tap(tab('Anılar').last);
    await settle(tester);
    await tester.tap(find.text('Elle kaydet'));
    await settle(tester);
    await tester.tap(find.text('Kaydet ve tadı değerlendir'));
    await settle(tester);
    Future<void> reveal(Finder f) async {
      if (f.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          f,
          200,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(f);
      await settle(tester);
    }

    await reveal(find.text('Başka yer'));
    await tester.tap(find.text('Başka yer'));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Yer'), 'Bahçede');
    await tester.tap(find.widgetWithText(FilledButton, 'Ekle'));
    await settle(tester);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Bahçede'),
    );
    expect(chip.selected, isTrue);
    await reveal(find.text('Öneriyi göster'));
    await tester.tap(find.text('Öneriyi göster'));
    await settle(tester);
    await reveal(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await settle(tester, 10);
    final b = (await tester.runAsync(() => env.db.watchBrews().first))!.single;
    expect(b.place, 'Bahçede');
  });

  testWidgets('ana ekranda son iki anı görünür, anısız kayıt görünmez; '
      'dokununca anı açılır (KB-032)', (tester) async {
    final env = await setUpEnv(tester, settings: v60User);
    final v60 = bundle.recipes.firstWhere((r) => r.id == 'sys-v60');
    Future<void> add(String id, int day, {String? who, String? place}) =>
        env.db.insertBrew(
          BrewsCompanion.insert(
            id: id,
            brewedAt: DateTime(2026, 11, day),
            recipeId: v60.id,
            lineageId: v60.id,
            methodId: 'v60',
            recipeJson: jsonEncode(v60.toJson()),
            companionsJson: Value(who == null ? '[]' : '["$who"]'),
            place: Value(place),
          ),
        );
    await add('m1', 20, who: 'Ayşe');
    await add('m2', 24, place: 'Ofiste');
    await add('m3', 26, who: 'Can', place: 'Balkonda');
    await add('n1', 27); // anısız, en yeni
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Ofiste'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Son anılar'), findsOneWidget);
    expect(find.text('Can ile · Balkonda'), findsOneWidget);
    expect(find.text('Ofiste'), findsOneWidget);
    expect(find.text('Ayşe ile'), findsNothing, reason: 'yalnız son iki');
    await tester.tap(find.text('Can ile · Balkonda'));
    await settle(tester);
    expect(find.text('Kiminle'), findsWidgets);
    expect(find.text('Can'), findsOneWidget);
  });
}
