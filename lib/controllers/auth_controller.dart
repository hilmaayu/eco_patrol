import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/auth_provider.dart';

// State global untuk loading/error auth
final authControllerProvider =
    StateNotifierProvider.autoDispose<AuthController, AsyncValue<void>>((ref) {
      return AuthController(ref);
    });

class AuthController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AuthController(this._ref) : super(const AsyncData(null));

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    final error = await _ref.read(authProvider).login(email, password);

    if (error == null) {
      state = const AsyncData(null);
    } else {
      state = AsyncError(error, StackTrace.current);
    }
  }

  Future<void> register(String email, String password) async {
    state = const AsyncLoading();
    final error = await _ref.read(authProvider).register(email, password);

    if (error == null) {
      state = const AsyncData(null);
    } else {
      state = AsyncError(error, StackTrace.current);
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await _ref.read(authProvider).logout();
    state = const AsyncData(null);
  }
}
