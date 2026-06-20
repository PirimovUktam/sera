import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Banner;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../banner/data/models/banner.dart';
import '../../../banner/presentation/cubit/admin_banner_cubit.dart';

/// Admin: bannerlar ro'yxati.
/// Ro'yxat Banner modellarini ko'rsatadi: rasm preview, sarlavha, holat.
/// FAB orqali yangi banner qo'shish mumkin.
class AdminBannersPage extends StatefulWidget {
  const AdminBannersPage({super.key});

  @override
  State<AdminBannersPage> createState() => _AdminBannersPageState();
}

class _AdminBannersPageState extends State<AdminBannersPage> {
  @override
  void initState() {
    super.initState();
    // AdminBannerCubit route darajasida yaratilayotganda loadAll() chaqiriladi.
    // Agar state hali loaded bo'lmagan bo'lsa, qayta yuklaymiz.
    final s = context.read<AdminBannerCubit>().state;
    if (s is AdminBannerInitial) {
      context.read<AdminBannerCubit>().loadAll();
    }
  }

  Future<void> _confirmDelete(BuildContext context, Banner b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bannerni o\'chirish'),
        content: Text("\"${b.title.uz}\" o'chirilsinmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AdminBannerCubit>().delete(b.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bannerlar')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('${RouteNames.adminBanners}/new'),
        icon: const Icon(Icons.add),
        label: const Text("Qo'shish"),
      ),
      body: BlocBuilder<AdminBannerCubit, AdminBannerState>(
        builder: (context, state) {
          if (state is AdminBannerLoading ||
              state is AdminBannerInitial ||
              state is AdminBannerDeleting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is AdminBannerError) {
            return Center(child: Text(state.message));
          }
          final banners = state is AdminBannerLoaded
              ? state.banners
              : <Banner>[];
          if (banners.isEmpty) {
            return const Center(child: Text('Bannerlar yo\'q'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSizes.base),
            itemCount: banners.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSizes.md),
            itemBuilder: (_, i) {
              final b = banners[i];
              return _BannerListTile(
                banner: b,
                onEdit: () =>
                    context.push('${RouteNames.adminBanners}/${b.id}'),
                onDelete: () => _confirmDelete(context, b),
              );
            },
          );
        },
      ),
    );
  }
}

class _BannerListTile extends StatelessWidget {
  const _BannerListTile({
    required this.banner,
    required this.onEdit,
    required this.onDelete,
  });

  final Banner banner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.large),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: banner.imageUrl.isEmpty
                      ? Container(color: AppColors.surfaceAlt)
                      : CachedNetworkImage(
                          imageUrl: banner.imageUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) =>
                              Container(color: AppColors.surfaceAlt),
                        ),
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      banner.title.uz,
                      style: AppTextStyles.displaySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: banner.isActive
                                ? AppColors.success
                                : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: AppSizes.xs),
                        Text(
                          banner.isActive ? 'Faol' : 'Nofaol',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: AppColors.error,
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
