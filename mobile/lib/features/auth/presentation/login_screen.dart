import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../shared/models/app_state_provider.dart';
import '../../../shared/widgets/sqlquest_widgets.dart';
import '../../godot_battle/presentation/godot_battle_provider.dart';

/// Layar Login SQLQuest yang terhubung langsung ke Next.js Backend (`POST /api/auth/login`)
/// dengan penyimpanan JWT access & refresh token.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _errorMsg;
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMsg = null;
      _isLoading = true;
    });

    final err = await ref.read(appStateProvider.notifier).login(
          email: _emailCtrl.text,
          password: _passCtrl.text,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (err != null) {
      setState(() => _errorMsg = err);
      return;
    }

    // Refresh progress Godot SQL Battle untuk user yang baru login
    ref.read(godotBattleHubProvider.notifier).refresh();

    final user = ref.read(appStateProvider).user;
    if (!user.hasCompletedOnboarding) {
      context.go('/onboarding');
    } else {
      context.go('/home');
    }
  }

  Future<void> _handleGoogleSignIn() async {
    await ref.read(appStateProvider.notifier).loginWithGoogle();
    if (!mounted) return;
    ref.read(godotBattleHubProvider.notifier).refresh();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canPop = context.canPop();

    return Scaffold(
      backgroundColor: isDark ? DesignTokens.bgDark : AppColors.background,
      appBar: canPop
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: isDark ? Colors.white : AppColors.slate800,
                ),
                onPressed: () => context.pop(),
              ),
              title: Text(
                'Masuk Akun',
                style: AppTypography.headingMd.copyWith(
                  color: isDark ? Colors.white : AppColors.slate900,
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: DesignTokens.heroCardGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brand500.withValues(alpha: 0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.storage_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SQLQuest · ByteBase',
                              style: AppTypography.headingLg.copyWith(
                                color: isDark
                                    ? DesignTokens.textPrimaryDark
                                    : AppColors.slate900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Masuk untuk sinkronisasi XP, Level & Godot Battle',
                              style: AppTypography.caption.copyWith(
                                color: isDark
                                    ? DesignTokens.textSecondaryDark
                                    : AppColors.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  AppCard(
                    padding: const EdgeInsets.all(20),
                    borderRadius: 24,
                    borderColor:
                        isDark ? DesignTokens.borderDark : AppColors.brand100,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_errorMsg != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.rose500.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    AppColors.rose500.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              _errorMsg!,
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.rose500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        Text(
                          'Email atau Username',
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? DesignTokens.textPrimaryDark
                                : AppColors.slate700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            hintText: 'nama@email.com atau username',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Password',
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? DesignTokens.textPrimaryDark
                                : AppColors.slate700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          onSubmitted: (_) => _submitLogin(),
                          decoration: InputDecoration(
                            hintText: 'Minimal 8 karakter',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => context.push('/forgot-password'),
                            child: const Text('Lupa Password?'),
                          ),
                        ),
                        const SizedBox(height: 4),
                        PrimaryActionButton(
                          label: 'Masuk Sekarang',
                          icon: Icons.login_rounded,
                          isLoading: _isLoading,
                          onPressed: _submitLogin,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: _handleGoogleSignIn,
                            icon: const Icon(Icons.g_mobiledata_rounded,
                                size: 28),
                            label: const Text('Lanjutkan dengan Google'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun?',
                        style: AppTypography.bodySm,
                      ),
                      TextButton(
                        onPressed: () => context.push('/register'),
                        child: const Text('Daftar Sekarang'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
