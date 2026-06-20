import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sera/core/models/address.dart';
import 'package:sera/features/auth/data/models/user.dart';
import 'package:sera/features/auth/domain/repositories/auth_repository.dart';
import 'package:sera/features/auth/presentation/cubit/auth_cubit.dart';

/// H1 regression — `AuthCubit` Supabase auth state stream'iga reaksiya qiladi.
///
/// Token muddati tugashi / tashqi signOut / token yangilanishi — barchasi
/// `authStateChanges()` stream'i orqali keladi va AuthCubit holatini
/// sinxronlaydi (polling yo'q, dublikat listener yo'q, memory leak yo'q).

User _user(String id) => User(
  id: id,
  fullName: 'Test',
  email: 'test@example.com',
  phone: '',
  avatar: null,
  addresses: const <Address>[],
  isAdmin: false,
  createdAt: '2026-01-01T00:00:00Z',
);

/// Fake repository — auth state stream'ini test boshqaradi.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({User? initialUser}) : _currentUser = initialUser;

  final _controller = StreamController<User?>.broadcast();
  User? _currentUser;

  /// Test stream'ga event qo'shadi (signedIn / signedOut / tokenRefreshed).
  void emitAuthChange(User? user) => _controller.add(user);

  @override
  Stream<User?> authStateChanges() => _controller.stream;

  @override
  Future<User?> getCurrentUser() async => _currentUser;

  @override
  Future<void> requestOtp(String email) async {}

  @override
  Future<User> verifyOtp({required String email, required String code}) async {
    final u = _user('verified');
    _currentUser = u;
    return u;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<User> updateProfile({required String fullName, String? phone}) async {
    final updated = _user(fullName);
    _currentUser = updated;
    return updated;
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  group('AuthCubit — H1 auth state stream', () {
    test('stream signedIn (user) → Authenticated emit qiladi', () async {
      final repo = _FakeAuthRepository();
      final cubit = AuthCubit(repo);
      addTearDown(() async {
        await cubit.close();
        await repo.dispose();
      });

      final expectation = expectLater(
        cubit.stream,
        emits(isA<Authenticated>()),
      );

      repo.emitAuthChange(_user('u1'));
      await expectation;
    });

    test(
      'Authenticated holatda stream null (signedOut) → Unauthenticated',
      () async {
        final repo = _FakeAuthRepository(initialUser: _user('u1'));
        final cubit = AuthCubit(repo);
        addTearDown(() async {
          await cubit.close();
          await repo.dispose();
        });

        // Avval Authenticated holatga keltiramiz.
        await cubit.checkAuth();
        expect(cubit.state, isA<Authenticated>());

        // Tashqi signOut / token expiry — stream null emit qiladi.
        final expectation = expectLater(
          cubit.stream,
          emits(isA<Unauthenticated>()),
        );
        repo.emitAuthChange(null);
        await expectation;
      },
    );

    test('AuthInitial holatda stream null oqim holatini buzmaydi', () async {
      final repo = _FakeAuthRepository();
      final cubit = AuthCubit(repo);
      addTearDown(() async {
        await cubit.close();
        await repo.dispose();
      });

      // Boshlang'ich holat — AuthInitial. Stream null kelsa, biz
      // Unauthenticated emit QILMAYMIZ (faqat Authenticated dan o'tganda).
      repo.emitAuthChange(null);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<AuthInitial>());
    });

    test('OtpSent oqim holati stream null bilan buzilmaydi', () async {
      final repo = _FakeAuthRepository();
      final cubit = AuthCubit(repo);
      addTearDown(() async {
        await cubit.close();
        await repo.dispose();
      });

      await cubit.requestOtp('test@example.com');
      expect(cubit.state, isA<OtpSent>());

      // OTP kiritish davomida foydalanuvchi hali authenticated emas —
      // stream null event OtpSent ni buzmasligi kerak.
      repo.emitAuthChange(null);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<OtpSent>());
    });

    test(
      'close() stream subscription ni bekor qiladi (memory leak yo\'q)',
      () async {
        final repo = _FakeAuthRepository();
        final cubit = AuthCubit(repo);

        await cubit.close();

        // close() dan keyin stream event AuthCubit'ga ta'sir qilmaydi
        // (isClosed guard + subscription cancel). Xato bo'lmasligi kerak.
        repo.emitAuthChange(_user('u1'));
        await Future<void>.delayed(Duration.zero);

        await repo.dispose();
      },
    );
  });
}
