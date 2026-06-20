import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

/// Profil tahrirlash sahifasi.
///
/// Foydalanuvchi to'liq ismini (majburiy) va telefon raqamini (ixtiyoriy)
/// o'zgartira oladi. Saqlashda `AuthCubit.updateProfile` chaqiriladi —
/// Supabase `auth.users.userMetadata` ga yoziladi.
///
/// Holat mashinalari:
///   `ProfileUpdating` → loading (forma + tugma disabled)
///   `ProfileUpdated`  → success SnackBar + orqaga navigatsiya
///   `ProfileUpdateError` → error SnackBar (forma qayta faol)
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  /// Forma bir marta — mavjud foydalanuvchi ma'lumotlari bilan — to'ldiriladi.
  bool _initialized = false;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  /// Mavjud foydalanuvchi ma'lumotlarini forma maydonlariga yozadi.
  /// `initState` da `context.read` xavfsiz, lekin `didChangeDependencies`
  /// ham ishlaydi — bir martali shart bilan qo'shimcha rebuild yo'q.
  void _initFields(BuildContext context) {
    if (_initialized) return;
    _initialized = true;
    final auth = context.read<AuthCubit>().state;
    if (auth is Authenticated) {
      _fullNameCtrl.text = auth.user.fullName;
      _phoneCtrl.text = auth.user.phone;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().updateProfile(
      fullName: _fullNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    _initFields(context);
    final l10n = AppLocalizations.of(context);

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
          // Muvaffaqiyatdan keyin orqaga qaytamiz.
          if (context.mounted) Navigator.of(context).pop();
        } else if (state is ProfileUpdateError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final isLoading = state is ProfileUpdating;
          return Scaffold(
            appBar: AppBar(title: Text(l10n.editProfile)),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.base),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ---- To'liq ism ----
                      Text(l10n.fullName, style: AppTextStyles.labelLarge),
                      const SizedBox(height: AppSizes.sm),
                      TextFormField(
                        controller: _fullNameCtrl,
                        enabled: !isLoading,
                        textCapitalization: TextCapitalization.words,
                        decoration: AppDecorations.textField(
                          hint: l10n.fullName,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            AppValidators.required(v, l10n.fullName),
                      ),
                      const SizedBox(height: AppSizes.xl),

                      // ---- Telefon (ixtiyoriy) ----
                      Text(l10n.phone, style: AppTextStyles.labelLarge),
                      const SizedBox(height: AppSizes.sm),
                      TextFormField(
                        controller: _phoneCtrl,
                        enabled: !isLoading,
                        keyboardType: TextInputType.phone,
                        decoration: AppDecorations.textField(
                          hint: '+998901234567',
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          // Telefon ixtiyoriy — bo'sh bo'lsa validatsiya yo'q.
                          if (v == null || v.trim().isEmpty) return null;
                          return AppValidators.phone(v.trim());
                        },
                      ),
                      const SizedBox(height: AppSizes.xl2),

                      // ---- Saqlash tugmasi ----
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _save,
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.surface,
                                  ),
                                )
                              : Text(l10n.save),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
