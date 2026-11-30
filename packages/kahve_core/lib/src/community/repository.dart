import 'dart:convert';

import 'package:meta/meta.dart';

import 'event.dart';
import 'feed.dart';
import 'moderation.dart';

/// Gönderimin sonucu: yayımlanan paylaşım veya ret nedenleri
/// (KHV-FR-FED-013, FED-014).
@immutable
class PublishResult {
  /// Yayımlandı.
  const PublishResult.published(Post this.post) : reasons = const [];

  /// Reddedildi.
  const PublishResult.rejected(this.reasons) : post = null;

  /// Yayımlanan paylaşım.
  final Post? post;

  /// Ret nedenleri.
  final List<PostRejection> reasons;
}

/// Akışın depo arayüzü. Uygulama sunucuya yalnız bu arayüzle erişir;
/// Firebase uyarlayıcısı `app/lib/data/remote/firebase` içindedir ve başka
/// bir sunucuya taşınırken yalnız o değişir (KHV-NFR-047, NFR-048).
abstract interface class FeedRepository {
  /// Akış sayfası (KHV-FR-FED-015 - FED-019, FED-041). [viewerId] yoksa
  /// hesapsız okuma (KHV-FR-FED-018).
  Future<FeedPage> feed(FeedQuery query, {String? viewerId});

  /// Tek paylaşım; yoksa veya yayımda değilse `null`.
  Future<Post?> post(String id);

  /// Kullanıcı bu paylaşımı beğenmiş mi.
  Future<bool> isLiked(String postId, String userId);

  /// Paylaşımı otomatik denetler; geçerse hemen yayımlar
  /// (KHV-FR-FED-001, FED-013, FED-045).
  Future<PublishResult> publish({
    required String authorId,
    required String nickname,
    required PostDraft draft,
    List<PhotoLabels> photoLabels,
  });

  /// Beğeniyi açar/kapar; yeni beğeni sayısını döndürür
  /// (KHV-FR-FED-020 - FED-023).
  Future<int> toggleLike(String postId, String userId);

  /// Görünür yorumlar, eskiden yeniye (KHV-FR-FED-027).
  Future<List<PostComment>> comments(String postId);

  /// Yorum ekler; kural ihlalinde [CommunityRuleException]
  /// (KHV-FR-FED-024 - FED-026, FED-046).
  Future<PostComment> addComment({
    required String postId,
    required String authorId,
    required String nickname,
    required String text,
  });

  /// Yorumu siler (KHV-FR-FED-028, FED-029).
  Future<void> deleteComment(String commentId, String actorId);

  /// Paylaşımı siler (KHV-FR-FED-030).
  Future<void> deletePost(String postId, String actorId);

  /// Şikayet; eşikte içerik yayımdan kalkar (KHV-FR-FED-032 - FED-036).
  Future<void> report(Report report);

  /// Moderatör kuyruktaki içeriği yeniden yayımlar (KHV-FR-FED-037).
  Future<void> restore(ReportTarget target, String targetId);

  /// Takip et / bırak (KHV-FR-FED-039, FED-040).
  Future<void> setFollowing(String userId, String targetId, {required bool on});

  /// Engelle / kaldır (KHV-FR-EVT-008.3, KHV-FR-FED-019).
  Future<void> setBlocked(String userId, String targetId, {required bool on});

  /// Tüm topluluk verisini satır başına bir JSON kaydı olarak yazar
  /// (KHV-NFR-052).
  Future<void> exportJsonLines(StringSink out);
}

/// Bellekte çalışan depo: testler, sunucusuz geliştirme ve sunucu
/// uyarlayıcısının karşılaştırma ölçütü (KHV-NFR-054).
class InMemoryFeedRepository implements FeedRepository {
  /// Bir depo oluşturur.
  InMemoryFeedRepository({
    required this.clock,
    String Function()? newId,
    this.reportThreshold = FeedLimits.defaultReportThreshold,
  }) : _newId = newId ?? newCommunityId;

  /// Duvar saati (UTC'ye çevrilir, KHV-NFR-050).
  final DateTime Function() clock;

  final String Function() _newId;

  /// Şikayet eşiği (yapılandırılabilir, KHV-FR-FED-034).
  final int reportThreshold;

