import 'dart:math';

import 'package:characters/characters.dart';
import 'package:meta/meta.dart';

import '../model/brew_method.dart';
import 'moderation.dart';

/// Topluluk veri şemasının sürümü (KHV-NFR-051, `docs/veri/sema.md`).
const communitySchemaVersion = 1;

/// Sunucudan bağımsız kayıt kimliği: rastgele UUID v4 (KHV-NFR-049).
String newCommunityId([Random? random]) {
  final r = random ?? Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// Akış sınırları (KHV-FR-FED-003, 004, 016, 025, 045, 046).
abstract final class FeedLimits {
  /// Bir paylaşımdaki en fazla fotoğraf.
  static const maxPhotos = 4;

  /// Paylaşım metninin en fazla uzunluğu (karakter).
  static const maxPostText = 1000;

  /// Yorumun en fazla uzunluğu (karakter).
  static const maxCommentText = 500;

  /// Bir istekte yüklenen en fazla paylaşım.
  static const pageSize = 20;

  /// Fotoğrafın uzun kenarı (piksel, KHV-FR-FED-009).
  static const maxPhotoEdgePx = 1600;

  /// Varsayılan şikayet eşiği (KHV-FR-FED-034, FED-035).
  static const defaultReportThreshold = 3;

  /// 24 saatte en fazla paylaşım.
  static const postsPerDay = RateLimit(10, Duration(hours: 24));

  /// Dakikada en fazla yorum.
  static const commentsPerMinute = RateLimit(5, Duration(minutes: 1));
}

/// Kayan pencereli hız sınırı (KHV-FR-FED-045, FED-046).
@immutable
class RateLimit {
  /// Bir sınır oluşturur.
  const RateLimit(this.max, this.window);

  /// Pencere içinde en fazla işlem.
  final int max;

  /// Pencere süresi.
  final Duration window;

  /// [history] önceki işlem anları; [now] anında yeni işleme izin var mı.
  bool allows(Iterable<DateTime> history, DateTime now) =>
      history.where((t) => now.difference(t) < window).length < max;
}

/// Paylaşıma eklenen demleme özeti (KHV-FR-FED-005, FED-006).
@immutable
class BrewSummary {
  /// Bir özet oluşturur.
  const BrewSummary({
    required this.method,
    required this.coffeeG,
    required this.waterG,
    required this.grind,
    this.brewId,
  });

  /// JSON'dan okur.
  factory BrewSummary.fromJson(Map<String, Object?> j) => BrewSummary(
    method: BrewMethod.parse(j['method']! as String),
    coffeeG: (j['coffeeG']! as num).toDouble(),
    waterG: (j['waterG']! as num).toDouble(),
    grind: j['grind']! as String,
    brewId: j['brewId'] as String?,
  );

  /// Yöntem.
  final BrewMethod method;

  /// Kahve (g).
  final double coffeeG;

  /// Su (g).
  final double waterG;

  /// Öğütme.
  final String grind;

  /// Kullanıcının kendi demleme kaydı (paylaşan cihazda).
  final String? brewId;

  /// JSON'a yazar.
  Map<String, Object?> toJson() => {
    'method': method.id,
    'coffeeG': coffeeG,
    'waterG': waterG,
    'grind': grind,
    if (brewId != null) 'brewId': brewId,
  };

  @override
  bool operator ==(Object other) =>
      other is BrewSummary &&
      other.method == method &&
      other.coffeeG == coffeeG &&
      other.waterG == waterG &&
      other.grind == grind &&
      other.brewId == brewId;

  @override
  int get hashCode => Object.hash(method, coffeeG, waterG, grind, brewId);
}

/// Paylaşımın yayın durumu.
enum PostStatus {
  /// Akışta görünür.
  published,

  /// Şikayet eşiğiyle kaldırıldı, moderatörü bekliyor (KHV-FR-FED-036).
  underReview,

  /// Sahibi sildi.
  deleted,
}

/// Akıştaki bir paylaşım (KHV-FR-FED-001).
@immutable
class Post {
  /// Bir paylaşım oluşturur. [publishedAt] UTC'dir (KHV-NFR-050).
  const Post({
    required this.id,
    required this.authorId,
    required this.authorNickname,
    required this.publishedAt,
    this.text = '',
    this.photos = const [],
    this.brew,
    this.coffeeName,
    this.eventId,
    this.likeCount = 0,
    this.commentCount = 0,
    this.status = PostStatus.published,
  });

  /// JSON'dan okur.
  factory Post.fromJson(Map<String, Object?> j) => Post(
    id: j['id']! as String,
    authorId: j['authorId']! as String,
    authorNickname: j['authorNickname']! as String,
    publishedAt: parseUtc(j['publishedAt']! as String),
    text: j['text'] as String? ?? '',
    photos: [for (final p in j['photos'] as List? ?? const []) p as String],
    brew: j['brew'] is Map
        ? BrewSummary.fromJson((j['brew']! as Map).cast<String, Object?>())
        : null,
    coffeeName: j['coffeeName'] as String?,
    eventId: j['eventId'] as String?,
    likeCount: (j['likeCount'] as num?)?.toInt() ?? 0,
    commentCount: (j['commentCount'] as num?)?.toInt() ?? 0,
    // Tanınmayan durum (ör. sunucuya sonradan eklenen bir kaldırma
    // durumu) akışta gösterilmez; moderasyon atlanmaz.
    status:
        PostStatus.values.asNameMap()[j['status']] ?? PostStatus.underReview,
  );

  /// Kimlik (KHV-NFR-049).
  final String id;

  /// Yazar.
  final String authorId;

  /// Yazarın takma adı (KHV-FR-FED-038).
  final String authorNickname;

  /// Yayım anı (UTC).
  final DateTime publishedAt;

  /// Metin.
  final String text;

  /// Fotoğrafların depo yolları.
  final List<String> photos;

  /// Demleme özeti.
  final BrewSummary? brew;

  /// Kahvenin adı (KHV-FR-FED-007).
  final String? coffeeName;

  /// Paylaşılan etkinlik (KHV-FR-EVT-023).
  final String? eventId;

  /// Beğeni sayısı (KHV-FR-FED-023).
  final int likeCount;

  /// Yorum sayısı.
  final int commentCount;

  /// Yayın durumu.
  final PostStatus status;

  /// Değiştirilmiş kopya.
  Post copyWith({int? likeCount, int? commentCount, PostStatus? status}) =>
      Post(
        id: id,
        authorId: authorId,
        authorNickname: authorNickname,
        publishedAt: publishedAt,
        text: text,
        photos: photos,
        brew: brew,
        coffeeName: coffeeName,
        eventId: eventId,
        likeCount: likeCount ?? this.likeCount,
        commentCount: commentCount ?? this.commentCount,
        status: status ?? this.status,
      );

  /// JSON'a yazar; zaman UTC ISO-8601 (KHV-NFR-050, NFR-052).
  Map<String, Object?> toJson() => {
    'schema': communitySchemaVersion,
    'id': id,
    'authorId': authorId,
    'authorNickname': authorNickname,
    'publishedAt': publishedAt.toUtc().toIso8601String(),
    if (text.isNotEmpty) 'text': text,
    if (photos.isNotEmpty) 'photos': photos,
    if (brew != null) 'brew': brew!.toJson(),
    if (coffeeName != null) 'coffeeName': coffeeName,
    if (eventId != null) 'eventId': eventId,
    'likeCount': likeCount,
    'commentCount': commentCount,
    'status': status.name,
  };
}

/// Kullanıcının hazırladığı, henüz gönderilmemiş paylaşım.
@immutable
class PostDraft {
  /// Bir taslak oluşturur. [photos] yüklenmeye hazır (küçültülmüş, EXIF'i
  /// silinmiş) dosya yollarıdır.
  const PostDraft({
    this.text = '',
    this.photos = const [],
    this.brew,
    this.coffeeName,
    this.eventId,
  });

  /// Metin.
  final String text;

  /// Fotoğraflar.
  final List<String> photos;

  /// Demleme özeti.
  final BrewSummary? brew;

  /// Kahvenin adı.
  final String? coffeeName;

  /// Paylaşılan etkinlik.
  final String? eventId;
}

/// Paylaşım veya yorumun gönderilmeme ya da yayımlanmama nedeni
/// (KHV-FR-FED-014).
enum PostRejection {
  /// Ne fotoğraf ne metin var (KHV-FR-FED-002).
  empty,

  /// 4'ten fazla fotoğraf (KHV-FR-FED-003).
  tooManyPhotos,

  /// Metin sınırı aşıldı (KHV-FR-FED-004, FED-025).
  textTooLong,

  /// Metinde web adresi (KHV-FR-FED-012, FED-026).
  url,

  /// Metinde telefon numarası.
  phone,

  /// Metinde e-posta adresi.
  email,

  /// Fotoğrafta insan yüzü (KHV-FR-FED-010).
  face,

  /// Yetişkin veya şiddet içerikli fotoğraf (KHV-FR-FED-011).
  unsafeImage,

  /// Hız sınırı (KHV-FR-FED-045, FED-046).
  rateLimited,
}

/// Sonekli olmayan zamanı UTC kabul ederek okur (KHV-NFR-050).
DateTime parseUtc(String s) {
  final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(s);
  return DateTime.parse(hasZone ? s : '${s}Z').toUtc();
}

/// Kullanıcının gördüğü karakter (grafem) sayısı; birleşik emoji tek
/// sayılır.
int visibleLength(String text) => text.characters.length;

List<PostRejection> _textRules(String text, int max) => [
  if (visibleLength(text.trim()) > max) PostRejection.textTooLong,
  for (final b in detectBlockedContent(text))
    switch (b) {
      BlockedContent.url => PostRejection.url,
      BlockedContent.phone => PostRejection.phone,
      BlockedContent.email => PostRejection.email,
    },
];

/// İstemcide, gönderimden önce denetlenen kurallar (KHV-FR-FED-002 - 004,
/// FED-012). Boş liste: gönderilebilir.
List<PostRejection> validatePost(PostDraft d) => [
  if (d.photos.isEmpty && d.text.trim().isEmpty) PostRejection.empty,
  if (d.photos.length > FeedLimits.maxPhotos) PostRejection.tooManyPhotos,
  ..._textRules(d.text, FeedLimits.maxPostText),
];

/// Yorum kuralları (KHV-FR-FED-025, FED-026).
List<PostRejection> validateComment(String text) => [
  if (text.trim().isEmpty) PostRejection.empty,
  ..._textRules(text, FeedLimits.maxCommentText),
];

/// Sunucudaki görüntü sınıflandırmasının sonucu (yüz ve güvenli arama
/// olasılıkları). Sınıflandırıcıdan bağımsızdır (KHV-NFR-053).
@immutable
class PhotoLabels {
  /// Bir sonuç oluşturur. Olasılıklar 0-1 arasıdır.
  const PhotoLabels({this.faces = 0, this.adult = 0, this.violence = 0});

  /// Tespit edilen yüz sayısı.
  final int faces;

  /// Yetişkin içerik olasılığı.
  final double adult;

  /// Şiddet içerik olasılığı.
  final double violence;
}

/// Yetişkin/şiddet sınıflaması için ret eşiği ("büyük olasılıkla").
const unsafeImageThreshold = 0.7;

/// Otomatik denetimin kararı (KHV-FR-FED-010, 011, 013). Boşsa paylaşım
/// moderatör onayı beklemeden yayımlanır; değilse sahibine nedenleri
/// gösterilir (KHV-FR-FED-014).
List<PostRejection> autoModerate(PostDraft d, List<PhotoLabels> photos) => [
  ...validatePost(d),
  if (photos.any((p) => p.faces > 0)) PostRejection.face,
  if (photos.any(
    (p) =>
        p.adult >= unsafeImageThreshold || p.violence >= unsafeImageThreshold,
  ))
    PostRejection.unsafeImage,
];

/// Akıştaki yorum (KHV-FR-FED-024).
@immutable
class PostComment {
  /// Bir yorum oluşturur.
  const PostComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorNickname,
    required this.text,
    required this.at,
    this.hidden = false,
  });

  /// JSON'dan okur.
  factory PostComment.fromJson(Map<String, Object?> j) => PostComment(
    id: j['id']! as String,
    postId: j['postId']! as String,
    authorId: j['authorId']! as String,
    authorNickname: j['authorNickname']! as String,
    text: j['text']! as String,
    at: parseUtc(j['at']! as String),
    hidden: j['hidden'] as bool? ?? false,
  );

  /// Kimlik.
  final String id;

  /// Paylaşım.
  final String postId;

  /// Yazar.
  final String authorId;

  /// Yazarın takma adı.
  final String authorNickname;

  /// Metin.
  final String text;

  /// Yazılma anı (UTC).
  final DateTime at;

  /// Şikayet eşiğiyle gizlendi mi (KHV-FR-FED-035).
  final bool hidden;

  /// JSON'a yazar.
  Map<String, Object?> toJson() => {
    'schema': communitySchemaVersion,
    'id': id,
    'postId': postId,
    'authorId': authorId,
    'authorNickname': authorNickname,
    'text': text,
    'at': at.toUtc().toIso8601String(),
    if (hidden) 'hidden': true,
  };
}

