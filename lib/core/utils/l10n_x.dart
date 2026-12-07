import 'package:flutter/widgets.dart';
import 'package:raay/l10n/app_localizations.dart';

/// Shorthand accessor for generated [AppLocalizations].
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
