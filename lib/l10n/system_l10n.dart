import 'dart:ui';

import 'app_localizations.dart';

/// L10n for code that runs outside the widget tree (notification text,
/// sink status details). Resolves the current system locale on every call
/// so a locale change is picked up by the next status update.
AppLocalizations systemL10n() {
  final system = PlatformDispatcher.instance.locale;
  final match = AppLocalizations.supportedLocales.firstWhere(
    (locale) => locale.languageCode == system.languageCode,
    orElse: () => const Locale('en'),
  );
  return lookupAppLocalizations(match);
}