/// Görünür yorumlar eskiden yeniye (KHV-FR-FED-027).
List<PostComment> orderComments(Iterable<PostComment> all) =>
    [
      for (final c in all)
        if (!c.hidden) c,
    ]..sort((a, b) {
      final t = a.at.compareTo(b.at);
      return t != 0 ? t : a.id.compareTo(b.id);
    });

/// Yorumu kim silebilir: yazarı veya paylaşımın sahibi (KHV-FR-FED-028,
/// FED-029).
bool canDeleteComment(PostComment c, Post post, String actorId) =>
    actorId == c.authorId || actorId == post.authorId;

/// Paylaşımı yalnız sahibi silebilir (KHV-FR-FED-030).
bool canDeletePost(Post p, String actorId) => actorId == p.authorId;

/// Beğeni kümesi: kullanıcı başına bir beğeni; ikinci dokunuş geri alır
/// (KHV-FR-FED-020 - FED-022).
Set<String> toggledLikers(Set<String> likers, String userId) =>
    likers.contains(userId)
    ? ({...likers}..remove(userId))
    : {...likers, userId};

/// Şikayet eşiğine ulaşıldı mı: aynı öğeyi şikayet eden farklı kullanıcı
/// sayısı; içerik sahibinin kendi şikayeti sayılmaz (KHV-FR-FED-034,
/// FED-035, FED-056).
bool reachedReportThreshold(
  Iterable<Report> reports,
  ReportTarget target,
  String targetId, {
  int threshold = FeedLimits.defaultReportThreshold,
  String? ownerId,
}) =>
    {
      for (final r in reports)
        if (r.target == target &&
            r.targetId == targetId &&
            r.reporterId != ownerId)
          r.reporterId,
    }.length >=
    threshold;

