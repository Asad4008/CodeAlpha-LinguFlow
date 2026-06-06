import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/config/theme/app_colors.dart';
import '../../../../core/config/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared/widgets/app_loader.dart';
import '../../../../core/shared/widgets/offline_banner.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/language_entity.dart';
import '../providers/translation_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _inputController = TextEditingController();
  final _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _inputController.addListener(() {
      ref.read(translationNotifierProvider.notifier).setSourceText(
        _inputController.text,
      );
    });
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _speak(String text, String languageCode) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
      return;
    }
    await _flutterTts.setLanguage(languageCode);
    await _flutterTts.speak(text);
    setState(() => _isSpeaking = true);
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Copied to clipboard'),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveFavorite() async {
    final success = await ref.read(translationNotifierProvider.notifier).saveFavorite();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              success ? Icons.favorite_rounded : Icons.error_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(success ? 'Saved to favorites!' : 'Failed to save'),
          ],
        ),
        backgroundColor: success ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    if (success) ref.invalidate(favoritesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final translationState = ref.watch(translationNotifierProvider);
    final languagesAsync = ref.watch(languagesProvider);
    final user = ref.watch(currentUserProvider);

    // Initialize languages
    languagesAsync.whenData((languages) {
      ref.read(translationNotifierProvider.notifier).initLanguages(languages);
    });

    // Show error
    ref.listen(translationNotifierProvider, (prev, next) {
      if (next.error != null && prev?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(translationNotifierProvider.notifier).clearError();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // Header
                    _buildHeader(user?.displayName),

                    const SizedBox(height: 24),

                    // Language selector card
                    _buildLanguageSelectorCard(translationState, languagesAsync),

                    const SizedBox(height: 16),

                    // Input area
                    _buildInputCard(translationState),

                    const SizedBox(height: 16),

                    // Translate button
                    _buildTranslateButton(translationState),

                    const SizedBox(height: 20),

                    // Result card
                    if (translationState.translatedText != null)
                      _buildResultCard(translationState),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String? displayName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${displayName?.split(' ').first ?? 'there'} 👋',
              style: AppTypography.textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              'Translate Anything',
              style: AppTypography.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.translate_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  Widget _buildLanguageSelectorCard(
    TranslationState state,
    AsyncValue languagesAsync,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: languagesAsync.when(
                data: (languages) => _LanguageSelector(
                  selected: state.sourceLanguage,
                  languages: languages,
                  label: 'From',
                  onSelected: (lang) => ref
                      .read(translationNotifierProvider.notifier)
                      .setSourceLanguage(lang),
                ),
                loading: () => const ShimmerCard(height: 50),
                error: (_, __) => const SizedBox(),
              ),
            ),

            // Swap button
            GestureDetector(
              onTap: () {
                ref.read(translationNotifierProvider.notifier).swapLanguages();
                // Sync text input with swapped text
                final newText = ref.read(translationNotifierProvider).sourceText;
                _inputController.text = newText;
              },
              child: Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer(
              duration: 2000.ms,
              color: AppColors.primaryLight,
            ),

            Expanded(
              child: languagesAsync.when(
                data: (languages) => _LanguageSelector(
                  selected: state.targetLanguage,
                  languages: languages,
                  label: 'To',
                  onSelected: (lang) => ref
                      .read(translationNotifierProvider.notifier)
                      .setTargetLanguage(lang),
                ),
                loading: () => const ShimmerCard(height: 50),
                error: (_, __) => const SizedBox(),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1);
  }

  Widget _buildInputCard(TranslationState state) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _inputController,
            maxLines: 6,
            maxLength: AppConstants.maxInputLength,
            style: AppTypography.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Enter text to translate…',
              hintStyle: AppTypography.textTheme.bodyLarge?.copyWith(
                color: AppColors.textHint,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              counterText: '',
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${state.sourceText.length}/${AppConstants.maxInputLength}',
                  style: AppTypography.textTheme.bodySmall,
                ),
                if (state.sourceText.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      ref
                          .read(translationNotifierProvider.notifier)
                          .clearInput();
                      _inputController.clear();
                    },
                    child: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildTranslateButton(TranslationState state) {
    final canTranslate = state.sourceText.trim().isNotEmpty && !state.isTranslating;

    return GestureDetector(
      onTap: canTranslate
          ? () => ref.read(translationNotifierProvider.notifier).translate()
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          gradient: canTranslate
              ? AppColors.primaryGradient
              : const LinearGradient(colors: [AppColors.border, AppColors.border]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: canTranslate
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: state.isTranslating
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.translate_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Translate',
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildResultCard(TranslationState state) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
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
                colors: [
                  AppColors.primary.withOpacity(0.06),
                  AppColors.secondary.withOpacity(0.06),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Translation',
                  style: AppTypography.textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                if (state.targetLanguage != null)
                  Text(
                    '${state.targetLanguage!.flag} ${state.targetLanguage!.name}',
                    style: AppTypography.textTheme.labelMedium,
                  ),
              ],
            ),
          ),

          // Translated text
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              state.translatedText!,
              style: AppTypography.textTheme.bodyLarge?.copyWith(
                fontSize: 18,
                height: 1.6,
              ),
            ),
          ),

          const Divider(height: 1),

          // Actions row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _ActionButton(
                  icon: Icons.copy_rounded,
                  label: 'Copy',
                  onTap: () => _copyToClipboard(state.translatedText!),
                ),
                _ActionButton(
                  icon: _isSpeaking
                      ? Icons.stop_circle_rounded
                      : Icons.volume_up_rounded,
                  label: _isSpeaking ? 'Stop' : 'Listen',
                  color: _isSpeaking ? AppColors.error : null,
                  onTap: () => _speak(
                    state.translatedText!,
                    state.targetLanguage?.code ?? 'en',
                  ),
                ),
                _ActionButton(
                  icon: Icons.share_rounded,
                  label: 'Share',
                  onTap: () => Share.share(
                    '${state.sourceText}\n\n→ ${state.translatedText}',
                    subject: 'Translation by LinguaFlow',
                  ),
                ),
                _ActionButton(
                  icon: Icons.favorite_rounded,
                  label: 'Save',
                  color: AppColors.error,
                  onTap: _saveFavorite,
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2, curve: Curves.easeOut);
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: color ?? AppColors.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.textTheme.labelSmall?.copyWith(
                  color: color ?? AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Language selector dropdown widget.
class _LanguageSelector extends StatelessWidget {
  final LanguageEntity? selected;
  final List<LanguageEntity> languages;
  final String label;
  final ValueChanged<LanguageEntity> onSelected;

  const _LanguageSelector({
    required this.selected,
    required this.languages,
    required this.label,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLanguagePicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  selected?.flag ?? '🌐',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    selected?.name ?? 'Select',
                    style: AppTypography.textTheme.labelMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _LanguagePickerSheet(
        languages: languages,
        selected: selected,
        onSelected: (lang) {
          onSelected(lang);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _LanguagePickerSheet extends StatefulWidget {
  final List<LanguageEntity> languages;
  final LanguageEntity? selected;
  final ValueChanged<LanguageEntity> onSelected;

  const _LanguagePickerSheet({
    required this.languages,
    required this.selected,
    required this.onSelected,
  });

  @override
  State<_LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<_LanguagePickerSheet> {
  String _query = '';

  List<LanguageEntity> get _filtered => widget.languages
      .where((l) => l.name.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (ctx, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search language…',
                  prefixIcon: const Icon(Iconsax.search_normal, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filtered.length,
                itemBuilder: (_, index) {
                  final lang = _filtered[index];
                  final isSelected = lang.code == widget.selected?.code;
                  return ListTile(
                    onTap: () => widget.onSelected(lang),
                    leading: Text(
                      lang.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(
                      lang.name,
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.primary)
                        : null,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
