import 'package:meta/meta.dart';

import '../rules/notifications.dart';
import 'event.dart';

/// Kullanıcının yeni etkinlik bildirimi tercihi (KHV-FR-EVT-014,
/// EVT-015, EVT-017). Varsayılan kapalı; tür süzgeci boşsa tüm türler.
@immutable
class EventAlertPrefs {
  /// Bir tercih oluşturur.
  const EventAlertPrefs({this.enabled = false, this.types = const {}});

  /// JSON'dan okur.
  factory EventAlertPrefs.fromJson(Map<String, Object?> j) => EventAlertPrefs(
    enabled: j['enabled'] as bool? ?? false,
    types: {
      for (final t in j['types'] as List? ?? const [])
        ?EventType.values.asNameMap()[t],
    },
  );

  /// Bildirim açık mı.
  final bool enabled;

  /// Yalnız bu türler; boşsa hepsi.
  final Set<EventType> types;

  /// [type] türündeki etkinlik bu tercihe uyuyor mu.
  bool wants(EventType type) =>
      enabled && (types.isEmpty || types.contains(type));

  /// JSON'a yazar.
  Map<String, Object?> toJson() => {
    'enabled': enabled,
    if (types.isNotEmpty) 'types': [for (final t in types) t.name],
  };
}

/// Bildirim için aday kullanıcı: profil ili ve tercihi. Profil ili
/// kullanıcının elle seçtiği ildir; cihaz konumu kullanılmaz
/// (KHV-NFR-046.2, NFR-046.3).
@immutable
class AlertSubscriber {
  /// Bir aday oluşturur.
  const AlertSubscriber({
    required this.userId,
    required this.province,
    required this.prefs,
    this.blocked = const {},
  });

  /// Kullanıcı.
  final String userId;

  /// Profil ili.
  final String province;

  /// Tercih.
  final EventAlertPrefs prefs;

  /// Kullanıcının engelledikleri.
  final Set<String> blocked;
}

/// Yeni yayımlanan etkinlik için bildirim alacak kullanıcılar
/// (KHV-FR-EVT-016, EVT-017). Düzenleyen, düzenleyeni engelleyen ve
/// düzenleyenin engellediği kullanıcılar çıkarılır (KHV-FR-EVT-008.5).
Set<String> newEventRecipients(
  CommunityEvent e,
  Iterable<AlertSubscriber> subscribers, {
  Set<String> blockedByOrganizer = const {},
}) => {
  for (final s in subscribers)
    if (s.userId != e.organizerId &&
        s.province == e.province &&
        s.prefs.wants(e.type) &&
        !s.blocked.contains(e.organizerId) &&
        !blockedByOrganizer.contains(s.userId))
      s.userId,
};

/// Yeni etkinlik bildiriminin gönderim anı: sessiz saatlere ve günlük
/// sınıra tabidir (KHV-FR-EVT-018, EVT-019, KHV-FR-ENG-008).
DateTime? scheduleNewEventAlert(
  DateTime at,
  NotificationPrefs prefs, {
  Iterable<DateTime> sentOn = const [],
}) =>
    scheduleNotification(NotificationType.newEvent, at, prefs, sentOn: sentOn);

/// Etkinlik listesi süzgeci (KHV-FR-EVT-021, EVT-022).
@immutable
class EventFilter {
  /// Bir süzgeç oluşturur.
  const EventFilter({this.province, this.from, this.to});

  /// Yalnız bu il.
  final String? province;

  /// Bu andan sonra başlayanlar.
  final DateTime? from;

  /// Bu ana kadar (dahil) başlayanlar.
  final DateTime? to;
}

/// Etkinlik listesi: bitmemiş etkinlikler (KHV-FR-EVT-026), profil ilindekiler
/// önce (KHV-FR-EVT-020), sonra başlangıca göre. İzleyiciyi engelleyen
/// düzenleyenlerin etkinlikleri gösterilmez (KHV-FR-EVT-008.5). Tam adres
/// içermeyen ilan görünümü döner (KHV-FR-EVT-002.1). [EventFilter.to]
/// dahildir.
List<EventListing> listEvents(
  Iterable<CommunityEvent> all, {
  required DateTime now,
  String? profileProvince,
  EventFilter filter = const EventFilter(),
  Set<String> blockedViewerBy = const {},
}) {
  final list = [
    for (final e in all)
      if (e.endsAt.isAfter(now) &&
          !blockedViewerBy.contains(e.organizerId) &&
          (filter.province == null || e.province == filter.province) &&
          (filter.from == null || !e.startsAt.isBefore(filter.from!)) &&
          (filter.to == null || !e.startsAt.isAfter(filter.to!)))
        e,
  ];
  int home(CommunityEvent e) => e.province == profileProvince ? 0 : 1;
  list.sort((a, b) {
    final h = home(a).compareTo(home(b));
    return h != 0 ? h : a.startsAt.compareTo(b.startsAt);
  });
  return [for (final e in list) EventListing.of(e)];
}

/// Onaylı katılımcıya hatırlatmanın anı: başlangıçtan 24 saat önce; o an
/// geçtiyse veya etkinlik iptalse `null` (KHV-FR-EVT-025).
DateTime? eventReminderAt(CommunityEvent e, DateTime now) {
  if (e.cancelled) return null;
  final at = e.startsAt.subtract(const Duration(hours: 24));
  return at.isAfter(now) ? at : null;
}