/// Akış görünümü.
enum FeedView {
  /// Herkes.
  everyone,

  /// Yalnız takip edilenler (KHV-FR-FED-041).
  following,
}

/// Akışta sayfanın kaldığı yer: son paylaşımın anı ve kimliği.
@immutable
class FeedCursor {
  /// Bir imleç oluşturur.
  const FeedCursor(this.publishedAt, this.postId);

  /// Son paylaşımın yayım anı.
  final DateTime publishedAt;

  /// Son paylaşımın kimliği (aynı andaki paylaşımları ayırır).
  final String postId;
}

/// Akış isteği (KHV-FR-FED-015 - FED-019, FED-041).
@immutable
class FeedQuery {
  /// Bir istek oluşturur.
  const FeedQuery({
    this.view = FeedView.everyone,
    this.method,
    this.after,
    this.limit = FeedLimits.pageSize,
  });

  /// Görünüm.
  final FeedView view;

  /// Yöntem süzgeci.
  final BrewMethod? method;

  /// Önceki sayfanın imleci.
  final FeedCursor? after;

  /// Sayfa boyu; en fazla [FeedLimits.pageSize].
  final int limit;
}

/// Bir akış sayfası.
@immutable
class FeedPage {
  /// Bir sayfa oluşturur.
  const FeedPage(this.posts, this.next);

