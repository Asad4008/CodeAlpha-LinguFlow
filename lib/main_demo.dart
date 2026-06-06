import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'core/config/theme/app_colors.dart';
import 'core/config/theme/app_theme.dart';
import 'core/config/theme/app_typography.dart';

// ──────────────────────────────────────────────────────────────────────────────
// DEMO ENTRY POINT — uses free MyMemory API, no Firebase required.
// Run with:  flutter run -d chrome -t lib/main_demo.dart
// ──────────────────────────────────────────────────────────────────────────────

void main() {
  runApp(const ProviderScope(child: LinguaFlowDemo()));
}

class LinguaFlowDemo extends StatelessWidget {
  const LinguaFlowDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LinguaFlow — Demo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DemoHomeScreen(),
    );
  }
}

// ── Language model ────────────────────────────────────────────────────────────
class Lang {
  final String code;
  final String name;
  final String flag;
  const Lang(this.code, this.name, this.flag);
  @override
  String toString() => '$flag $name';
}

const _languages = [
  Lang('en', 'English', '🇺🇸'),
  Lang('ur', 'Urdu', '🇵🇰'),
  Lang('ar', 'Arabic', '🇸🇦'),
  Lang('fr', 'French', '🇫🇷'),
  Lang('de', 'German', '🇩🇪'),
  Lang('es', 'Spanish', '🇪🇸'),
  Lang('hi', 'Hindi', '🇮🇳'),
  Lang('zh', 'Chinese', '🇨🇳'),
  Lang('ja', 'Japanese', '🇯🇵'),
  Lang('tr', 'Turkish', '🇹🇷'),
  Lang('it', 'Italian', '🇮🇹'),
  Lang('ko', 'Korean', '🇰🇷'),
  Lang('ru', 'Russian', '🇷🇺'),
  Lang('pt', 'Portuguese', '🇧🇷'),
  Lang('nl', 'Dutch', '🇳🇱'),
  Lang('sv', 'Swedish', '🇸🇪'),
  Lang('pl', 'Polish', '🇵🇱'),
  Lang('id', 'Indonesian', '🇮🇩'),
  Lang('th', 'Thai', '🇹🇭'),
  Lang('vi', 'Vietnamese', '🇻🇳'),
];

// ── MyMemory free translation API ─────────────────────────────────────────────
Future<String> _translate(String text, String from, String to) async {
  final uri = Uri.parse(
    'https://api.mymemory.translated.net/get'
    '?q=${Uri.encodeComponent(text)}&langpair=$from|$to',
  );
  final res = await http.get(uri);
  if (res.statusCode == 200) {
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['responseData']?['translatedText'] as String? ?? text;
  }
  throw Exception('Translation failed (${res.statusCode})');
}

// ── State ─────────────────────────────────────────────────────────────────────
class _TranslationState {
  final String sourceText;
  final String? result;
  final bool loading;
  final String? error;
  final Lang source;
  final Lang target;

  const _TranslationState({
    this.sourceText = '',
    this.result,
    this.loading = false,
    this.error,
    this.source = const Lang('en', 'English', '🇺🇸'),
    this.target = const Lang('ur', 'Urdu', '🇵🇰'),
  });

  _TranslationState copyWith({
    String? sourceText,
    String? result,
    bool? loading,
    String? error,
    Lang? source,
    Lang? target,
    bool clearResult = false,
    bool clearError = false,
  }) => _TranslationState(
    sourceText: sourceText ?? this.sourceText,
    result: clearResult ? null : (result ?? this.result),
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    source: source ?? this.source,
    target: target ?? this.target,
  );
}

class _Notifier extends StateNotifier<_TranslationState> {
  _Notifier() : super(const _TranslationState());

  void setText(String v) =>
      state = state.copyWith(sourceText: v, clearResult: true, clearError: true);
  void setSource(Lang l) => state = state.copyWith(source: l, clearResult: true);
  void setTarget(Lang l) => state = state.copyWith(target: l, clearResult: true);

  void swap() => state = state.copyWith(
    source: state.target,
    target: state.source,
    sourceText: state.result ?? state.sourceText,
    clearResult: true,
  );

