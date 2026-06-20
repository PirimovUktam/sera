import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';

/// OTP kod kiritish + tasdiqlash ekrani.
///
/// Email manzili navigatsiya ma'lumoti sifatida `LoginPage` dan route `extra`
/// orqali uzatiladi va sahifa ochilganda bir marta `_email` ga saqlanadi.
/// Shu sabab keyingi `AuthError` holatlari (noto'g'ri/muddati o'tgan kod)
/// email'ni yo'qotmaydi — foydalanuvchi qayta urinib ko'ra oladi.
///
/// Muvaffaqiyatli tasdiqlanganda router redirect avtomatik `/home` ga
/// o'tkazadi (Authenticated holati).
class VerifyOtpPage extends StatefulWidget {
  const VerifyOtpPage({super.key, this.email});

  /// `LoginPage` dan route `extra` orqali kelgan email. To'g'ridan-to'g'ri
  /// navigatsiyada (deep-link) `null` bo'lishi mumkin.
  final String? email;

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  /// Email bir marta — sahifa ochilganda — saqlanadi. `AuthError` holati
  /// `OtpSent` ni almashtirsa ham bu qiymat o'zgarmaydi.
  late final String? _email;

  @override
  void initState() {
    super.initState();
    // Avval route'dan kelgan email, bo'lmasa joriy `OtpSent` holatidan
    // (fallback). Ikkalasi ham bo'lmasa — null (deep-link chegaraviy holati).
    final state = context.read<AuthCubit>().state;
    _email = widget.email ?? (state is OtpSent ? state.email : null);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = _email;
    if (email == null) return;
    context.read<AuthCubit>().verifyOtp(
      email: email,
      code: _codeController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tasdiqlash')),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              final msg = state.rateLimited
                  ? AppLocalizations.of(context).rateLimitError
                  : state.message;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(msg)));
            }
            // Authenticated holatida router redirect avtomatik /home ga
            // o'tkazadi — bu yerda navigatsiya shart emas.
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            final email = _email;
            return Padding(
              padding: const EdgeInsets.all(AppSizes.base),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tasdiqlash kodi', style: AppTextStyles.displaySmall),
                    const SizedBox(height: AppSizes.xs),
                    if (email != null)
                      Text(
                        '$email manziliga yuborilgan kodni kiriting',
                        style: AppTextStyles.bodyMedium,
                      ),
                    const SizedBox(height: AppSizes.xl),
                    TextFormField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      decoration: AppDecorations.textField(hint: '123456'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Kodni kiriting';
                        }
                        if (v.trim().length < 4) {
                          return 'Kod juda qisqa';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.xl),
                    ElevatedButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Tasdiqlash'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