  /// Paylaşımlar.
  final List<Post> posts;

  /// Sonraki sayfanın imleci; yoksa son sayfa.
  final FeedCursor? next;
}

int _newestFirst(Post a, Post b) {
  final t = b.publishedAt.compareTo(a.publishedAt);
  return t != 0 ? t : b.id.compareTo(a.id);
}

/// Akış kuralı: yayımlanmış paylaşımlar yeniden eskiye, engellenenler ve
/// süzgeç dışındakiler çıkarılır, sayfa en fazla 20 (KHV-FR-FED-015 -
/// FED-019, FED-041). Sunucu uyarlayıcısı aynı sonucu vermelidir
/// (KHV-NFR-054).
FeedPage queryFeed(
  Iterable<Post> all,
  FeedQuery q, {
  Set<String> blocked = const {},
  Set<String> following = const {},
}) {
  final limit = q.limit.clamp(1, FeedLimits.pageSize);
  final list = [
    for (final p in all)
      if (p.status == PostStatus.published &&
          !blocked.contains(p.authorId) &&
          (q.method == null || p.brew?.method == q.method) &&
          (q.view == FeedView.everyone || following.contains(p.authorId)))
        p,
  ]..sort(_newestFirst);
  final start = q.after == null
      ? 0
      : list.indexWhere(
          (p) =>
              _newestFirst(
                p,
                Post(
                  id: q.after!.postId,
                  authorId: '',
                  authorNickname: '',
                  publishedAt: q.after!.publishedAt,
                ),
              ) >
              0,
        );
  if (start < 0) return const FeedPage([], null);
  final page = list.skip(start).take(limit).toList();
  final more = start + page.length < list.length;
  return FeedPage(
    page,
    more ? FeedCursor(page.last.publishedAt, page.last.id) : null,
  );
}

/// Cihazda saklanacak son paylaşımlar: yayımda olanlar, engellenenler
/// hariç, en yeni 20 (KHV-FR-FED-047, FED-057).
List<Post> offlineFeedCache(
  Iterable<Post> loaded, {
  Set<String> blocked = const {},
}) => ([
  for (final p in loaded)
    if (p.status == PostStatus.published && !blocked.contains(p.authorId)) p,
]..sort(_newestFirst)).take(FeedLimits.pageSize).toList();