  void clear() => state = state.copyWith(sourceText: '', clearResult: true, clearError: true);

  Future<void> translate() async {
    if (state.sourceText.trim().isEmpty) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final text = await _translate(
        state.sourceText.trim(),
        state.source.code,
        state.target.code,
      );
      state = state.copyWith(loading: false, result: text);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final _provider = StateNotifierProvider<_Notifier, _TranslationState>(
  (_) => _Notifier(),
);

// ── Demo Home Screen ──────────────────────────────────────────────────────────
class DemoHomeScreen extends ConsumerStatefulWidget {
  const DemoHomeScreen({super.key});

  @override
  ConsumerState<DemoHomeScreen> createState() => _DemoHomeScreenState();
}

class _DemoHomeScreenState extends ConsumerState<DemoHomeScreen> {
  final _ctrl = TextEditingController();
  int _navIndex = 0;

  final _favorites = <Map<String, String>>[];
  final _history   = <Map<String, String>>[];

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => ref.read(_provider.notifier).setText(_ctrl.text));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _addFavorite(String src, String tgt, String srcLang, String tgtLang) {
    setState(() {
      _favorites.insert(0, {
        'src': src, 'tgt': tgt, 'srcLang': srcLang, 'tgtLang': tgtLang,
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❤️ Saved to favorites!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _addHistory(String src, String tgt, String srcLang, String tgtLang) {
    setState(() {
      _history.insert(0, {
        'src': src, 'tgt': tgt, 'srcLang': srcLang, 'tgtLang': tgtLang,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _TranslatePage(
        ctrl: _ctrl,
        onTranslated: _addHistory,
        onFavorite: _addFavorite,
      ),
      _HistoryPage(items: _history),
      _FavoritesPage(items: _favorites),
      const _ProfilePage(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _navIndex, children: pages),
      bottomNavigationBar: _BottomNav(
        index: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
    );
  }
}

// ── Translate Page ────────────────────────────────────────────────────────────
class _TranslatePage extends ConsumerWidget {
  final TextEditingController ctrl;
  final void Function(String, String, String, String) onTranslated;
  final void Function(String, String, String, String) onFavorite;

  const _TranslatePage({
    required this.ctrl,
    required this.onTranslated,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(_provider);

    ref.listen(_provider, (prev, next) {
      if (next.result != null && prev?.result != next.result) {
        onTranslated(
          next.sourceText, next.result!,
          next.source.name, next.target.name,
        );
      }
    });

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            floating: true,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, there 👋',
                  style: AppTypography.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'Translate Anything',
                  style: AppTypography.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 20),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.translate_rounded, color: Colors.white, size: 22),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),

                // ── Language picker card ───────────────────────
                _langCard(context, ref, s),
                const SizedBox(height: 16),

                // ── Input card ────────────────────────────────
                _inputCard(context, ref, s),
                const SizedBox(height: 16),

                // ── Translate button ──────────────────────────
                _translateBtn(context, ref, s),
                const SizedBox(height: 20),

                // ── Result card ───────────────────────────────
                if (s.result != null)
                  _resultCard(context, ref, s)
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.15),

                // ── Error ─────────────────────────────────────
                if (s.error != null)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.error!,
                            style: AppTypography.textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langCard(BuildContext context, WidgetRef ref, _TranslationState s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _LangPicker(label: 'From', selected: s.source, onPick: (l) => ref.read(_provider.notifier).setSource(l))),
          GestureDetector(
            onTap: () {
              ref.read(_provider.notifier).swap();
              ctrl.text = ref.read(_provider).sourceText;
            },
            child: Container(
              width: 40, height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.swap_horiz_rounded, color: AppColors.primary, size: 22),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2500.ms, color: AppColors.primaryLight),
          Expanded(child: _LangPicker(label: 'To', selected: s.target, onPick: (l) => ref.read(_provider.notifier).setTarget(l))),
        ],
      ),
    ).animate().fadeIn(delay: 80.ms).slideY(begin: 0.08);
  }

  Widget _inputCard(BuildContext context, WidgetRef ref, _TranslationState s) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: ctrl,
            maxLines: 6,
            maxLength: 5000,
            style: AppTypography.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Enter text to translate…',
              hintStyle: AppTypography.textTheme.bodyLarge?.copyWith(color: AppColors.textHint),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              counterText: '',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${s.sourceText.length}/5000',
                  style: AppTypography.textTheme.bodySmall,
                ),
                if (s.sourceText.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      ref.read(_provider.notifier).clear();
                      ctrl.clear();
                    },
                    child: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _translateBtn(BuildContext context, WidgetRef ref, _TranslationState s) {
    final can = s.sourceText.trim().isNotEmpty && !s.loading;
    return GestureDetector(
      onTap: can ? () => ref.read(_provider.notifier).translate() : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          gradient: can
              ? AppColors.primaryGradient
              : const LinearGradient(colors: [AppColors.border, AppColors.border]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: can
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 4))]
              : [],
        ),
        child: Center(
          child: s.loading
              ? const SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.translate_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Translate',
                      style: AppTypography.textTheme.titleMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _resultCard(BuildContext context, WidgetRef ref, _TranslationState s) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary.withValues(alpha: 0.06), AppColors.secondary.withValues(alpha: 0.06)],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('Translation', style: AppTypography.textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                const Spacer(),
                Text('${s.target.flag} ${s.target.name}', style: AppTypography.textTheme.labelMedium),
              ],
            ),
          ),

