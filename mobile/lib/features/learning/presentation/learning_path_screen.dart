import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/models/app_models.dart';
import '../../../shared/models/app_state_provider.dart';
import '../../../shared/widgets/sqlquest_widgets.dart';

/// Layar Belajar dengan desain UI dari test-mobile3 (pill search bar, underline filter tabs,
/// kartu modul aktif bercahaya), mempertahankan multi-path & daftar lesson SQLQuest.
class LearningPathScreen extends ConsumerStatefulWidget {
  const LearningPathScreen({super.key});

  @override
  ConsumerState<LearningPathScreen> createState() => _LearningPathScreenState();
}

class _LearningPathScreenState extends ConsumerState<LearningPathScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String _statusFilter = 'all'; // all, in_progress, completed
  String _selectedPathId = 'all'; // 'all' (semua 10 modul) atau id path spesifik
  final Map<String, bool> _expandedOverride = {};

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _query = value.trim().toLowerCase());
      }
    });
  }

  String? _currentLessonId(ModuleModel mod) {
    for (final l in mod.lessons) {
      if (l.status != 'completed' && l.status != 'locked') return l.id;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final strings = state.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isAllPaths = _selectedPathId == 'all';
    final currentPath = isAllPaths
        ? null
        : state.paths.firstWhere(
            (p) => p.id == _selectedPathId,
            orElse: () => state.paths.first,
          );
    final sourceModules = isAllPaths ? state.allModules : currentPath!.modules;

    bool isModulePathLocked(ModuleModel mod) {
      final path = state.paths.firstWhere(
        (p) => p.id == mod.pathId,
        orElse: () => state.paths.first,
      );
      return state.isPathLocked(path);
    }

    String? prerequisiteForModule(ModuleModel mod) {
      final path = state.paths.firstWhere(
        (p) => p.id == mod.pathId,
        orElse: () => state.paths.first,
      );
      return state.isPathLocked(path)
          ? path.prerequisiteTitle
          : mod.prerequisiteModuleTitle;
    }

    final filteredModules = sourceModules.where((m) {
      if (_statusFilter == 'in_progress' && m.status != 'in_progress') {
        return false;
      }
      if (_statusFilter == 'completed' && m.status != 'completed') {
        return false;
      }
      if (_query.isEmpty) return true;
      final matchMod = m.title.toLowerCase().contains(_query) ||
          m.description.toLowerCase().contains(_query);
      final matchLes = m.lessons.any(
        (l) =>
            l.title.toLowerCase().contains(_query) ||
            l.description.toLowerCase().contains(_query),
      );
      return matchMod || matchLes;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.background,
      body: SafeArea(
        child: ScreenStateWrapper(
          state: state.simulatedState,
          emptyMessage: strings.emptyMaterials,
          onRetry: () => ref
              .read(appStateProvider.notifier)
              .setSimulatedState(ScreenSimulatedState.normal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + Pill Search Bar + Filter Tabs (test-mobile3 style)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.learnTab,
                          style: AppTypography.largeTitle.copyWith(
                            color: isDark
                                ? DesignTokens.textPrimaryDark
                                : AppColors.slate900,
                          ),
                        ),
                        InkWell(
                          onTap: () => context.go('/profile'),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? DesignTokens.surfaceDark
                                  : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? DesignTokens.borderDark
                                    : AppColors.slate200,
                              ),
                            ),
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                              color: isDark
                                  ? DesignTokens.textSecondaryDark
                                  : AppColors.slate700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Pill Search Bar (borderRadius 30)
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? DesignTokens.surfaceDark : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: isDark
                              ? DesignTokens.borderDark
                              : AppColors.slate200.withValues(alpha: 0.7),
                        ),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: _onSearchChanged,
                        textInputAction: TextInputAction.search,
                        style: AppTypography.bodyDefault.copyWith(
                          color: isDark
                              ? DesignTokens.textPrimaryDark
                              : AppColors.slate800,
                        ),
                        decoration: InputDecoration(
                          filled: false,
                          hintText: strings.searchMaterialHint,
                          hintStyle: AppTypography.bodySm.copyWith(
                            color: AppColors.slate400,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.slate400,
                            size: 20,
                          ),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Hapus pencarian',
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = '');
                                  },
                                  icon: const Icon(
                                    Icons.clear_rounded,
                                    size: 18,
                                    color: AppColors.slate400,
                                  ),
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Learning Path Selector Pills (Semua 10 Modul + 3 Path)
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.paths.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          if (idx == 0) {
                            final selected = isAllPaths;
                            return InkWell(
                              onTap: () =>
                                  setState(() => _selectedPathId = 'all'),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.brand500
                                      : (isDark
                                          ? DesignTokens.surfaceDark
                                          : Colors.white),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.brand500
                                        : (isDark
                                            ? DesignTokens.borderDark
                                            : AppColors.slate200),
                                  ),
                                ),
                                child: Text(
                                  'Semua (${state.totalModulesCount})',
                                  style: AppTypography.caption.copyWith(
                                    color: selected
                                        ? Colors.white
                                        : (isDark
                                            ? DesignTokens.textSecondaryDark
                                            : AppColors.slate600),
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Learning Path Selector Pills
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.paths.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final path = state.paths[idx];
                          final selected = path.id == currentPath.id;
                          final locked = state.isPathLocked(path);
                          return InkWell(
                            onTap: () =>
                                setState(() => _selectedPathId = path.id),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.brand500
                                    : (isDark
                                        ? DesignTokens.surfaceDark
                                        : Colors.white),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.brand500
                                      : (isDark
                                          ? DesignTokens.borderDark
                                          : AppColors.slate200),
                                ),
                              ),
                            );
                          }
                          final path = state.paths[idx - 1];
                          final selected = path.id == _selectedPathId;
                          final locked = state.isPathLocked(path);
                          return InkWell(
                            onTap: () =>
                                setState(() => _selectedPathId = path.id),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.brand500
                                    : (isDark
                                        ? DesignTokens.surfaceDark
                                        : Colors.white),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.brand500
                                      : (isDark
                                          ? DesignTokens.borderDark
                                          : AppColors.slate200),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (locked) ...[
                                    Icon(
                                      Icons.lock_outline_rounded,
                                      size: 13,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.slate400,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    '${path.title} (${path.modules.length})',
                                    style: AppTypography.caption.copyWith(
                                      color: selected
                                          ? Colors.white
                                          : (isDark
                                              ? DesignTokens.textSecondaryDark
                                              : AppColors.slate600),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Filter Tabs (test-mobile3 short underline style)
                    Row(
                      children: [
                        _buildFilterTab('all', strings.filterAll),
                        const SizedBox(width: 24),
                        _buildFilterTab(
                          'in_progress',
                          strings.filterInProgress,
                        ),
                        const SizedBox(width: 24),
                        _buildFilterTab('completed', strings.filterCompleted),
                      ],
                    ),
                  ],
                ),
              ),

              // Modules & Lessons List
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
                  children: [
                    if (isAllPaths)
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Semua Materi SQL (${state.totalModulesCount} Modul)',
                                  style: AppTypography.headingMd.copyWith(
                                    fontSize: 15.5,
                                    color: isDark
                                        ? DesignTokens.textPrimaryDark
                                        : AppColors.slate800,
                                  ),
                                ),
                                StatusPill(
                                  label:
                                      '${state.totalCompletedModules}/${state.totalModulesCount} Modul',
                                  color: AppColors.brand600,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Kurikulum lengkap 10 modul dari pengenalan SELECT hingga CTE, Window Functions, dan Capstone.',
                              style: AppTypography.caption.copyWith(
                                height: 1.4,
                                color: isDark
                                    ? DesignTokens.textSecondaryDark
                                    : AppColors.slate500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            XpProgressBar(
                              progress: state.totalLessonsCount == 0
                                  ? 0
                                  : state.totalCompletedLessons /
                                      state.totalLessonsCount,
                              leftLabel:
                                  '${state.totalCompletedLessons}/${state.totalLessonsCount} lesson selesai',
                              rightLabel:
                                  '${state.totalLessonsCount == 0 ? 0 : ((state.totalCompletedLessons / state.totalLessonsCount) * 100).round()}%',
                              height: 7,
                              color: AppColors.brand500,
                            ),
                          ],
                        ),
                      )
                    else
                      _PathSummaryCard(
                        path: currentPath!,
                        isLocked: state.isPathLocked(currentPath),
                        isDark: isDark,
                      ),
                    const SizedBox(height: 14),
                    if (filteredModules.isEmpty)
                      _EmptyModules(
                        message: _query.isNotEmpty
                            ? 'Tidak ada modul atau lesson untuk "$_query"'
                            : strings.emptyMaterials,
                      )
                    else
                      ...filteredModules.map((mod) {
                        final pathLocked = isModulePathLocked(mod);
                        final modLocked = pathLocked || mod.status == 'locked';
                        final key = '${mod.pathId}:${mod.title}';
                        final searching = _query.isNotEmpty;
                        final expanded = searching ||
                            (_expandedOverride[key] ??
                                mod.status == 'in_progress');
                        final currentLessonId = _currentLessonId(mod);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ModuleCard(
                                module: mod,
                                onTap: () {
                                  if (modLocked) {
                                    _showLockedBottomSheet(
                                      context,
                                      mod,
                                      prerequisiteForModule(mod),
                                    );
                                  } else {
                                    context.push(
                                      '/lessons/${mod.activeOrFirstLesson.id}',
                                    );
                                  }
                                },
                              ),
                              if (!modLocked) ...[
                                if (!searching)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: () => setState(
                                        () => _expandedOverride[key] = !expanded,
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.brand600,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                      ),
                                      icon: Icon(
                                        expanded
                                            ? Icons.expand_less_rounded
                                            : Icons.expand_more_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        expanded
                                            ? 'Sembunyikan lesson'
                                            : 'Lihat ${mod.lessons.length} lesson',
                                        style: AppTypography.caption.copyWith(
                                          color: AppColors.brand600,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                if (expanded)
                                  _LessonPanel(
                                    lessons: mod.lessons,
                                    currentLessonId: currentLessonId,
                                    cachedIds: state.cachedLessonIds,
                                    isDark: isDark,
                                    onTap: (les) {
                                      if (les.status == 'locked') {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Selesaikan lesson sebelumnya secara berurutan di modul ini.',
                                            ),
                                          ),
                                        );
                                      } else {
                                        context.push('/lessons/${les.id}');
                                      }
                                    },
                                  ),
                              ],
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String value, String label) {
    final isSelected = _statusFilter == value;
    return InkWell(
      onTap: () => setState(() => _statusFilter = value),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.bodySm.copyWith(
              color: isSelected ? AppColors.brand600 : AppColors.slate400,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2.5,
            width: isSelected ? 30 : 0,
            decoration: BoxDecoration(
              color: AppColors.brand600,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  void _showLockedBottomSheet(
    BuildContext context,
    ModuleModel mod,
    String? prereqTitle,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? DesignTokens.surfaceDark
          : Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lock_rounded, color: AppColors.amber500),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Modul terkunci: ${mod.title}',
                    style: AppTypography.headingMd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Syarat pembukaan: selesaikan seluruh lesson wajib pada "${prereqTitle ?? 'modul prasyarat sebelumnya'}" terlebih dahulu.',
              style: AppTypography.bodyDefault.copyWith(height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathSummaryCard extends StatelessWidget {
  final LearningPathModel path;
  final bool isLocked;
  final bool isDark;

  const _PathSummaryCard({
    required this.path,
    required this.isLocked,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final statusLabel = isLocked
        ? 'Terkunci'
        : path.progressPercent == 100
            ? 'Selesai'
            : path.progressPercent > 0
                ? 'Sedang berjalan'
                : 'Tersedia';

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  path.title,
                  style: AppTypography.headingMd.copyWith(
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: statusLabel,
                color: isLocked ? AppColors.slate500 : AppColors.brand600,
                backgroundColor: isLocked
                    ? AppColors.slate100
                    : (isDark
                        ? AppColors.brand500.withValues(alpha: 0.2)
                        : AppColors.brand50),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            path.description,
            style: AppTypography.bodySm.copyWith(
              height: 1.4,
              color:
                  isDark ? DesignTokens.textSecondaryDark : AppColors.slate500,
            ),
          ),
          const SizedBox(height: 12),
          if (isLocked)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.amber500.withValues(alpha: 0.16)
                    : AppColors.amber50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? AppColors.amber500.withValues(alpha: 0.35)
                      : AppColors.amber100,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 18,
                    color: AppColors.amber600,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Selesaikan path prasyarat "${path.prerequisiteTitle}" terlebih dahulu.',
                      style: AppTypography.bodySm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            XpProgressBar(
              progress: path.progressPercent / 100.0,
              leftLabel:
                  '${path.completedLessons}/${path.totalLessons} lesson selesai',
              rightLabel: '${path.progressPercent}%',
              height: 7,
              color: AppColors.brand500,
            ),
        ],
      ),
    );
  }
}

class _LessonPanel extends StatelessWidget {
  final List<LessonModel> lessons;
  final String? currentLessonId;
  final Iterable<String> cachedIds;
  final bool isDark;
  final ValueChanged<LessonModel> onTap;

  const _LessonPanel({
    required this.lessons,
    required this.currentLessonId,
    required this.cachedIds,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final line = isDark ? DesignTokens.borderDark : AppColors.slate100;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: AppCard(
        padding: EdgeInsets.zero,
        borderRadius: 18,
        child: Column(
          children: [
            for (var i = 0; i < lessons.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 56, color: line),
              _LessonRow(
                lesson: lessons[i],
                isCurrent: lessons[i].id == currentLessonId,
                isCached: cachedIds.contains(lessons[i].id),
                isDark: isDark,
                onTap: () => onTap(lessons[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final LessonModel lesson;
  final bool isCurrent;
  final bool isCached;
  final bool isDark;
  final VoidCallback onTap;

  const _LessonRow({
    required this.lesson,
    required this.isCurrent,
    required this.isCached,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = lesson.status == 'completed';
    final locked = lesson.status == 'locked';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _LessonStatusDot(done: done, locked: locked, current: isCurrent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${lesson.position}. ${lesson.title}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        fontSize: 13.5,
                        fontWeight:
                            isCurrent ? FontWeight.w800 : FontWeight.w600,
                        color: locked
                            ? AppColors.slate400
                            : (isDark
                                ? DesignTokens.textPrimaryDark
                                : AppColors.slate800),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lesson.estimatedMinutes} menit · +${lesson.xpReward} XP${isCached ? ' · Siap offline' : ''}',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              if (!locked)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.slate400,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonStatusDot extends StatelessWidget {
  final bool done;
  final bool locked;
  final bool current;

  const _LessonStatusDot({
    required this.done,
    required this.locked,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    late final IconData icon;

    if (done) {
      bg = AppColors.emerald500;
      fg = Colors.white;
      icon = Icons.check_rounded;
    } else if (locked) {
      bg = AppColors.slate100;
      fg = AppColors.slate400;
      icon = Icons.lock_outline_rounded;
    } else if (current) {
      bg = AppColors.brand500;
      fg = Colors.white;
      icon = Icons.play_arrow_rounded;
    } else {
      bg = AppColors.brand50;
      fg = AppColors.brand600;
      icon = Icons.play_arrow_rounded;
    }

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: 17, color: fg),
    );
  }
}

class _EmptyModules extends StatelessWidget {
  final String message;
  const _EmptyModules({required this.message});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 44,
            color: AppColors.slate400,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
