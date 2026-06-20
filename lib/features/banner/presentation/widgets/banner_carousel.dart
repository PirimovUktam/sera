import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/localized_text_extension.dart';
import '../../../../core/router/route_names.dart';
import '../../data/models/banner.dart';
import '../cubit/banner_cubit.dart';

/// Bosh sahifadagi avtomatik aylanib turuvchi banner karuseli.
///
/// Spec:
/// - PageView.builder + Timer.periodic 5s
/// - Gradient overlay (matn o'qilishi uchun pastdan tepaga qora)
/// - Pastki markazda dot-indikator
/// - Chap/o'ng strelka tugmalari (kichik, yarim shaffof)
/// - Slide bosilganda linkType bo'yicha navigatsiya
/// - Bo'sh / xato holatda butun widget yashiriladi
class BannerCarousel extends StatelessWidget {
  const BannerCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannerCubit, BannerState>(
      buildWhen: (p, n) =>
          p.runtimeType != n.runtimeType ||
          (n is BannerLoaded && p is BannerLoaded && p.banners != n.banners),
      builder: (context, state) {
        if (state is BannerLoaded && state.banners.isNotEmpty) {
          return _Carousel(banners: state.banners);
        }
        // Initial / loading / error / empty — bannerni ko'rsatmaymiz.
        return const SizedBox.shrink();
      },
    );
  }
}

class _Carousel extends StatefulWidget {
  const _Carousel({required this.banners});

  final List<Banner> banners;

  @override
  State<_Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<_Carousel> {
  static const Duration _autoScrollInterval = Duration(seconds: 5);
  static const Duration _slideDuration = Duration(milliseconds: 600);
  static const Curve _slideCurve = Cubic(0.4, 0, 0.2, 1);

  late final PageController _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    if (widget.banners.length < 2) return;
    _timer = Timer.periodic(_autoScrollInterval, (_) => _next());
  }

  void _resetTimer() {
    _timer?.cancel();
    _startAutoScroll();
  }

  void _next() {
    if (!_controller.hasClients) return;
    final nextIndex = (_index + 1) % widget.banners.length;
    unawaited(
      _controller.animateToPage(
        nextIndex,
        duration: _slideDuration,
        curve: _slideCurve,
      ),
    );
  }

  void _prev() {
    if (!_controller.hasClients) return;
    final prevIndex =
        (_index - 1 + widget.banners.length) % widget.banners.length;
    unawaited(
      _controller.animateToPage(
        prevIndex,
        duration: _slideDuration,
        curve: _slideCurve,
      ),
    );
  }

  Future<void> _onTapBanner(Banner banner) async {
    switch (banner.linkType) {
      case 'product':
        if (banner.linkId != null) {
          unawaited(context.push('${RouteNames.product}/${banner.linkId}'));
        }
        break;
      case 'category':
        if (banner.linkId != null) {
          unawaited(context.push('${RouteNames.category}/${banner.linkId}'));
        }
        break;
      case 'url':
        final url = banner.linkUrl;
        if (url != null && url.isNotEmpty) {
          final uri = Uri.tryParse(url);
          if (uri != null) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 600;
    final height = isTablet ? 300.0 : 200.0;

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => _BannerSlide(
              banner: widget.banners[i],
              onTap: () => _onTapBanner(widget.banners[i]),
            ),
          ),
          if (widget.banners.length > 1) ...[
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
                child: Row(
                  children: [
                    _ArrowButton(
                      icon: Icons.chevron_left,
                      onTap: () {
                        _prev();
                        _resetTimer();
                      },
                    ),
                    const Spacer(),
                    _ArrowButton(
                      icon: Icons.chevron_right,
                      onTap: () {
                        _next();
                        _resetTimer();
                      },
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSizes.md,
              child: _DotsIndicator(
                count: widget.banners.length,
                activeIndex: _index,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BannerSlide extends StatelessWidget {
  const _BannerSlide({required this.banner, required this.onTap});

  final Banner banner;
  final VoidCallback onTap;

  static const _defaultGradient = [AppColors.primary, AppColors.primaryDark];

  Color _parseHex(String hex) {
    var h = hex.trim().replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    final v = int.tryParse(h, radix: 16) ?? 0xFFC9956B;
    return Color(v);
  }

  List<Color> _gradientColors() {
    if (banner.gradientColors.isEmpty) return _defaultGradient;
    final parsed = banner.gradientColors.map(_parseHex).toList(growable: false);
    if (parsed.length == 1) return [parsed.first, parsed.first];
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    final title = banner.title.localized(context);
    final subtitle = banner.subtitle.localized(context);
    final colors = _gradientColors();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.base),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        child: GestureDetector(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Gradient fon (default — primary)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
                  ),
                ),
              ),
              // Rasm
              if (banner.imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: banner.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                ),
              // Pastdan tepaga qora gradient — matn o'qilishi uchun
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xCC000000), Color(0x00000000)],
                    stops: [0.0, 0.7],
                  ),
                ),
              ),
              // Matn va tugma
              Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.displayMedium.copyWith(
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.md),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.small),
                          onTap: onTap,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.base,
                              vertical: AppSizes.sm,
                            ),
                            child: Text(
                              "Ko'rish  →",
                              style: AppTextStyles.labelLarge.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.25),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  static const _animDuration = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: _animDuration,
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == activeIndex ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == activeIndex
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
