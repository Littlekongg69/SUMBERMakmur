import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/models/app_models.dart';
import '../../../shared/models/app_state_provider.dart';
import '../../../shared/widgets/sqlquest_widgets.dart';
import '../../certificate/domain/certificate_model.dart';
import '../../godot_battle/presentation/godot_battle_provider.dart';

/// Layar Profil dengan desain UI test-mobile3 & urutan badge terbuka lebih dulu.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showShareProfileSheet(
    BuildContext context,
    UserProfileModel user,
    int badgesCount,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Kartu Profil Publik'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCard(
              gradient: DesignTokens.heroCardGradient,
              borderRadius: 20,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage:
                        (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                            ? FileImage(File(user.avatarUrl!))
                            : null,
                    child: (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                        ? null
                        : Text(
                            user.fullName.isNotEmpty
                                ? user.fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '@${user.username}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      StatusPill(
                        label: 'Lv.${user.level} ${user.levelTitle}',
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                      ),
                      StatusPill(
                        label: '$badgesCount Badge',
                        color: Colors.amber.shade100,
                        backgroundColor: Colors.amber.withValues(alpha: 0.2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final battleHub = ref.watch(godotBattleHubProvider);
    final certificates = buildCertificates(
      modules: state.allModules,
      battleHub: battleHub,
    );
    final unlockedCertificatesCount =
        certificates.where((c) => c.isUnlocked).length;
    final user = state.user;
    final strings = state.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBorder = isDark
        ? DesignTokens.borderDark
        : AppColors.brand100.withValues(alpha: 0.7);
    final cardShadows = isDark
        ? null
        : [
            BoxShadow(
              color: const Color(0xFF95AAC4).withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ];

    // Badge terbuka ditampilkan lebih dulu agar carousel terasa hidup.
    final sortedBadges = [
      ...state.achievements.where((a) => a.isUnlocked),
      ...state.achievements.where((a) => !a.isUnlocked),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? DesignTokens.bgDark : AppColors.profileBackground,
      body: SafeArea(
        child: ScreenStateWrapper(
          state: state.simulatedState,
          emptyMessage: 'Profil belum tersedia.',
          onRetry: () => ref
              .read(appStateProvider.notifier)
              .setSimulatedState(ScreenSimulatedState.normal),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Screen Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.profileTab,
                      style: AppTypography.largeTitle.copyWith(
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate900,
                      ),
                    ),
                    Row(
                      children: [
                        _buildHeaderButton(
                          Icons.share_outlined,
                          isDark: isDark,
                          tooltip: 'Bagikan Profil',
                          onTap: () => _showShareProfileSheet(
                            context,
                            user,
                            state.unlockedBadgesCount,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildHeaderButton(
                          Icons.settings_outlined,
                          isDark: isDark,
                          tooltip: 'Pengaturan',
                          onTap: () => context.push('/settings'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. User Profile Card
                AppCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 24,
                  borderColor: cardBorder,
                  boxShadow: cardShadows,
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () => context.push('/profile/edit'),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0C162C),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.center,
                              child: (user.avatarUrl != null &&
                                      user.avatarUrl!.isNotEmpty)
                                  ? Image.file(
                                      File(user.avatarUrl!),
                                      width: 68,
                                      height: 68,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Text(
                                        user.fullName.isNotEmpty
                                            ? user.fullName[0].toUpperCase()
                                            : 'U',
                                        style: AppTypography.largeTitle.copyWith(
                                          color: Colors.white,
                                          fontSize: 26,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      user.fullName.isNotEmpty
                                          ? user.fullName[0].toUpperCase()
                                          : 'U',
                                      style: AppTypography.largeTitle.copyWith(
                                        color: Colors.white,
                                        fontSize: 26,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        user.fullName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.headingLg.copyWith(
                                          color: isDark
                                              ? DesignTokens.textPrimaryDark
                                              : AppColors.slate800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      '👋',
                                      style: TextStyle(fontSize: 18),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '@${user.username} • ${user.email}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    _buildTag(
                                      '🔥',
                                      '${user.currentStreak} Hari',
                                      isDark
                                          ? AppColors.amber500
                                              .withValues(alpha: 0.16)
                                          : AppColors.amber50,
                                      AppColors.amber600,
                                      isDark
                                          ? AppColors.amber500
                                              .withValues(alpha: 0.35)
                                          : AppColors.amber100,
                                    ),
                                    _buildTag(
                                      '★',
                                      'Lv.${user.level} ${user.levelTitle}',
                                      isDark
                                          ? AppColors.brand500
                                              .withValues(alpha: 0.16)
                                          : AppColors.brand50,
                                      AppColors.brand600,
                                      isDark
                                          ? AppColors.brand500
                                              .withValues(alpha: 0.35)
                                          : AppColors.brand200,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(
                        height: 1,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      const SizedBox(height: 14),

                      // Level & XP Progress
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.brand500.withValues(alpha: 0.18)
                                  : AppColors.brand50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.brand500.withValues(alpha: 0.35)
                                    : AppColors.brand200,
                              ),
                            ),
                            child: Text(
                              'Level ${user.level}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.brand600,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '${user.totalXp} / ${user.xpForNextLevel} XP',
                            style: AppTypography.caption.copyWith(
                              color: isDark
                                  ? DesignTokens.textSecondaryDark
                                  : AppColors.slate500,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: user.levelProgress.clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: isDark
                              ? DesignTokens.borderDark
                              : AppColors.slate100,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.brand500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Siap melanjutkan petualangan?',
                            style: AppTypography.caption.copyWith(fontSize: 10),
                          ),
                          Text(
                            strings.xpToNextLevel(
                              user.xpRemainingToNextLevel,
                              user.level + 1,
                            ),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.brand600,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3. Summary Metrics Grid (2x2)
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.15,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    _buildMetricCard(
                      Icons.menu_book_rounded,
                      '${state.totalCompletedModules}',
                      'Modul Selesai',
                      isDark
                          ? AppColors.emerald500.withValues(alpha: 0.2)
                          : AppColors.emerald50,
                      AppColors.emerald600,
                      isDark: isDark,
                    ),
                    _buildMetricCard(
                      Icons.local_fire_department_rounded,
                      '${user.longestStreak} Hari',
                      'Streak Terpanjang',
                      isDark
                          ? AppColors.indigo500.withValues(alpha: 0.2)
                          : AppColors.indigo50,
                      AppColors.indigo600,
                      isDark: isDark,
                    ),
                    _buildMetricCard(
                      Icons.star_rounded,
                      '${state.completedDailyMissionsCount}/${state.dailyMissions.length}',
                      'Misi Selesai',
                      isDark
                          ? AppColors.purple500.withValues(alpha: 0.2)
                          : AppColors.purple50,
                      AppColors.purple600,
                      isDark: isDark,
                    ),
                    _buildMetricCard(
                      Icons.timelapse_rounded,
                      '${state.accuracyPercent}%',
                      'Akurasi Rata-rata',
                      isDark
                          ? AppColors.rose500.withValues(alpha: 0.2)
                          : AppColors.rose50,
                      AppColors.rose600,
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 4. Pencapaian & Badge Card
                AppCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 24,
                  borderColor: cardBorder,
                  boxShadow: cardShadows,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Text(
                                  '🎖️',
                                  style: TextStyle(fontSize: 16),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Pencapaian & Badge',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.headingMd.copyWith(
                                      color: isDark
                                          ? DesignTokens.textPrimaryDark
                                          : AppColors.slate800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.brand500
                                            .withValues(alpha: 0.2)
                                        : AppColors.brand100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${state.unlockedBadgesCount} didapat',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.brand600,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => context.push('/achievements'),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                'Lihat Semua',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.brand600,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 124,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: sortedBadges.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            return BadgeTile(
                              achievement: sortedBadges[idx],
                              onTap: () => context.push('/achievements'),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 5. Settings Menu List Card
                AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  borderRadius: 24,
                  borderColor: cardBorder,
                  boxShadow: cardShadows,
                  child: Column(
                    children: [
                      SettingsListTile(
                        icon: Icons.workspace_premium_rounded,
                        iconBgColor: isDark
                            ? const Color(0xFFD5A631).withValues(alpha: 0.22)
                            : const Color(0xFFFBF3DC),
                        iconColor: const Color(0xFFB7841E),
                        title: 'Sertifikat Saya',
                        subtitle:
                            'Selesaikan modul & game level · nama otomatis dari profil',
                        trailing: _buildTrailingText(
                          '$unlockedCertificatesCount/${certificates.length}',
                          const Color(0xFFB7841E),
                        ),
                        onTap: () => context.push('/certificates'),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      SettingsListTile(
                        icon: Icons.bar_chart_rounded,
                        iconBgColor: isDark
                            ? AppColors.brand500.withValues(alpha: 0.2)
                            : AppColors.brand50,
                        iconColor: AppColors.brand600,
                        title: 'Peringkat (Leaderboard)',
                        subtitle:
                            'Peringkat Global #${user.rankGlobal} · ${user.totalXp} XP',
                        trailing: _buildTrailingText(
                          '#${user.rankGlobal}',
                          AppColors.brand600,
                        ),
                        onTap: () => context.push('/leaderboard'),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      SettingsListTile(
                        icon: Icons.login_rounded,
                        iconBgColor: isDark
                            ? AppColors.brand500.withValues(alpha: 0.2)
                            : AppColors.brand50,
                        iconColor: AppColors.brand600,
                        title: 'Masuk / Ganti Akun',
                        subtitle: 'Login dengan akun PostgreSQL atau daftar baru',
                        onTap: () => context.push('/login'),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      SettingsListTile(
                        icon: Icons.edit_outlined,
                        iconBgColor: isDark
                            ? AppColors.indigo500.withValues(alpha: 0.2)
                            : AppColors.indigo50,
                        iconColor: AppColors.indigo600,
                        title: 'Edit Profil',
                        subtitle: 'Ubah nama lengkap, @username, dan avatar',
                        onTap: () => context.push('/profile/edit'),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      SettingsListTile(
                        icon: Icons.notifications_active_rounded,
                        iconBgColor: isDark
                            ? AppColors.amber500.withValues(alpha: 0.2)
                            : AppColors.amber50,
                        iconColor: AppColors.amber600,
                        title: 'Pengingat Harian & Notifikasi',
                        subtitle: user.timezone,
                        trailing: _buildTrailingText(
                          user.reminderTime,
                          AppColors.brand600,
                        ),
                        onTap: () => context.push('/notifications'),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      SettingsListTile(
                        icon: Icons.lock_outline_rounded,
                        iconBgColor: isDark
                            ? AppColors.emerald500.withValues(alpha: 0.2)
                            : AppColors.emerald50,
                        iconColor: AppColors.emerald600,
                        title: 'Akun & Keamanan',
                        subtitle:
                            'Tema (${user.themeMode}), bahasa (${user.language.toUpperCase()}), privasi',
                        onTap: () => context.push('/settings'),
                      ),
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark
                            ? DesignTokens.borderDark
                            : AppColors.slate100,
                      ),
                      SettingsListTile(
                        icon: Icons.help_outline_rounded,
                        iconBgColor: isDark
                            ? AppColors.purple500.withValues(alpha: 0.2)
                            : AppColors.purple50,
                        iconColor: AppColors.purple600,
                        title: 'Pusat Bantuan & FAQ SQL Sandbox',
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              title: const Text('Pusat Bantuan SQLQuest'),
                              content: const Text(
                                '• Seluruh query dijalankan di sandbox PostgreSQL terisolasi (timeout 3 detik, maks 500 baris).\n'
                                '• Formula Level: XP_kumulatif(L) = 50 × L × (L - 1).\n'
                                '• Streak bertambah 1 kali per hari lokal saat ada learning activity valid.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Tutup'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 6. Logout & Version Footer
                Center(
                  child: Column(
                    children: [
                      TextButton(
                        onPressed: () async {
                          await ref.read(appStateProvider.notifier).logout();
                          if (context.mounted) context.go('/login');
                        },
                        child: Text(
                          'Keluar dari Akun',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.rose500,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${AppConstants.appName} v${AppConstants.appVersion}',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderButton(
    IconData icon, {
    required bool isDark,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isDark ? DesignTokens.surfaceDark : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? DesignTokens.borderDark : AppColors.slate200,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                    ),
                  ],
          ),
          child: Icon(
            icon,
            size: 20,
            color:
                isDark ? DesignTokens.textSecondaryDark : AppColors.slate600,
          ),
        ),
      ),
    );
  }

  Widget _buildTag(
    String emoji,
    String text,
    Color bg,
    Color textCol,
    Color borderCol,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderCol),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTypography.caption.copyWith(
              color: textCol,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    IconData icon,
    String value,
    String title,
    Color bg,
    Color iconColor, {
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? DesignTokens.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? DesignTokens.borderDark
              : AppColors.brand100.withValues(alpha: 0.6),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF95AAC4).withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headingMd.copyWith(
                    fontSize: 15,
                    color: isDark
                        ? DesignTokens.textPrimaryDark
                        : AppColors.slate800,
                  ),
                ),
                Text(
                  title,
                  style: AppTypography.caption.copyWith(fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrailingText(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: AppTypography.caption.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: AppColors.slate300,
        ),
      ],
    );
  }
}
