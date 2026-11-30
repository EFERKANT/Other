import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:kahve_core/kahve_core.dart';
import 'package:test/test.dart';

final t0 = DateTime.utc(2026, 12, 1, 9);

const v60 = BrewSummary(
  method: BrewMethod.v60,
  coffeeG: 15,
  waterG: 250,
  grind: 'Orta-ince',
);

InMemoryFeedRepository repo({DateTime Function()? clock, int threshold = 3}) {
  var n = 0;
  return InMemoryFeedRepository(
    clock: clock ?? () => t0,
    newId: () => 'id${n++}',
    reportThreshold: threshold,
  );
}

Report report(String by, ReportTarget t, String id) => Report(
  id: 'r-$by-$id',
  reporterId: by,
  target: t,
  targetId: id,
  reason: ReportReason.inappropriate,
  at: t0,
);

void main() {
  group('paylaşım kuralları', () {
    test('boş paylaşım, 4\'ten fazla fotoğraf ve 1000 karakteri aşan metin '
        'gönderilmez (KHV-FR-FED-002, FED-003, FED-004)', () {
      expect(validatePost(const PostDraft(text: '  ')), [PostRejection.empty]);
      expect(validatePost(const PostDraft(photos: ['a'])), isEmpty);
      expect(validatePost(const PostDraft(text: 'Güzel bir V60')), isEmpty);
      expect(
        validatePost(const PostDraft(photos: ['1', '2', '3', '4'])),
        isEmpty,
      );
      expect(validatePost(const PostDraft(photos: ['1', '2', '3', '4', '5'])), [
        PostRejection.tooManyPhotos,
      ]);
      expect(validatePost(PostDraft(text: 'ş' * 1000)), isEmpty);
      expect(validatePost(PostDraft(text: 'ş' * 1001)), [
        PostRejection.textTooLong,
      ]);
    });

    test('metinde bağlantı, telefon veya e-posta olan paylaşım ve yorum '
        'gönderilmez (KHV-FR-FED-012, FED-026, FED-048 - FED-051)', () {
      expect(validatePost(const PostDraft(text: 'bkz. www.ornek.com')), [
        PostRejection.url,
      ]);
      expect(validatePost(const PostDraft(text: 'Ara: 0532 123 45 67')), [
        PostRejection.phone,
      ]);
      expect(validatePost(const PostDraft(text: 'yaz: a@b.com')), [
        PostRejection.email,
      ]);
      expect(validateComment('www.ornek.com'), [PostRejection.url]);
      expect(validateComment('Ara: 0532 123 45 67'), [PostRejection.phone]);
      expect(validateComment('yaz: a@b.com'), [PostRejection.email]);
      expect(validateComment('Çok güzel olmuş'), isEmpty);
    });

    test('yorum en fazla 500 karakter, boş yorum yok (KHV-FR-FED-025)', () {
      expect(validateComment('a' * 500), isEmpty);
      expect(validateComment('a' * 501), [PostRejection.textTooLong]);
      expect(validateComment(' '), [PostRejection.empty]);
    });
  });

  group('otomatik denetim ve yayın', () {
    test('yüzlü fotoğraf yayımlanmaz (KHV-FR-FED-010)', () async {
      final r = await repo().publish(
        authorId: 'u1',
        nickname: 'Demci',
        draft: const PostDraft(photos: ['p1']),
        photoLabels: const [PhotoLabels(faces: 1)],
      );
      expect(r.post, isNull);
      expect(r.reasons, [PostRejection.face]);
    });

    test('yetişkin veya şiddet içerikli fotoğraf yayımlanmaz '
        '(KHV-FR-FED-011, FED-052)', () {
      const d = PostDraft(photos: ['p1']);
      expect(autoModerate(d, const [PhotoLabels(adult: 0.9)]), [
        PostRejection.unsafeImage,
      ]);
      expect(autoModerate(d, const [PhotoLabels(violence: 0.7)]), [
        PostRejection.unsafeImage,
      ]);
      expect(autoModerate(d, const [PhotoLabels(adult: 0.69)]), isEmpty);
    });

    test('denetimden geçen paylaşım onay beklemeden akışta; geçemeyenin '
        'nedeni sahibine döner (KHV-FR-FED-001, FED-013, FED-014, '
        'KHV-FR-SOC-011.1, SOC-011.3)', () async {
      final f = repo();
      final ok = await f.publish(
        authorId: 'u1',
        nickname: 'Demci',
        draft: const PostDraft(text: 'Sabah V60', brew: v60),
      );
      expect(ok.post!.status, PostStatus.published);
      expect((await f.feed(const FeedQuery())).posts.single.brew, v60);
      final bad = await f.publish(
        authorId: 'u1',
        nickname: 'Demci',
        draft: const PostDraft(text: 'www.x.com'),
      );
      expect(bad.reasons, [PostRejection.url]);
      expect((await f.feed(const FeedQuery())).posts, hasLength(1));
    });

    test('paylaşımda demleme özeti, kahvenin adı ve takma ad saklanır '
        '(KHV-FR-FED-005, FED-006, FED-007, FED-038)', () async {
      final r = await repo().publish(
        authorId: 'u1',
        nickname: 'Demci',
        draft: const PostDraft(
          photos: ['p'],
          brew: v60,
          coffeeName: 'Etiyopya Guji',
        ),
      );
      final p = Post.fromJson(r.post!.toJson());
      expect(p.brew, v60);
      expect(p.coffeeName, 'Etiyopya Guji');
      expect(p.authorNickname, 'Demci');
    });
  });

  group('akış', () {
    Future<InMemoryFeedRepository> seeded(int count) async {
      var now = t0;
      final f = repo(clock: () => now);
      for (var i = 0; i < count; i++) {
        now = t0.add(Duration(minutes: i));
        await f.publish(
          authorId: 'u${i % 5}',
          nickname: 'n',
          draft: PostDraft(text: 'p$i', brew: i.isEven ? v60 : null),
        );
      }
      return f;
    }

    test('yeniden eskiye, sayfa başına 20, imleçle devam; hesapsız okunur '
        '(KHV-FR-FED-015, FED-016, FED-018)', () async {
      final f = await seeded(45);
      final p1 = await f.feed(const FeedQuery());
      expect(p1.posts, hasLength(20));
      expect(p1.posts.first.text, 'p44');
      expect(
        p1.posts.map((p) => p.publishedAt).toList(),
        orderedEquals(
          p1.posts.map((p) => p.publishedAt).toList()
            ..sort((a, b) => b.compareTo(a)),
        ),
      );
      final p2 = await f.feed(FeedQuery(after: p1.next));
      final p3 = await f.feed(FeedQuery(after: p2.next));
      expect(p2.posts.first.text, 'p24');
      expect(p3.posts, hasLength(5));
      expect(p3.next, isNull);
      expect(
        {...p1.posts, ...p2.posts, ...p3.posts}.map((p) => p.id).toSet(),
        hasLength(45),
        reason: 'tekrar veya atlama yok',
      );
      expect((await f.feed(const FeedQuery(limit: 100))).posts, hasLength(20));
    });

    test('yönteme göre süzülür; engellenenin paylaşımı görünmez; takip '
        'görünümü yalnız takip edilenleri gösterir (KHV-FR-FED-017, '
        'FED-019, FED-039, FED-040, FED-041)', () async {
      final f = await seeded(6);
      final v = await f.feed(const FeedQuery(method: BrewMethod.v60));
      expect(v.posts.every((p) => p.brew?.method == BrewMethod.v60), isTrue);
      expect(v.posts, hasLength(3));
      await f.setBlocked('me', 'u0', on: true);
      final b = await f.feed(const FeedQuery(), viewerId: 'me');
      expect(b.posts.any((p) => p.authorId == 'u0'), isFalse);
      await f.setFollowing('me', 'u1', on: true);
      final fol = await f.feed(
        const FeedQuery(view: FeedView.following),
        viewerId: 'me',
      );
      expect(fol.posts.map((p) => p.authorId).toSet(), {'u1'});
      await f.setFollowing('me', 'u1', on: false);
      expect(
        (await f.feed(
          const FeedQuery(view: FeedView.following),
          viewerId: 'me',
        )).posts,
        isEmpty,
      );
    });

    test('çevrimdışı önbelleğe en yeni 20 paylaşım seçilir (KB-044)', () async {
      final f = await seeded(30);
      final all = [
        ...(await f.feed(const FeedQuery())).posts,
        ...(await f.feed(
          FeedQuery(after: (await f.feed(const FeedQuery())).next),
        )).posts,
      ];
      final cache = offlineFeedCache(all.reversed);
      expect(cache, hasLength(20));
      expect(cache.first.text, 'p29');
    });
  });

  group('beğeni ve yorum', () {
    test('beğeni kullanıcı başına bir kez sayılır, geri alınır, sayı '
        'güncellenir (KHV-FR-FED-020, FED-021, FED-022, FED-023)', () async {
      final f = repo();
      final id = (await f.publish(
        authorId: 'u1',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      expect(await f.toggleLike(id, 'a'), 1);
      expect(await f.toggleLike(id, 'b'), 2);
      expect(
        await f.toggleLike(id, 'a'),
        1,
        reason: 'ikinci dokunuş geri alır',
      );
      expect((await f.feed(const FeedQuery())).posts.single.likeCount, 1);
    });

    test('yorumlar eskiden yeniye; yazarı ve paylaşım sahibi siler, başkası '
        'silemez (KHV-FR-FED-024, FED-027, FED-028, FED-029)', () async {
      var now = t0;
      final f = repo(clock: () => now);
      final id = (await f.publish(
        authorId: 'owner',
        nickname: 'o',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      final c1 = await f.addComment(
        postId: id,
        authorId: 'a',
        nickname: 'A',
        text: 'ilk',
      );
      now = t0.add(const Duration(minutes: 5));
      final c2 = await f.addComment(
        postId: id,
        authorId: 'b',
        nickname: 'B',
        text: 'ikinci',
      );
      expect((await f.comments(id)).map((c) => c.text), ['ilk', 'ikinci']);
      expect(
        () => f.deleteComment(c1.id, 'b'),
        throwsA(isA<CommunityRuleException>()),
      );
      await f.deleteComment(c1.id, 'a');
      await f.deleteComment(c2.id, 'owner');
      expect(await f.comments(id), isEmpty);
    });

    test('paylaşımı yalnız sahibi siler; silinen akıştan ve yorumlarıyla '
        'kalkar (KHV-FR-FED-030)', () async {
      final f = repo();
      final id = (await f.publish(
        authorId: 'owner',
        nickname: 'o',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      await f.addComment(postId: id, authorId: 'a', nickname: 'A', text: 'y');
      expect(
        () => f.deletePost(id, 'a'),
        throwsA(isA<CommunityRuleException>()),
      );
      await f.deletePost(id, 'owner');
      expect((await f.feed(const FeedQuery())).posts, isEmpty);
      expect(await f.comments(id), isEmpty);
    });
  });

  group('şikayet ve moderasyon', () {
    test('farklı 3 kullanıcının şikayeti paylaşımı kaldırıp kuyruğa alır; '
        'aynı kişinin tekrarı sayılmaz; moderatör geri yayımlar '
        '(KHV-FR-FED-032, FED-034, FED-036, FED-037)', () async {
      final f = repo();
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      await f.report(report('a', ReportTarget.post, id));
      await f.report(report('a', ReportTarget.post, id));
      await f.report(report('b', ReportTarget.post, id));
      expect((await f.feed(const FeedQuery())).posts, hasLength(1));
      await f.report(report('c', ReportTarget.post, id));
      expect((await f.feed(const FeedQuery())).posts, isEmpty);
      expect(f.reviewQueue.single.id, id);
      await f.restore(ReportTarget.post, id);
      expect((await f.feed(const FeedQuery())).posts, hasLength(1));
      expect(f.reviewQueue, isEmpty);
    });

    test('yorum şikayeti eşikte yorumu gizler; eşik yapılandırılabilir '
        '(KHV-FR-FED-033, FED-035)', () async {
      final f = repo(threshold: 2);
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      final c = await f.addComment(
        postId: id,
        authorId: 'k',
        nickname: 'K',
        text: 'y',
      );
      await f.report(report('a', ReportTarget.comment, c.id));
      expect(await f.comments(id), hasLength(1));
      await f.report(report('b', ReportTarget.comment, c.id));
      expect(await f.comments(id), isEmpty);
      expect(f.hiddenComments.single.id, c.id);
    });
  });

  group('hız sınırı', () {
    test('24 saatte en fazla 10 paylaşım (KHV-FR-FED-045)', () async {
      var now = t0;
      final f = repo(clock: () => now);
      for (var i = 0; i < 10; i++) {
        now = t0.add(Duration(hours: i));
        expect(
          (await f.publish(
            authorId: 'u',
            nickname: 'n',
            draft: PostDraft(text: '$i'),
          )).post,
          isNotNull,
        );
      }
      now = t0.add(const Duration(hours: 23));
      expect(
        (await f.publish(
          authorId: 'u',
          nickname: 'n',
          draft: const PostDraft(text: 'x'),
        )).reasons,
        [PostRejection.rateLimited],
      );
      now = t0.add(const Duration(hours: 24, minutes: 1));
      expect(
        (await f.publish(
          authorId: 'u',
          nickname: 'n',
          draft: const PostDraft(text: 'y'),
        )).post,
        isNotNull,
      );
    });

    test('dakikada en fazla 5 yorum (KHV-FR-FED-046)', () async {
      final f = repo();
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      for (var i = 0; i < 5; i++) {
        await f.addComment(
          postId: id,
          authorId: 'k',
          nickname: 'K',
          text: '$i',
        );
      }
      expect(
        () => f.addComment(postId: id, authorId: 'k', nickname: 'K', text: 'x'),
        throwsA(isA<CommunityRuleException>()),
      );
    });
  });

  group('taşınabilirlik', () {
    test('kimlik UUID v4; çakışmaz (KHV-NFR-049)', () {
      final r = Random(1);
      final ids = {for (var i = 0; i < 1000; i++) newCommunityId(r)};
      expect(ids, hasLength(1000));
      expect(
        ids.every(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
            r'[0-9a-f]{12}$',
          ).hasMatch,
        ),
        isTrue,
      );
    });

    test('zamanlar UTC ISO-8601; kayıt satır başına JSON dışa aktarılır, '
        'geri okunur (KHV-NFR-050, NFR-052)', () async {
      final f = repo(clock: () => DateTime(2026, 12, 1, 12));
      final p = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x', brew: v60),
      )).post!;
      await f.addComment(postId: p.id, authorId: 'k', nickname: 'K', text: 'y');
      expect(p.publishedAt.isUtc, isTrue);
      expect(p.toJson()['publishedAt'], endsWith('Z'));
      final out = StringBuffer();
      await f.exportJsonLines(out);
      final lines = const LineSplitter().convert(out.toString());
      expect(lines, hasLength(2));
      final row = (jsonDecode(lines.first) as Map).cast<String, Object?>();
      expect(row['kind'], 'post');
      expect(row['schema'], communitySchemaVersion);
      expect(Post.fromJson(row).brew, v60);
    });

    test('kurallar kahve_core\'da; sunucunun da geçeceği ortak test '
        'vektörleri (KHV-NFR-053)', () {
      final v = (jsonDecode(
        File('test/vectors/community_rules.json').readAsStringSync(),
      ) as Map).cast<String, Object?>();
      for (final c
          in (v['validatePost']! as List).cast<Map<String, Object?>>()) {
        expect(
          validatePost(
            PostDraft(
              text: c['text'] as String? ?? '',
              photos: [
                for (var i = 0; i < (c['photos'] as int? ?? 0); i++) '$i',
              ],
            ),
          ).map((e) => e.name).toList(),
          c['expect'],
          reason: c['name'] as String,
        );
      }
      for (final c
          in (v['reportThreshold']! as List).cast<Map<String, Object?>>()) {
        final reports = [
          for (final by in (c['reporters']! as List).cast<String>())
            report(by, ReportTarget.post, 'p'),
        ];
        expect(
          reachedReportThreshold(reports, ReportTarget.post, 'p'),
          c['expect'],
          reason: c['name'] as String,
        );
      }
    });
  });

  group('etkinlik keşfi ve bildirimi', () {
    CommunityEvent ev(
      String id, {
      String province = 'İzmir',
      int dayOffset = 3,
      EventType type = EventType.workshop,
      bool cancelled = false,
    }) => CommunityEvent(
      id: id,
      organizerId: 'org',
      title: id,
      type: type,
      startsAt: t0.add(Duration(days: dayOffset)),
      duration: const Duration(hours: 2),
      province: province,
      district: 'Bornova',
      venue: VenueType.public,
      capacity: 5,
      address: 'Gizli Sk. 1',
      cancelled: cancelled,
    );

    test('yeni etkinlik bildirimi varsayılan kapalı; eski tercihlerde de '
        'açılmaz (KHV-FR-EVT-015)', () {
      expect(const EventAlertPrefs().enabled, isFalse);
      expect(
        const NotificationPrefs().enabled,
        isNot(contains(NotificationType.newEvent)),
      );
      expect(
        NotificationPrefs.fromJson(const {}).enabled,
        isNot(contains(NotificationType.newEvent)),
      );
      // Eski (5 türlü) kayıtta yeni etkinlik kapalı kalır.
      expect(
        NotificationPrefs.fromJson(const {
          'enabled': ['brewStep'],
        }).enabled,
        isNot(contains(NotificationType.newEvent)),
      );
    });

    test('eski kayıtlı kullanıcıda yorum bildirimi ve etkinlik hatırlatması '
        'varsayılanından açılır; kapatılan tür kapalı kalır (KHV-FR-FED-043, '
        'FED-044, KHV-FR-EVT-025)', () {
      final legacy = NotificationPrefs.fromJson(const {
        'enabled': ['brewStep', 'longBrewDone', 'lowStock', 'freshness'],
      });
      expect(legacy.enabled, contains(NotificationType.postComment));
      expect(legacy.enabled, contains(NotificationType.eventReminder));
      expect(legacy.enabled, isNot(contains(NotificationType.maintenance)));
      final off = const NotificationPrefs().copyWith(
        enabled: {NotificationType.brewStep},
      );
      expect(NotificationPrefs.fromJson(off.toJson()).enabled, {
        NotificationType.brewStep,
      }, reason: 'yeni kayıtta kapatılan yorum bildirimi kapalı kalır');
    });

    test('sessiz saat yerel saate göre: UTC zaman yerele çevrilir '
        '(KHV-FR-EVT-018, KHV-NFR-050)', () {
      final prefs = const NotificationPrefs().copyWith(
        enabled: {NotificationType.newEvent},
      );
      final localNight = DateTime(2026, 12, 1, 23);
      expect(
        scheduleNewEventAlert(localNight.toUtc(), prefs),
        DateTime(2026, 12, 2, 8),
      );
      final localMorning = DateTime(2026, 12, 1, 9);
      expect(scheduleNewEventAlert(localMorning.toUtc(), prefs), localMorning);
    });

    test('profil ilinde, açmış ve türü seçmiş kullanıcıya gider; '
        'düzenleyen ve engelleşenler hariç (KHV-FR-EVT-014, EVT-016, '
        'EVT-017, KHV-FR-EVT-008.5)', () {
      const on = EventAlertPrefs(enabled: true);
      final got = newEventRecipients(
        ev('e', type: EventType.tasting),
        const [
          AlertSubscriber(userId: 'a', province: 'İzmir', prefs: on),
          AlertSubscriber(userId: 'b', province: 'Ankara', prefs: on),
          AlertSubscriber(
            userId: 'c',
            province: 'İzmir',
            prefs: EventAlertPrefs(),
          ),
          AlertSubscriber(
            userId: 'd',
            province: 'İzmir',
            prefs: EventAlertPrefs(enabled: true, types: {EventType.workshop}),
          ),
          AlertSubscriber(userId: 'org', province: 'İzmir', prefs: on),
          AlertSubscriber(
            userId: 'e',
            province: 'İzmir',
            prefs: on,
            blocked: {'org'},
          ),
          AlertSubscriber(userId: 'f', province: 'İzmir', prefs: on),
        ],
        blockedByOrganizer: {'f'},
      );
      expect(got, {'a'});
    });

    test('yeni etkinlik bildirimi sessiz saate ertelenir ve günlük sınıra '
        'sayılır (KHV-FR-EVT-018, EVT-019)', () {
      final prefs = const NotificationPrefs().copyWith(
        enabled: {NotificationType.newEvent},
      );
      final night = DateTime(2026, 12, 1, 23);
      expect(scheduleNewEventAlert(night, prefs), DateTime(2026, 12, 2, 8));
      final noon = DateTime(2026, 12, 1, 12);
      expect(
        scheduleNewEventAlert(
          noon,
          prefs,
          sentOn: [DateTime(2026, 12, 1, 9), DateTime(2026, 12, 1, 10)],
        ),
        isNull,
      );
      expect(scheduleNewEventAlert(noon, const NotificationPrefs()), isNull);
    });

    test('liste: profil ili önce, il ve tarih süzgeci, geçmiş yok '
        '(KHV-FR-EVT-020, EVT-021, EVT-022, EVT-026)', () {
      final all = [
        ev('ankara1', province: 'Ankara', dayOffset: 1),
        ev('izmir2', dayOffset: 5),
        ev('izmir1', dayOffset: 2),
        ev('gecmis', dayOffset: -2),
      ];
      final l = listEvents(all, now: t0, profileProvince: 'İzmir');
      expect(l.map((e) => e.id), ['izmir1', 'izmir2', 'ankara1']);
      expect(
        listEvents(
          all,
          now: t0,
          filter: const EventFilter(province: 'Ankara'),
        ).map((e) => e.id),
        ['ankara1'],
      );
      expect(
        listEvents(
          all,
          now: t0,
          filter: EventFilter(to: t0.add(const Duration(days: 2))),
        ).map((e) => e.id),
        ['ankara1', 'izmir1'],
        reason: 'bitiş tarihi dahil',
      );
      expect(
        listEvents(
          all,
          now: t0,
          filter: EventFilter(
            from: t0.add(const Duration(days: 2)),
            to: t0.add(const Duration(days: 4)),
          ),
        ).map((e) => e.id),
        ['izmir1'],
      );
    });

    test('onaylı katılımcıya 24 saat önce hatırlatma; iptalde ve geç '
        'kalınca yok (KHV-FR-EVT-025)', () {
      expect(
        eventReminderAt(ev('e', dayOffset: 3), t0),
        t0.add(const Duration(days: 2)),
      );
      expect(
        eventReminderAt(ev('e', dayOffset: 3, cancelled: true), t0),
        isNull,
      );
      expect(
        eventReminderAt(
          ev('e', dayOffset: 1),
          t0.add(const Duration(hours: 1)),
        ),
        isNull,
      );
    });
  });

  group('kalite denetimi bulguları (KB-044)', () {
    test('engelleyen düzenleyenin etkinliği engellenenin listesinde yok '
        '(KHV-FR-EVT-008.5)', () {
      final e = CommunityEvent(
        id: 'e',
        organizerId: 'org',
        title: 'e',
        type: EventType.tasting,
        startsAt: t0.add(const Duration(days: 1)),
        duration: const Duration(hours: 1),
        province: 'İzmir',
        district: 'Konak',
        venue: VenueType.public,
        capacity: 3,
        address: 'x',
      );
      expect(listEvents([e], now: t0), hasLength(1));
      expect(listEvents([e], now: t0, blockedViewerBy: {'org'}), isEmpty);
    });

    test('silinen paylaşımdan yalnız kimlik kalır; beğeni ve yorum '
        'eklenemez; dışa aktarımda içerik yok (KHV-FR-FED-030, FED-058, '
        'FED-059)', () async {
      final f = repo();
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'gizli metin', photos: ['p.jpg']),
      )).post!.id;
      await f.toggleLike(id, 'a');
      await f.deletePost(id, 'u');
      expect(
        () => f.toggleLike(id, 'b'),
        throwsA(isA<CommunityRuleException>()),
      );
      expect(
        () => f.addComment(postId: id, authorId: 'b', nickname: 'B', text: 'y'),
        throwsA(isA<CommunityRuleException>()),
      );
      final out = StringBuffer();
      await f.exportJsonLines(out);
      expect(out.toString(), isNot(contains('gizli metin')));
      expect(out.toString(), isNot(contains('p.jpg')));
      expect(out.toString(), isNot(contains('"kind":"like"')));
    });

    test('içerik sahibinin kendi şikayeti eşiğe sayılmaz; varsayılan eşik 3 '
        '(KHV-FR-FED-054, FED-055, FED-056)', () async {
      final f = InMemoryFeedRepository(clock: () => t0);
      expect(f.reportThreshold, 3);
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      for (final by in ['u', 'a', 'b']) {
        await f.report(report(by, ReportTarget.post, id));
      }
      expect(f.reviewQueue, isEmpty);
      await f.report(report('c', ReportTarget.post, id));
      expect(f.reviewQueue.single.id, id);
    });

    test('gizlenen yorum sayaçtan düşer, geri yayımlanınca döner '
        '(KHV-FR-FED-035, FED-037)', () async {
      final f = repo(threshold: 1);
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      final c = await f.addComment(
        postId: id,
        authorId: 'k',
        nickname: 'K',
        text: 'y',
      );
      Future<int> count() async =>
          (await f.feed(const FeedQuery())).posts.single.commentCount;
      expect(await count(), 1);
      await f.report(report('a', ReportTarget.comment, c.id));
      expect(await count(), 0);
      await f.restore(ReportTarget.comment, c.id);
      expect(await count(), 1);
      expect(await f.comments(id), hasLength(1));
    });

    test('dışa aktarım beğeni, takip, engel ve şikayeti de taşır '
        '(KHV-NFR-052)', () async {
      final f = repo();
      final id = (await f.publish(
        authorId: 'u',
        nickname: 'n',
        draft: const PostDraft(text: 'x'),
      )).post!.id;
      await f.toggleLike(id, 'a');
      await f.setFollowing('a', 'u', on: true);
      await f.setBlocked('a', 'z', on: true);
      await f.report(report('b', ReportTarget.post, id));
      final out = StringBuffer();
      await f.exportJsonLines(out);
      final kinds = [
        for (final l in const LineSplitter().convert(out.toString()))
          (jsonDecode(l) as Map)['kind'],
      ];
      expect(kinds.toSet(), {'post', 'like', 'follow', 'block', 'report'});
    });

    test('tanınmayan durum yayında sayılmaz; soneksiz zaman UTC okunur '
        '(KHV-NFR-050, KHV-FR-FED-036)', () {
      final p = Post.fromJson(const {
        'id': 'p',
        'authorId': 'u',
        'authorNickname': 'n',
        'publishedAt': '2026-12-01T09:00:00',
        'status': 'removedByModerator',
      });
      expect(p.status, isNot(PostStatus.published));
      expect(p.publishedAt, DateTime.utc(2026, 12, 1, 9));
      expect(queryFeed([p], const FeedQuery()).posts, isEmpty);
    });

    test('uzunluk kırpılmış metne ve görünen karaktere göre: sondaki boşluk '
        've birleşik emoji tek sayılır (KHV-FR-FED-004, FED-025)', () {
      expect(validatePost(PostDraft(text: '${'a' * 1000}\n')), isEmpty);
      expect(validateComment('${'a' * 500} '), isEmpty);
      expect(validateComment('👨‍👩‍👧‍👦' * 200), isEmpty);
      expect(validateComment('👨‍👩‍👧‍👦' * 501), [PostRejection.textTooLong]);
    });

    test('çevrimdışı önbellek silinmiş ve engellenen paylaşımı tutmaz '
        '(KB-044)', () {
      Post p(String id, String a, PostStatus s, int m) => Post(
        id: id,
        authorId: a,
        authorNickname: 'n',
        publishedAt: t0.add(Duration(minutes: m)),
        status: s,
      );
      final cache = offlineFeedCache(
        [
          p('ok', 'u', PostStatus.published, 1),
          p('sil', 'u', PostStatus.deleted, 2),
          p('eng', 'z', PostStatus.published, 3),
        ],
        blocked: {'z'},
      );
      expect(cache.map((x) => x.id), ['ok']);
    });

    test('hız sınırı pencere sınırında: 24. saatin tam anında yeni paylaşım '
        'kabul edilir; dakika geçince yorum yeniden açılır (KHV-FR-FED-045, '
        'FED-046)', () {
      final ten = [for (var i = 0; i < 10; i++) t0];
      expect(FeedLimits.postsPerDay.allows(ten, t0), isFalse);
      expect(
        FeedLimits.postsPerDay.allows(
          ten,
          t0.add(const Duration(hours: 23, minutes: 59)),
        ),
        isFalse,
      );
      expect(
        FeedLimits.postsPerDay.allows(ten, t0.add(const Duration(hours: 24))),
        isTrue,
      );
      final five = [for (var i = 0; i < 5; i++) t0];
      expect(FeedLimits.commentsPerMinute.allows(five, t0), isFalse);
      expect(
        FeedLimits.commentsPerMinute.allows(
          five,
          t0.add(const Duration(minutes: 1)),
        ),
        isTrue,
      );
    });

    test('iptal edilen etkinlik listede iptal bilgisiyle kalır '
        '(KHV-FR-EVT-027)', () {
      final e = CommunityEvent(
        id: 'e',
        organizerId: 'org',
        title: 'e',
        type: EventType.tasting,
        startsAt: t0.add(const Duration(days: 1)),
        duration: const Duration(hours: 1),
        province: 'İzmir',
        district: 'Konak',
        venue: VenueType.public,
        capacity: 3,
        address: 'x',
        cancelled: true,
      );
      expect(listEvents([e], now: t0).single.cancelled, isTrue);
    });

    test('etkinlik bildirim tercihi JSON gidiş-dönüş (KHV-FR-EVT-014, '
        'EVT-017)', () {
      const p = EventAlertPrefs(enabled: true, types: {EventType.tasting});
      final back = EventAlertPrefs.fromJson(p.toJson());
      expect(back.enabled, isTrue);
      expect(back.types, {EventType.tasting});
      expect(back.wants(EventType.tasting), isTrue);
      expect(back.wants(EventType.workshop), isFalse);
    });
  });
}
