import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/extensions/localized_text_extension.dart';
import '../../../../core/models/category.dart';
import '../../../../core/router/route_names.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/category_cubit.dart';

/// Kategoriyalar sahifasi (Bottom Nav tab).
///
/// `CategoryCubit` global provider sifatida `app.dart` da ulangan va
/// `loadCategories()` allaqachon chaqirilgan.
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).categoryTitle)),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          return switch (state) {
            CategoryInitial() || CategoryLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            CategoryError(:final message) => _CategoriesError(
              message: message,
              onRetry: () => context.read<CategoryCubit>().loadCategories(),
            ),
            CategoriesLoaded(:final categories) when categories.isEmpty =>
              const _CategoriesEmpty(),
            CategoriesLoaded(:final categories) => _CategoriesGrid(
              categories: categories,
            ),
          };
        },
      ),
    );
  }
}

// ============================================================================
// Loading / Error / Empty
// ============================================================================

class _CategoriesError extends StatelessWidget {
  const _CategoriesError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: AppSizes.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppSizes.base),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesEmpty extends StatelessWidget {
  const _CategoriesEmpty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.category_outlined,
              size: 72,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              AppLocalizations.of(context).noCategories,
              style: AppTextStyles.displaySmall,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Kategoriyalar grid'i
// ============================================================================

class _CategoriesGrid extends StatelessWidget {
  const _CategoriesGrid({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSizes.base),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSizes.sm,
        mainAxisSpacing: AppSizes.sm,
        childAspectRatio: 1.4,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) => _CategoryCard(
        category: categories[index],
        onTap: () =>
            context.push('${RouteNames.category}/${categories[index].id}'),
      ),
    );
  }
}

// ============================================================================
// Kategoriya kartasi
// ============================================================================

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  /// `#RRGGBB` hex stringni `Color` ga aylantiradi.
  Color _parseColor(String hex) {
    final h = hex.trim().replaceAll('#', '');
    final full = h.length == 6 ? 'FF$h' : h;
    return Color(int.tryParse(full, radix: 16) ?? 0xFFC9956B);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _parseColor(category.color);
    final fgColor =
        ThemeData.estimateBrightnessForColor(bgColor) == Brightness.dark
        ? Colors.white
        : AppColors.textPrimary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.base),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconData(category.icon),
                size: AppSizes.xl2,
                color: fgColor,
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                category.name.localized(context),
                style: AppTextStyles.labelLarge.copyWith(color: fgColor),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Material icon nomini `IconData` ga aylantiradi.
  /// Noma'lum nom uchun fallback icon.
  IconData _iconData(String name) {
    return switch (name) {
      'spa' => Icons.spa,
      'water_drop' => Icons.water_drop,
      'nightlight' => Icons.nightlight,
      'wb_sunny' => Icons.wb_sunny,
      'face' => Icons.face,
      'favorite' => Icons.favorite,
      'star' => Icons.star,
      'local_offer' => Icons.local_offer,
      _ => Icons.category,
    };
  }
}
