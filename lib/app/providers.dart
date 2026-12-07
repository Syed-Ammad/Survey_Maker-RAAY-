import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:raay/app/app_config.dart';

/// Exposes the active backend mode (`mock` by default).
final backendModeProvider = Provider<BackendMode>(
  (ref) => AppConfig.backendMode,
);

/// Active app locale (`en` or `ur`).
final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));