  final _posts = <String, Post>{};
  final _likes = <String, Set<String>>{};
  final _comments = <String, PostComment>{};
  final _reports = <Report>[];
  final _following = <String, Set<String>>{};
  final _blocked = <String, Set<String>>{};
  final _postTimes = <String, List<DateTime>>{};
  final _commentTimes = <String, List<DateTime>>{};

  /// Moderasyon kuyruğundaki paylaşımlar (KHV-FR-FED-036).
  List<Post> get reviewQueue => [
    for (final p in _posts.values)
      if (p.status == PostStatus.underReview) p,
  ];

  /// Kuyruktaki yorumlar.
  List<PostComment> get hiddenComments => [
    for (final c in _comments.values)
      if (c.hidden) c,
  ];

  DateTime get _utcNow => clock().toUtc();

  @override
  Future<FeedPage> feed(FeedQuery query, {String? viewerId}) async => queryFeed(
    _posts.values,
    query,
    blocked: _blocked[viewerId] ?? const {},
    following: _following[viewerId] ?? const {},
  );

  @override
  Future<Post?> post(String id) async {
    final p = _posts[id];
    return p != null && p.status == PostStatus.published ? p : null;
  }

  @override
  Future<bool> isLiked(String postId, String userId) async =>
      _likes[postId]?.contains(userId) ?? false;

  @override
  Future<PublishResult> publish({
    required String authorId,
    required String nickname,
    required PostDraft draft,
    List<PhotoLabels> photoLabels = const [],
  }) async {
    final now = _utcNow;
    final history = _postTimes[authorId] ?? const [];
    final reasons = [
      ...autoModerate(draft, photoLabels),
      if (!FeedLimits.postsPerDay.allows(history, now))
        PostRejection.rateLimited,
    ];
    if (reasons.isNotEmpty) return PublishResult.rejected(reasons);
    final post = Post(
      id: _newId(),
      authorId: authorId,
      authorNickname: nickname,
      publishedAt: now,
      text: draft.text.trim(),
      photos: draft.photos,
      brew: draft.brew,
      coffeeName: draft.coffeeName,
      eventId: draft.eventId,
    );
    _posts[post.id] = post;
    (_postTimes[authorId] ??= []).add(now);
    return PublishResult.published(post);
  }

  Post _post(String id) =>
      _posts[id] ??
      (throw const CommunityRuleException('Paylaşım bulunamadı.'));

  /// Yalnız yayımdaki paylaşıma beğeni ve yorum eklenir (KHV-FR-FED-058).
  Post _live(String id) {
    final p = _post(id);
    if (p.status != PostStatus.published) {
      throw const CommunityRuleException('Paylaşım yayımda değil.');
    }
    return p;
  }

  /// Yorum sayısı görünür yorumlardan türetilir; gizlenen yorum sayılmaz.
  void _recount(String postId) {
    final p = _posts[postId];
    if (p == null) return;
    _posts[postId] = p.copyWith(
      commentCount: _comments.values
          .where((c) => c.postId == postId && !c.hidden)
          .length,
    );
  }

  @override
  Future<int> toggleLike(String postId, String userId) async {
    final p = _live(postId);
    final likers = toggledLikers(_likes[postId] ?? const {}, userId);
    _likes[postId] = likers;
    _posts[postId] = p.copyWith(likeCount: likers.length);
    return likers.length;
  }

  @override
  Future<List<PostComment>> comments(String postId) async =>
      orderComments(_comments.values.where((c) => c.postId == postId));

  @override
  Future<PostComment> addComment({
    required String postId,
    required String authorId,
    required String nickname,
    required String text,
  }) async {
    _live(postId);
    final now = _utcNow;
    final problems = validateComment(text);
    if (problems.isNotEmpty) {
      throw CommunityRuleException(problems.map((e) => e.name).join(','));
    }
    if (!FeedLimits.commentsPerMinute.allows(
      _commentTimes[authorId] ?? const [],
      now,
    )) {
      throw CommunityRuleException(PostRejection.rateLimited.name);
    }
    final c = PostComment(
      id: _newId(),
      postId: postId,
      authorId: authorId,
      authorNickname: nickname,
      text: text.trim(),
      at: now,
    );
    _comments[c.id] = c;
    (_commentTimes[authorId] ??= []).add(now);
    _recount(postId);
    return c;
  }

  @override
  Future<void> deleteComment(String commentId, String actorId) async {
    final c = _comments[commentId];
    if (c == null) return;
    final p = _post(c.postId);
    if (!canDeleteComment(c, p, actorId)) {
      throw const CommunityRuleException('Bu yorumu silemezsiniz.');
    }
    _comments.remove(commentId);
    _recount(p.id);
  }

