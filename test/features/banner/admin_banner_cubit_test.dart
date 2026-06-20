import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/localized_text.dart';
import 'package:sera/features/banner/data/models/banner.dart';
import 'package:sera/features/banner/domain/repositories/banner_repository.dart';
import 'package:sera/features/banner/presentation/cubit/admin_banner_cubit.dart';

// ============================================================================
// Stub Banner
// ============================================================================

Banner _stub({String id = 'b1', bool isActive = true}) => Banner(
  id: id,
  title: const LocalizedText(uz: 'Test banner', ru: 'Тест баннер'),
  subtitle: const LocalizedText(uz: 'Tavsif', ru: 'Описание'),
  imageUrl: 'https://example.com/img.jpg',
  gradientColors: const ['#C9956B', '#A87850'],
  linkType: 'product',
  linkId: 'p1',
  isActive: isActive,
  sortOrder: 0,
);

BannerInput _input() => const BannerInput(
  titleUz: 'Test',
  titleRu: 'Тест',
  subtitleUz: 'Sub',
  subtitleRu: 'Суб',
  imageUrl: 'https://example.com/img.jpg',
  gradientColors: ['#C9956B', '#A87850'],
  linkType: 'product',
  linkId: 'p1',
  isActive: true,
  sortOrder: 0,
);

// ============================================================================
// Fake repository
// ============================================================================

class _FakeBannerRepository implements BannerRepository {
  _FakeBannerRepository({this.banners = const [], this.shouldFail = false});

  final List<Banner> banners;
  final bool shouldFail;

  @override
  Future<List<Banner>> getActiveBanners() async => banners;

  @override
  Future<List<Banner>> getAllBanners() async {
    if (shouldFail) throw Exception('Tarmoq xatosi');
    return banners;
  }

  @override
  Future<Banner> createBanner(BannerInput input) async {
    if (shouldFail) throw Exception('Create xatosi');
    return _stub(id: 'new1');
  }

  @override
  Future<Banner> updateBanner(String id, BannerInput input) async {
    if (shouldFail) throw Exception('Update xatosi');
    return _stub(id: id);
  }

  @override
  Future<void> deleteBanner(String id) async {
    if (shouldFail) throw Exception('Delete xatosi');
  }
}

// ============================================================================
// Testlar
// ============================================================================

void main() {
  group('AdminBannerCubit', () {
    // ---- loadAll ----

    blocTest<AdminBannerCubit, AdminBannerState>(
      'loadAll muvaffaqiyat — AdminBannerLoaded emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(banners: [_stub()])),
      act: (c) => c.loadAll(),
      expect: () => [
        const AdminBannerLoading(),
        isA<AdminBannerLoaded>().having(
          (s) => s.banners.length,
          'banners count',
          1,
        ),
      ],
    );

    blocTest<AdminBannerCubit, AdminBannerState>(
      'loadAll xato — AdminBannerError emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(shouldFail: true)),
      act: (c) => c.loadAll(),
      expect: () => [
        const AdminBannerLoading(),
        isA<AdminBannerError>().having(
          (s) => s.message,
          'message',
          contains('xatosi'),
        ),
      ],
    );

    // ---- create ----

    blocTest<AdminBannerCubit, AdminBannerState>(
      'create muvaffaqiyat — AdminBannerSaving + AdminBannerLoaded emit qiladi',
      build: () =>
          AdminBannerCubit(_FakeBannerRepository(banners: [_stub(id: 'new1')])),
      act: (c) => c.create(_input()),
      expect: () => [
        const AdminBannerSaving(),
        const AdminBannerLoading(),
        isA<AdminBannerLoaded>(),
      ],
    );

    blocTest<AdminBannerCubit, AdminBannerState>(
      'create xato — AdminBannerSaving + AdminBannerError emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(shouldFail: true)),
      act: (c) => c.create(_input()),
      expect: () => [const AdminBannerSaving(), isA<AdminBannerError>()],
    );

    // ---- update ----

    blocTest<AdminBannerCubit, AdminBannerState>(
      'update muvaffaqiyat — AdminBannerSaving + AdminBannerLoaded emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(banners: [_stub()])),
      act: (c) => c.update('b1', _input()),
      expect: () => [
        const AdminBannerSaving(),
        const AdminBannerLoading(),
        isA<AdminBannerLoaded>(),
      ],
    );

    blocTest<AdminBannerCubit, AdminBannerState>(
      'update xato — AdminBannerError emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(shouldFail: true)),
      act: (c) => c.update('b1', _input()),
      expect: () => [const AdminBannerSaving(), isA<AdminBannerError>()],
    );

    // ---- delete ----

    blocTest<AdminBannerCubit, AdminBannerState>(
      'delete muvaffaqiyat — AdminBannerDeleting + AdminBannerLoaded emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(banners: [])),
      act: (c) => c.delete('b1'),
      expect: () => [
        const AdminBannerDeleting(),
        const AdminBannerLoading(),
        isA<AdminBannerLoaded>(),
      ],
    );

    blocTest<AdminBannerCubit, AdminBannerState>(
      'delete xato — AdminBannerError emit qiladi',
      build: () => AdminBannerCubit(_FakeBannerRepository(shouldFail: true)),
      act: (c) => c.delete('b1'),
      expect: () => [const AdminBannerDeleting(), isA<AdminBannerError>()],
    );

    // ---- initial state ----

    test('initial state — AdminBannerInitial', () {
      final cubit = AdminBannerCubit(_FakeBannerRepository());
      expect(cubit.state, const AdminBannerInitial());
      addTearDown(cubit.close);
    });
  });
}
