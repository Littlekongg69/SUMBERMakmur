import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/models/app_state_provider.dart';
import '../../../shared/widgets/sqlquest_widgets.dart';
import '../../godot_battle/presentation/godot_battle_provider.dart';
import '../domain/certificate_model.dart';
import 'widgets/bytebase_certificate_card.dart';

enum _CertificateFilter { all, unlocked, locked }

/// Layar daftar & pratinjau Sertifikat Penghargaan ByteBase.
/// Sertifikat Level N terbuka otomatis ketika Modul N DAN Game Level N telah selesai.
class CertificatesScreen extends ConsumerStatefulWidget {
  const CertificatesScreen({super.key});

  @override
  ConsumerState<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends ConsumerState<CertificatesScreen> {
  _CertificateFilter _filter = _CertificateFilter.all;

  void _openCertificateViewer(
    BuildContext context,
    CertificateItem cert,
    String recipientName,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    cert.certificateTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 3.0,
                child: ByteBaseCertificateCard(
                  certificate: cert,
                  recipientName: recipientName,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'Cubit (pinch) untuk memperbesar sertifikat',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final battleHub = ref.watch(godotBattleHubProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final certificates = buildCertificates(
      modules: appState.allModules,
      battleHub: battleHub,
    );
    final total = certificates.length;
    final unlockedCount = certificates.where((c) => c.isUnlocked).length;
    final ratio = total == 0 ? 0.0 : unlockedCount / total;
    final recipientName = appState.user.fullName.trim().isNotEmpty
        ? appState.user.fullName.trim()
        : appState.user.username;

    final visible = certificates.where((c) {
      switch (_filter) {
        case _CertificateFilter.all:
          return true;
        case _CertificateFilter.unlocked:
          return c.isUnlocked;
        case _CertificateFilter.locked:
          return !c.isUnlocked;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sertifikat Penghargaan'),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan progres game',
            icon: const Icon(Icons.sync_rounded),
            onPressed: () {
              ref.read(godotBattleHubProvider.notifier).refresh();
              ref.read(appStateProvider.notifier).syncFromBackend();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(godotBattleHubProvider.notifier).refresh(),
            ref.read(appStateProvider.notifier).syncFromBackend(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Ringkasan sertifikat & info nama otomatis dari profil
            AppCard(
              padding: const EdgeInsets.all(16),
              borderColor: const Color(0xFFD5A631).withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Sertifikat Diperoleh',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StatusPill(
                        label: '$unlockedCount / $total Terbuka',
                        color: const Color(0xFFB7841E),
                        backgroundColor:
                            const Color(0xFFD5A631).withValues(alpha: 0.16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  XpProgressBar(
                    progress: ratio,
                    leftLabel: '$unlockedCount dari $total sertifikat',
                    rightLabel: '${(ratio * 100).round()}%',
                    color: const Color(0xFFD5A631),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.brand500.withValues(alpha: 0.14)
                          : AppColors.brand50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.brand500.withValues(alpha: 0.3)
                            : AppColors.brand200,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.badge_outlined,
                          size: 18,
                          color: AppColors.brand600,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Nama di sertifikat otomatis dari profil: $recipientName',
                            style: AppTypography.caption.copyWith(
                              color: isDark
                                  ? DesignTokens.textPrimaryDark
                                  : AppColors.slate700,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/profile/edit'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(0, 30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Ubah',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Filter chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _filterChip('Semua ($total)', _CertificateFilter.all),
                _filterChip(
                  'Terbuka ($unlockedCount)',
                  _CertificateFilter.unlocked,
                ),
                _filterChip(
                  'Terkunci (${total - unlockedCount})',
                  _CertificateFilter.locked,
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (visible.isEmpty)
              AppCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      _filter == _CertificateFilter.unlocked
                          ? 'Belum ada sertifikat terbuka.\nSelesaikan modul dan game level yang sama untuk mendapatkannya!'
                          : 'Selamat! Semua sertifikat sudah berhasil diperoleh.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ),
                ),
              )
            else
              ...visible.map(
                (cert) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _CertificateListCard(
                    certificate: cert,
                    recipientName: recipientName,
                    onView: () =>
                        _openCertificateViewer(context, cert, recipientName),
                    onGoToLearn: () => context.go('/learn'),
                    onGoToGame: () =>
                        context.push('/game/godot-battle/${cert.level}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, _CertificateFilter value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}

class _CertificateListCard extends StatelessWidget {
  final CertificateItem certificate;
  final String recipientName;
  final VoidCallback onView;
  final VoidCallback onGoToLearn;
  final VoidCallback onGoToGame;

  const _CertificateListCard({
    required this.certificate,
    required this.recipientName,
    required this.onView,
    required this.onGoToLearn,
    required this.onGoToGame,
  });

  @override
  Widget build(BuildContext context) {
    final cert = certificate;
    final unlocked = cert.isUnlocked;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      borderColor: unlocked
          ? const Color(0xFFD5A631).withValues(alpha: 0.7)
          : (isDark ? DesignTokens.borderDark : AppColors.slate200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: unlocked
                      ? const Color(0xFFD5A631).withValues(alpha: 0.18)
                      : Colors.grey.withValues(alpha: 0.15),
                ),
                child: Icon(
                  unlocked
                      ? Icons.workspace_premium_rounded
                      : Icons.lock_outline_rounded,
                  color: unlocked ? const Color(0xFFB7841E) : Colors.grey,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cert.certificateTitle,
                      style: AppTypography.headingMd.copyWith(
                        fontSize: 15,
                        color: isDark
                            ? DesignTokens.textPrimaryDark
                            : AppColors.slate800,
                      ),
                    ),
                    Text(
                      cert.moduleTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: isDark
                            ? DesignTokens.textSecondaryDark
                            : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: unlocked ? 'Terbuka' : 'Terkunci',
                color: unlocked ? AppColors.emerald600 : Colors.grey,
                backgroundColor: unlocked
                    ? AppColors.emerald500.withValues(alpha: 0.14)
                    : Colors.grey.withValues(alpha: 0.12),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Syarat checklist: Modul N & Game Level N
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _RequirementChip(
                label: 'Modul ${cert.level}',
                done: cert.moduleCompleted,
                onTap: onGoToLearn,
              ),
              _RequirementChip(
                label: 'Game Level ${cert.level}',
                done: cert.gameCompleted,
                onTap: onGoToGame,
              ),
            ],
          ),

          if (unlocked) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onView,
              child: ByteBaseCertificateCard(
                certificate: cert,
                recipientName: recipientName,
                showBorderShadow: false,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onView,
                icon: const Icon(Icons.visibility_rounded, size: 18),
                label: const Text('Lihat Sertifikat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16538A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              'Selesaikan Modul ${cert.level} dan menangkan Game Level ${cert.level} untuk membuka sertifikat ini.',
              style: AppTypography.caption.copyWith(
                color: isDark
                    ? DesignTokens.textSecondaryDark
                    : AppColors.slate500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RequirementChip extends StatelessWidget {
  final String label;
  final bool done;
  final VoidCallback onTap;

  const _RequirementChip({
    required this.label,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.emerald600 : AppColors.amber600;
    return InkWell(
      onTap: done ? null : onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 5),
            Text(
              done ? '$label · Selesai' : '$label · Belum selesai',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