  @override
  Future<void> deletePost(String postId, String actorId) async {
    final p = _post(postId);
    if (!canDeletePost(p, actorId)) {
      throw const CommunityRuleException('Bu paylaşımı silemezsiniz.');
    }
    // Silinen paylaşımdan yalnız kimlik kalır: metin, fotoğraf, beğeni ve
    // yorumlar silinir (KHV-FR-FED-030, FED-059, KHV-NFR-059).
    _posts[postId] = Post(
      id: p.id,
      authorId: p.authorId,
      authorNickname: '',
      publishedAt: p.publishedAt,
      status: PostStatus.deleted,
    );
    _likes.remove(postId);
    _comments.removeWhere((_, c) => c.postId == postId);
  }

  @override
  Future<void> report(Report report) async {
    _reports.add(report);
    if (!reachedReportThreshold(
      _reports,
      report.target,
      report.targetId,
      threshold: reportThreshold,
      ownerId: _ownerOf(report.target, report.targetId),
    )) {
      return;
    }
    switch (report.target) {
      case ReportTarget.post:
        final p = _posts[report.targetId];
        if (p != null && p.status == PostStatus.published) {
          _posts[p.id] = p.copyWith(status: PostStatus.underReview);
        }
      case ReportTarget.comment:
        final c = _comments[report.targetId];
        if (c != null) {
          _comments[c.id] = _withHidden(c, hidden: true);
          _recount(c.postId);
        }
      case ReportTarget.user || ReportTarget.event || ReportTarget.recipe:
        break;
    }
  }

  String? _ownerOf(ReportTarget t, String id) => switch (t) {
    ReportTarget.post => _posts[id]?.authorId,
    ReportTarget.comment => _comments[id]?.authorId,
    _ => null,
  };

  PostComment _withHidden(PostComment c, {required bool hidden}) => PostComment(
    id: c.id,
    postId: c.postId,
    authorId: c.authorId,
    authorNickname: c.authorNickname,
    text: c.text,
    at: c.at,
    hidden: hidden,
  );

  @override
  Future<void> restore(ReportTarget target, String targetId) async {
    _reports.removeWhere((r) => r.target == target && r.targetId == targetId);
    if (target == ReportTarget.post) {
      final p = _posts[targetId];
      if (p != null && p.status == PostStatus.underReview) {
        _posts[targetId] = p.copyWith(status: PostStatus.published);
      }
    } else if (target == ReportTarget.comment) {
      final c = _comments[targetId];
      if (c != null) {
        _comments[targetId] = _withHidden(c, hidden: false);
        _recount(c.postId);
      }
    }
  }

  @override
  Future<void> setFollowing(
    String userId,
    String targetId, {
    required bool on,
  }) async {
    final s = _following[userId] ??= {};
    on ? s.add(targetId) : s.remove(targetId);
  }

  @override
  Future<void> setBlocked(
    String userId,
    String targetId, {
    required bool on,
  }) async {
    final s = _blocked[userId] ??= {};
    on ? s.add(targetId) : s.remove(targetId);
  }

  @override
  Future<void> exportJsonLines(StringSink out) async {
    void line(String kind, Map<String, Object?> m) => out.writeln(
      jsonEncode({'kind': kind, 'schema': communitySchemaVersion, ...m}),
    );
    for (final p in _posts.values) {
      line('post', p.toJson());
    }
    for (final c in _comments.values) {
      line('comment', c.toJson());
    }
    for (final MapEntry(key: postId, value: users) in _likes.entries) {
      for (final u in users) {
        line('like', {'postId': postId, 'userId': u});
      }
    }
    for (final MapEntry(key: u, value: targets) in _following.entries) {
      for (final t in targets) {
        line('follow', {'userId': u, 'targetId': t});
      }
    }
    for (final MapEntry(key: u, value: targets) in _blocked.entries) {
      for (final t in targets) {
        line('block', {'userId': u, 'targetId': t});
      }
    }
    for (final r in _reports) {
      line('report', {
        'id': r.id,
        'reporterId': r.reporterId,
        'target': r.target.name,
        'targetId': r.targetId,
        'reason': r.reason.name,
        'at': r.at.toUtc().toIso8601String(),
      });
    }
  }
}
