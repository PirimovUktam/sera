import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logout),
        content: const Text('Hisobdan chiqmoqchimisiz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.logout, style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      unawaited(context.read<AuthCubit>().logout());
    }
  }

  /// Til tanlash dialogi — `LocaleCubit.setLocale` ga ulangan.
  /// Tanlangan til `LocaleStore` (StorageService) orqali saqlanadi.
  Future<void> _selectLanguage(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final localeCubit = context.read<LocaleCubit>();
    final currentCode = localeCubit.state.languageCode;

    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.selectLanguage),
        children: [
          _LanguageOption(
            code: 'uz',
            label: l10n.uzbek,
            selected: currentCode == 'uz',
            onTap: () => Navigator.pop(ctx, 'uz'),
          ),
          _LanguageOption(
            code: 'ru',
            label: l10n.russian,
            selected: currentCode == 'ru',
            onTap: () => Navigator.pop(ctx, 'ru'),
          ),
        ],
      ),
    );

    if (selected != null && selected != currentCode) {
      // setLocale storage'ga saqlaydi va yangi Locale emit qiladi —
      // MaterialApp.router reaktiv yangilanadi.
      await localeCubit.setLocale(selected);
    }
  }

  /// Joriy til kodini foydalanuvchiga ko'rinadigan nomga aylantiradi.
  String _currentLanguageLabel(BuildContext context, AppLocalizations l10n) {
    final code = context.watch<LocaleCubit>().state.languageCode;
    return code == 'ru' ? l10n.russian : l10n.uzbek;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user = state is Authenticated ? state.user : null;
          return ListView(
            padding: const EdgeInsets.all(AppSizes.base),
            children: [
              // Foydalanuvchi ma'lumotlari
              if (user != null) ...[
                // Avatar placeholder — initials yoki icon
                Center(
                  child: CircleAvatar(
                    radius: AppSizes.xl2,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      user.fullName.isNotEmpty
                          ? user.fullName[0].toUpperCase()
                          : '?',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.base),
                Center(
                  child: Text(
                    user.fullName.isNotEmpty ? user.fullName : 'Foydalanuvchi',
                    style: AppTextStyles.displaySmall,
                  ),
                ),
                if (user.phone.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.xs),
                  Center(
                    child: Text(user.phone, style: AppTextStyles.bodyMedium),
                  ),
                ],
                if (user.email != null && user.email!.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.xs),
                  Center(
                    child: Text(user.email!, style: AppTextStyles.bodyMedium),
                  ),
                ],
                const SizedBox(height: AppSizes.xl2),
              ],

              // Menu elementlari
              _ProfileTile(
                icon: Icons.edit_outlined,
                label: l10n.editProfile,
                onTap: () => context.push(RouteNames.editProfile),
              ),
              _ProfileTile(
                icon: Icons.favorite_border,
                label: l10n.favorites,
                onTap: () => context.push(RouteNames.favorites),
              ),
              // Til tanlash — joriy til trailing'da ko'rsatiladi.
              _ProfileTile(
                icon: Icons.language_outlined,
                label: l10n.language,
                trailingText: _currentLanguageLabel(context, l10n),
                onTap: () => _selectLanguage(context),
              ),
              const Divider(height: AppSizes.xl),

              // Chiqish
              OutlinedButton(
                onPressed: () => _confirmLogout(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error),
                ),
                child: Text(l10n.logout),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Profil menu elementi — icon + matn + (ixtiyoriy trailing matn) + o'q.
class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(label, style: AppTextStyles.bodyLarge),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: AppSizes.xs),
          ],
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Til tanlash dialogidagi bitta variant — tanlangan bo'lsa belgi bilan.
class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SimpleDialogOption(
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
