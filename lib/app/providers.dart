import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raay/app/app_config.dart';
import 'package:raay/data/models/models.dart';
import 'package:raay/data/repositories/firebase/firebase_auth_repository.dart';
import 'package:raay/data/repositories/mock/mock_repositories.dart';
import 'package:raay/data/repositories/mock/mock_store.dart';
import 'package:raay/data/repositories/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden at startup in `main.dart` with an initialized instance.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// Exposes the active backend mode (`mock` by default).
final backendModeProvider = Provider<BackendMode>(
  (ref) => AppConfig.backendMode,
);

/// Active app locale (`en` or `ur`).
final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));

/// Active theme mode (`light`, `dark`, or `system`).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

/// Shared mock store backing all mock repositories.
final mockStoreProvider = Provider<MockStore>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final store = MockStore(prefs: prefs)..ensureInitialized();
  ref.onDispose(store.dispose);
  return store;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final mode = ref.watch(backendModeProvider);
  final store = ref.watch(mockStoreProvider);
  if (mode == BackendMode.firebase) {
    return FirebaseAuthRepository(store);
  }
  return MockAuthRepository(store);
});

final surveyRepositoryProvider = Provider<SurveyRepository>((ref) {
  return MockSurveyRepository(ref.watch(mockStoreProvider));
});

final responseRepositoryProvider = Provider<ResponseRepository>((ref) {
  return MockResponseRepository(ref.watch(mockStoreProvider));
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return MockWalletRepository(ref.watch(mockStoreProvider));
});

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  return MockTemplateRepository();
});

final shareRepositoryProvider = Provider<ShareRepository>((ref) {
  return MockShareRepository(ref.watch(mockStoreProvider));
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return MockAiRepository();
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return MockNotificationRepository(ref.watch(mockStoreProvider));
});

/// Reactive current user stream + initial value.
final currentUserProvider = StreamProvider<AppUser?>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  yield repo.currentUser;
  yield* repo.watchUser();
});

/// Bump to trigger data refreshes after mutations.
final dataVersionProvider = StateProvider<int>((ref) => 0);
