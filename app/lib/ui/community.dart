import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kahve_core/kahve_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/community.dart';
import '../state/drafts.dart';
import '../state/providers.dart';
import 'common.dart';
import 'labels.dart';
import 'tactile.dart';

/// Topluluk akışı (KHV-FR-FED-015 - FED-019, FED-041): paylaşımlar yeniden
/// eskiye, yönteme göre süzgeç, takip görünümü. Hesapsız okunur; paylaşım,
/// beğeni ve yorum hesap ister (KHV-FR-FED-001, FED-018). Sunucu bağlı ve
/// `community` bayrağı açık değilse gösterilmez.
class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  FeedView _view = FeedView.everyone;
  BrewMethod? _method;
  final _posts = <Post>[];
  FeedCursor? _next;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    _posts.clear();
    _next = null;
    await _load();
  }

  Future<void> _load() async {
    final repo = ref.read(feedRepositoryProvider);
    if (repo == null) return;
    setState(() => _loading = true);
    final page = await repo.feed(
      FeedQuery(view: _view, method: _method, after: _next),
      viewerId: ref.read(communityUserProvider)?.id,
    );
    if (!mounted) return;
    setState(() {
      _posts.addAll(page.posts);
      _next = page.next;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(communityUserProvider);
    return Scaffold(
      appBar: HudBar(title: const Text('Topluluk')),
      floatingActionButton: user == null
          ? null
          // test: topluluk: paylaşım yayımlanır
          : FloatingActionButton.extended(
              onPressed: () async {
                await context.push('/community/new');
                await _reload();
              },
              icon: const Icon(LucideIcons300.plus),
              label: const Text('Paylaş'),
            ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            if (user != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                // test: topluluk: takip görünümü
                child: SegmentedButton<FeedView>(
                  segments: const [
                    ButtonSegment(
                      value: FeedView.everyone,
                      label: Text('Herkes'),
                    ),
                    ButtonSegment(
                      value: FeedView.following,
                      label: Text('Takip ettiklerim'),
                    ),
                  ],
                  selected: {_view},
                  onSelectionChanged: (s) {
                    setState(() => _view = s.first);
                    _reload();
                  },
                ),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  for (final m in [null, ...BrewMethod.values])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      // test: topluluk: yönteme göre süzülür
                      child: ChoiceChip(
                        label: Text(m == null ? 'Tümü' : methodName(m)),
                        selected: _method == m,
                        onSelected: (_) {
                          setState(() => _method = m);
                          _reload();
                        },
                      ),
                    ),
                ],
              ),
            ),
            if (!_loading && _posts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text('Henüz paylaşım yok.', textAlign: TextAlign.center),
              ),
            for (final p in _posts)
              PostCard(
                post: p,
                onChanged: _reload,
                onOpen: () async {
                  await context.push('/community/post/${p.id}');
                  await _reload();
                },
              ),
            if (_next != null)
              Padding(
                padding: const EdgeInsets.all(16),
                // test: topluluk: sayfa sayfa yüklenir
                child: OutlinedButton(
                  onPressed: _loading ? null : _load,
                  child: const Text('Daha fazla'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Akıştaki paylaşım kartı (KHV-FR-FED-006, FED-023, FED-038): takma ad,
/// metin, demleme özeti, beğeni ve yorum sayısı; menüde şikayet, engelle,
/// sil (KHV-FR-FED-030, FED-032, KHV-FR-EVT-008.3).
class PostCard extends ConsumerStatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onChanged,
    this.onOpen,
  });

  final Post post;
  final VoidCallback onChanged;
  final VoidCallback? onOpen;

  @override
  ConsumerState<PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<PostCard> {
  late int _likes = widget.post.likeCount;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(communityUserProvider);
    final repo = ref.read(feedRepositoryProvider);
    if (user != null && repo != null) {
      repo.isLiked(widget.post.id, user.id).then((v) {
        if (mounted) setState(() => _liked = v);
      });
    }
  }

  Future<void> _like() async {
    final user = ref.read(communityUserProvider)!;
    final n = await ref
        .read(feedRepositoryProvider)!
        .toggleLike(widget.post.id, user.id);
    if (mounted) {
      setState(() {
        _likes = n;
        _liked = !_liked;
      });
    }
  }

  Future<void> _menu(String action) async {
    final repo = ref.read(feedRepositoryProvider)!;
    final user = ref.read(communityUserProvider)!;
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    switch (action) {
      case 'delete':
        await repo.deletePost(widget.post.id, user.id);
        messenger.showSnackBar(
          const SnackBar(content: Text('Paylaşım silindi')),
        );
      case 'block':
        await repo.setBlocked(user.id, widget.post.authorId, on: true);
        messenger.showSnackBar(
          SnackBar(content: Text('${widget.post.authorNickname} engellendi')),
        );
      case 'follow':
        await repo.setFollowing(user.id, widget.post.authorId, on: true);
        messenger.showSnackBar(
          SnackBar(
            content: Text('${widget.post.authorNickname} takip ediliyor'),
          ),
        );
      case 'report':
        if (!mounted) return;
        final reason = await pickReportReason(context);
        if (reason == null) return;
        await repo.report(
          Report(
            id: newCommunityId(),
            reporterId: user.id,
            target: ReportTarget.post,
            targetId: widget.post.id,
            reason: reason,
            at: ref.read(clockProvider)().toUtc(),
          ),
        );
        messenger.showSnackBar(
          const SnackBar(content: Text('Şikayetiniz alındı')),
        );
    }
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final user = ref.watch(communityUserProvider);
    final t = Theme.of(context).textTheme;
    final own = user?.id == p.authorId;
    return HudPanel(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(p.authorNickname, style: t.titleSmall)),
                if (user != null)
                  // test: topluluk: paylaşım menüsü
                  PopupMenuButton<String>(
                    icon: const Icon(LucideIcons300.ellipsisVertical),
                    tooltip: 'Paylaşım işlemleri',
                    onSelected: _menu,
                    itemBuilder: (c) => [
                      if (own)
                        // test: topluluk: paylaşım menüsü
                        const PopupMenuItem(value: 'delete', child: Text('Sil'))
                      else ...[
                        const PopupMenuItem(
                          value: 'follow',
                          child: Text('Takip et'),
                        ),
                        const PopupMenuItem(
                          value: 'report',
                          child: Text('Şikayet et'),
                        ),
                        const PopupMenuItem(
                          value: 'block',
                          child: Text('Engelle'),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            if (p.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: Text(p.text, style: t.bodyLarge),
              ),
            if (p.coffeeName != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Kahve: ${p.coffeeName}', style: t.bodyMedium),
              ),
            if (p.brew case final b?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(brewSummaryText(b), style: t.bodyMedium),
              ),
            // Büyük yazıda alt satıra geçer (KHV-HMI-028).
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // test: topluluk: beğeni
                IconButton(
                  tooltip: _liked ? 'Beğeniyi geri al' : 'Beğen',
                  onPressed: user == null ? null : _like,
                  icon: Icon(
                    LucideIcons300.heart,
                    color: _liked
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
                Text('$_likes'),
                const SizedBox(width: 8),
                // test: topluluk: yorum yazılır
                TextButton.icon(
                  onPressed: widget.onOpen,
                  icon: const Icon(LucideIcons300.messageSquare),
                  label: Text('${p.commentCount} yorum'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Paylaşımdaki demleme özeti (KHV-FR-FED-006).
String brewSummaryText(BrewSummary b) =>
    '${methodName(b.method)} · ${formatNumber(b.coffeeG)} g kahve · '
    '${formatNumber(b.waterG, decimals: 0)} g su · ${b.grind}';

/// Şikayet gerekçesi seçimi (KHV-FR-FED-032, FED-033).
Future<ReportReason?> pickReportReason(BuildContext context) =>
    showHudSheet<ReportReason>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (r, label) in const [
              (ReportReason.safety, 'Emniyet: tehdit veya taciz'),
              (ReportReason.inappropriate, 'Uygunsuz içerik'),
              (ReportReason.spam, 'İstenmeyen reklam'),
              (ReportReason.fake, 'Sahte hesap'),
              (ReportReason.other, 'Diğer'),
            ])
              // test: topluluk: paylaşım menüsü
              HudTile(title: Text(label), onTap: () => Navigator.pop(c, r)),
          ],
        ),
      ),
    );

/// Paylaşım ve yorumları (KHV-FR-FED-024 - FED-029): yorumlar eskiden
/// yeniye; yazarı ve paylaşım sahibi siler. Yorum taslağı arka planda
/// saklanır (KHV-HMI-040).
class PostScreen extends ConsumerStatefulWidget {
  const PostScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen>
    with FormDraft<PostScreen> {
  final _text = TextEditingController();
  Post? _post;
  List<PostComment> _comments = const [];
  bool _loaded = false;

  @override
  String get draftKey => 'comment:${widget.postId}';

  @override
  Map<String, Object?> draftValue() => {'text': _text.text};

  @override
  void restoreDraft(Map<String, Object?> v) =>
      _text.text = v['text'] as String? ?? '';

  @override
  void initState() {
    super.initState();
    _refresh().then((_) => loadDraft());
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final repo = ref.read(feedRepositoryProvider);
    if (repo == null) return;
    final p = await repo.post(widget.postId);
    final c = p == null ? <PostComment>[] : await repo.comments(p.id);
    if (!mounted) return;
    setState(() {
      _post = p;
      _comments = c;
      _loaded = true;
    });
  }

  Future<void> _send() async {
    final user = ref.read(communityUserProvider)!;
    final problems = validateComment(_text.text);
    final messenger = ScaffoldMessenger.of(context);
    if (problems.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(rejectionText(problems.first))),
      );
      return;
    }
    try {
      await ref
          .read(feedRepositoryProvider)!
          .addComment(
            postId: widget.postId,
            authorId: user.id,
            nickname: user.nickname,
            text: _text.text,
          );
      _text.clear();
      await _refresh();
    } on CommunityRuleException catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(rejectionText(PostRejection.rateLimited))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(communityUserProvider);
    final p = _post;
    return Scaffold(
      appBar: HudBar(title: const Text('Paylaşım')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : p == null
          ? const EmptyState(
              icon: LucideIcons300.searchX,
              title: 'Paylaşım bulunamadı',
              message: 'Silinmiş veya yayımdan kaldırılmış olabilir.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                PostCard(post: p, onChanged: _refresh),
                const SectionTitle('Yorumlar', inset: false),
                if (_comments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('İlk yorumu siz yazın.'),
                  ),
                for (final c in _comments)
                  // test: topluluk: yorum yazılır
                  HudTile(
                    title: Text(c.authorNickname),
                    subtitle: Text(c.text),
                    trailing: user != null && canDeleteComment(c, p, user.id)
                        // test: topluluk: yorum yazılır
                        ? IconButton(
                            tooltip: 'Yorumu sil',
                            icon: const Icon(LucideIcons300.trash2),
                            onPressed: () async {
                              await ref
                                  .read(feedRepositoryProvider)!
                                  .deleteComment(c.id, user.id);
                              await _refresh();
                            },
                          )
                        : null,
                  ),
              ],
            ),
      bottomNavigationBar: user == null || p == null
          ? null
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  8,
                  8 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Row(
                  children: [
                    Expanded(
                      // test: topluluk: yorum yazılır
                      child: TextField(
                        controller: _text,
                        maxLength: FeedLimits.maxCommentText,
                        decoration: const InputDecoration(
                          labelText: 'Yorum yaz',
                          counterText: '',
                        ),
                      ),
                    ),
                    // test: topluluk: yorum yazılır
                    IconButton(
                      tooltip: 'Gönder',
                      icon: const Icon(LucideIcons300.send),
                      onPressed: _send,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Yeni paylaşım (KHV-FR-FED-001 - FED-007, FED-012 - FED-014): metin,
/// kahvenin adı ve son demleme kaydı. Otomatik denetimden geçen paylaşım
/// hemen yayımlanır; geçemezse nedeni gösterilir. Taslak arka planda
/// saklanır (KHV-HMI-040). Fotoğraf ekleme sunucu bağlanınca gelir
/// (KHV-FR-FED-008, FED-009).
class ComposePostScreen extends ConsumerStatefulWidget {
  const ComposePostScreen({super.key});

  @override
  ConsumerState<ComposePostScreen> createState() => _ComposePostScreenState();
}

class _ComposePostScreenState extends ConsumerState<ComposePostScreen>
    with FormDraft<ComposePostScreen> {
  final _text = TextEditingController();
  final _coffee = TextEditingController();
  bool _attachBrew = false;
  List<PostRejection> _problems = const [];
  bool _sending = false;

  @override
  String get draftKey => 'post';

  @override
  Map<String, Object?> draftValue() => {
    'text': _text.text,
    'coffee': _coffee.text,
    'attachBrew': _attachBrew,
  };

  @override
  void restoreDraft(Map<String, Object?> v) {
    _text.text = v['text'] as String? ?? '';
    _coffee.text = v['coffee'] as String? ?? '';
    _attachBrew = v['attachBrew'] as bool? ?? false;
  }

  @override
  void initState() {
    super.initState();
    loadDraft();
  }

  @override
  void dispose() {
    _text.dispose();
    _coffee.dispose();
    super.dispose();
  }

  BrewSummary? _summary(Brew? b) {
    if (b == null) return null;
    final r = Recipe.fromJson(
      (jsonDecode(b.recipeJson) as Map).cast<String, Object?>(),
    );
    return BrewSummary(
      method: r.method,
      coffeeG: b.actualCoffeeG ?? r.coffeeG,
      waterG: b.actualWaterG ?? r.waterG,
      grind: r.grind.label,
      brewId: b.id,
    );
  }

  Future<void> _publish(BrewSummary? brew) async {
    final user = ref.read(communityUserProvider)!;
    final coffee = _coffee.text.trim();
    final draft = PostDraft(
      text: _text.text,
      brew: _attachBrew ? brew : null,
      coffeeName: coffee.isEmpty ? null : coffee,
    );
    final local = validatePost(draft);
    if (local.isNotEmpty) {
      setState(() => _problems = local);
      return;
    }
    setState(() => _sending = true);
    final result = await ref
        .read(feedRepositoryProvider)!
        .publish(authorId: user.id, nickname: user.nickname, draft: draft);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _problems = result.reasons;
    });
    if (result.post != null) {
      _text.clear();
      _coffee.clear();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brews = ref.watch(brewsProvider).value ?? const <Brew>[];
    final latest = _summary(brews.firstOrNull);
    return Scaffold(
      appBar: HudBar(title: const Text('Yeni paylaşım')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // test: topluluk: paylaşım yayımlanır
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 8,
            maxLength: FeedLimits.maxPostText,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Bugün ne demlediniz?',
            ),
          ),
          const SizedBox(height: 8),
          // test: topluluk: paylaşım yayımlanır
          TextField(
            controller: _coffee,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Kahvenin adı (isteğe bağlı)',
            ),
          ),
          if (latest != null)
            // test: topluluk: demleme kaydı eklenir
            HudSwitchTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Son demlememi ekle'),
              subtitle: Text(brewSummaryText(latest)),
              value: _attachBrew,
              onChanged: (v) => setState(() => _attachBrew = v),
            ),
          for (final p in _problems)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              // Nötr ton: kırmızı yalnız hata ve geri alınamaz işlem için
              // (KHV-HMI-035).
              child: Text(
                rejectionText(p),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          // test: topluluk: paylaşım yayımlanır
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: _sending ? null : () => _publish(latest),
            child: const Text('Yayımla'),
          ),
        ),
      ),
    );
  }
}
