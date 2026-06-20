import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  // Race holatini oldini olish uchun: agar checkAuth() splash mount bo'lishidan
  // OLDIN tugagan bo'lsa, BlocListener trigger bo'lmaydi. Shuning uchun birinchi
  // frame'dan keyin joriy holatni ham tekshiramiz.
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeNavigate(context.read<AuthCubit>().state);
    });
  }

  void _maybeNavigate(AuthState state) {
    if (_navigated || !mounted) return;
    if (state is Authenticated) {
      _navigated = true;
      context.go(RouteNames.home);
    } else if (state is Unauthenticated || state is AuthError) {
      _navigated = true;
      context.go(RouteNames.login);
    }
    // AuthInitial / AuthLoading — holat hali aniq emas, kutamiz.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AuthCubit, AuthState>(
      listener: (_, state) => _maybeNavigate(state),
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10n.appName, style: AppTextStyles.displayLarge),
              const SizedBox(height: 8),
              Text(l10n.appSlogan, style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
