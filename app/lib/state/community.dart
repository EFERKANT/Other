import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'providers.dart';

/// Topluluk hesabı: sunucudaki kimlik ve takma ad (KHV-FR-FED-038). Hesap
/// yoksa `null`; akış okunur ama paylaşım, beğeni ve yorum yapılamaz
/// (KHV-FR-FED-001, FED-018).
@immutable
class CommunityUser {
  /// Bir hesap oluşturur.
  const CommunityUser({required this.id, required this.nickname});

  /// Sunucu kimliği.
  final String id;

  /// Takma ad.
  final String nickname;
}

/// Akış deposu (KHV-NFR-047). Sunucu bağlanana kadar `null`; o sürece
/// topluluk gösterilmez (CLAUDE.md: servisi olmayan öge gizlenir). Firebase
/// uyarlayıcısı bu sağlayıcıyı `main` içinde doldurur.
final feedRepositoryProvider = Provider<FeedRepository?>((ref) => null);

/// Oturum açmış topluluk hesabı.
final communityUserProvider = Provider<CommunityUser?>((ref) => null);

/// Topluluk açık mı: içerik bayrağı açık ve sunucu bağlı.
final communityEnabledProvider = Provider<bool>((ref) {
  final content = ref.watch(contentProvider).value;
  return (content?.flag('community', fallback: false) ?? false) &&
      ref.watch(feedRepositoryProvider) != null;
});

/// Gönderilemeyen veya yayımlanmayan içeriğin kullanıcıya gösterilen nedeni
/// (KHV-FR-FED-014).
String rejectionText(PostRejection r) => switch (r) {
  PostRejection.empty => 'Bir şey yazın veya fotoğraf ekleyin.',
  PostRejection.tooManyPhotos => 'En çok 4 fotoğraf ekleyebilirsiniz.',
  PostRejection.textTooLong => 'Metin çok uzun.',
  PostRejection.url => 'Web adresi paylaşılamaz.',
  PostRejection.phone => 'Telefon numarası paylaşılamaz.',
  PostRejection.email => 'E-posta adresi paylaşılamaz.',
  PostRejection.face =>
    'Fotoğrafta yüz var; yalnız kahve ve ekipman fotoğrafı paylaşılır.',
  PostRejection.unsafeImage => 'Fotoğraf topluluk kurallarına uymuyor.',
  PostRejection.rateLimited => 'Biraz bekleyip yeniden deneyin.',
};