          // Text
          Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              s.result!,
              style: AppTypography.textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.6),
            ),
          ),

          const Divider(height: 1),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                _ActionBtn(icon: Icons.copy_rounded, label: 'Copy', onTap: () async {
                  await Clipboard.setData(ClipboardData(text: s.result!));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Copied!'), behavior: SnackBarBehavior.floating, duration: Duration(seconds: 2)),
                  );
                }),
                _ActionBtn(icon: Icons.share_rounded, label: 'Share', onTap: () {
                  Share.share('${s.sourceText}\n\n→ ${s.result}', subject: 'Translation by LinguaFlow');
                }),
                _ActionBtn(
                  icon: Icons.favorite_rounded, label: 'Favorite', color: AppColors.error,
                  onTap: () => onFavorite(s.sourceText, s.result!, s.source.name, s.target.name),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Action button ─────────────────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _ActionBtn({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color ?? AppColors.textSecondary),
              const SizedBox(height: 4),
              Text(label, style: AppTypography.textTheme.labelSmall?.copyWith(color: color ?? AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Language picker ───────────────────────────────────────────────────────────
class _LangPicker extends StatelessWidget {
  final String label;
  final Lang selected;
  final ValueChanged<Lang> onPick;
  const _LangPicker({required this.label, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => _LangSheet(selected: selected, onPick: (l) { onPick(l); Navigator.pop(context); }),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontSize: 10)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(selected.flag, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(selected.name,
                    style: AppTypography.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LangSheet extends StatefulWidget {
  final Lang selected;
  final ValueChanged<Lang> onPick;
  const _LangSheet({required this.selected, required this.onPick});
  @override
  State<_LangSheet> createState() => _LangSheetState();
}

class _LangSheetState extends State<_LangSheet> {
  String _q = '';
  List<Lang> get _filtered => _languages.where((l) => l.name.toLowerCase().contains(_q.toLowerCase())).toList();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65, maxChildSize: 0.95, minChildSize: 0.4, expand: false,
      builder: (_, sc) => Column(
        children: [
          const SizedBox(height: 8),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(hintText: 'Search language…', prefixIcon: Icon(Icons.search_rounded, size: 20)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: sc,
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final l = _filtered[i];
                final sel = l.code == widget.selected.code;
                return ListTile(
                  onTap: () => widget.onPick(l),
                  leading: Text(l.flag, style: const TextStyle(fontSize: 24)),
                  title: Text(l.name,
                    style: AppTypography.textTheme.titleSmall?.copyWith(
                      color: sel ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                    )),
                  trailing: sel ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── History Page ──────────────────────────────────────────────────────────────
class _HistoryPage extends StatelessWidget {
  final List<Map<String, String>> items;
  const _HistoryPage({required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('History', style: AppTypography.textTheme.titleLarge),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: items.isEmpty
          ? _empty('No History Yet', 'Start translating to see history here', Icons.history_rounded)
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _TranslationCard(item: items[i]).animate(delay: (i * 40).ms).fadeIn().slideX(begin: 0.05),
            ),
    );
  }
}

// ── Favorites Page ────────────────────────────────────────────────────────────
class _FavoritesPage extends StatelessWidget {
  final List<Map<String, String>> items;
  const _FavoritesPage({required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Favorites', style: AppTypography.textTheme.titleLarge),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: items.isEmpty
          ? _empty('No Favorites Yet', 'Save translations you love', Icons.favorite_rounded)
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _TranslationCard(item: items[i], showHeart: true)
                  .animate(delay: (i * 40).ms).fadeIn().slideX(begin: 0.05),
            ),
    );
  }
}

class _TranslationCard extends StatelessWidget {
  final Map<String, String> item;
  final bool showHeart;
  const _TranslationCard({required this.item, this.showHeart = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${item['srcLang']} → ${item['tgtLang']}',
                  style: AppTypography.textTheme.labelSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              if (showHeart) const Icon(Icons.favorite_rounded, size: 16, color: AppColors.error),
            ],
          ),
          const SizedBox(height: 10),
          Text(item['src'] ?? '', style: AppTypography.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Text(item['tgt'] ?? '', style: AppTypography.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

// ── Profile Page ──────────────────────────────────────────────────────────────
class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Profile', style: AppTypography.textTheme.titleLarge),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                    ),
                    child: const Center(child: Text('G', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Guest User', style: AppTypography.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Demo Mode • Sign in to sync', style: AppTypography.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.8))),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.1),

            const SizedBox(height: 20),

            // Demo notice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Demo Mode', style: AppTypography.textTheme.titleSmall?.copyWith(color: AppColors.primary)),
                        const SizedBox(height: 4),
                        Text(
                          'Running with MyMemory free API. Configure Firebase & Microsoft Translator to unlock full production features.',
                          style: AppTypography.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate(delay: 100.ms).fadeIn(),

            const SizedBox(height: 16),

            _menuCard([
              _MenuItem(Icons.translate_rounded, 'Translation Engine', 'MyMemory Free API'),
              _MenuItem(Icons.cloud_off_rounded, 'Firebase', 'Not configured (demo)'),
              _MenuItem(Icons.history_rounded, 'History', 'Stored locally'),
            ]),

            const SizedBox(height: 16),

            _menuCard([
              _MenuItem(Icons.info_outline_rounded, 'Version', '1.0.0 Demo'),
              _MenuItem(Icons.code_rounded, 'Built with', 'Flutter + Riverpod'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: List.generate(items.length, (i) => Column(
          children: [
            items[i],
            if (i < items.length - 1) const Divider(height: 1, indent: 52),
          ],
        )),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _MenuItem(this.icon, this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
      title: Text(title, style: AppTypography.textTheme.titleSmall),
      subtitle: Text(subtitle, style: AppTypography.textTheme.bodySmall),
    );
  }
}

// ── Bottom Nav ────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.translate_rounded, Icons.translate_rounded, 'Translate'),
      (Icons.history_outlined, Icons.history_rounded, 'History'),
      (Icons.favorite_outline_rounded, Icons.favorite_rounded, 'Favorites'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == index;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            active ? item.$2 : item.$1,
                            key: ValueKey(active),
                            size: 24,
                            color: active ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$3,
                          style: AppTypography.textTheme.labelSmall?.copyWith(
                            color: active ? AppColors.primary : AppColors.textSecondary,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: active ? 20 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
Widget _empty(String title, String subtitle, IconData icon) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(icon, size: 38, color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        const SizedBox(height: 16),
        Text(title, style: AppTypography.textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(subtitle, style: AppTypography.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary), textAlign: TextAlign.center),
      ],
    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
  );
}
