import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/utils/validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/auth_cubit.dart';

/// Email kiritish + OTP yuborish ekrani.
/// `OtpSent` holatida `/verify` ga o'tadi.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().requestOtp(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is OtpSent) {
              context.push(RouteNames.verifyOtp, extra: state.email);
            } else if (state is AuthError) {
              final msg = state.rateLimited
                  ? AppLocalizations.of(context).rateLimitError
                  : state.message;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(msg)));
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return Padding(
              padding: const EdgeInsets.all(AppSizes.base),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sera', style: AppTextStyles.displayLarge),
                    const SizedBox(height: AppSizes.xs),
                    Text("Go'zallik sirlari", style: AppTextStyles.bodyMedium),
                    const SizedBox(height: AppSizes.xl2),
                    Text('Email manzilingiz', style: AppTextStyles.labelLarge),
                    const SizedBox(height: AppSizes.sm),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      enabled: !isLoading,
                      decoration: AppDecorations.textField(
                        hint: 'email@example.com',
                      ),
                      validator: AppValidators.email,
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
                          : const Text('Kod olish'),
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
