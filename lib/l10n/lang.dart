import 'package:flutter/widgets.dart';

enum Lang {
  ms('ms', 'Bahasa Melayu', 'Gunakan aplikasi dalam Bahasa Melayu'),
  en('en', 'English', 'Use the app in English');

  const Lang(this.code, this.nativeName, this.nativeDescription);

  final String code;

  /// Name and description are always shown in the language itself.
  final String nativeName;
  final String nativeDescription;

  Locale get locale => Locale(code);

  static Lang fromCode(String? code) =>
      Lang.values.firstWhere((l) => l.code == code, orElse: () => Lang.ms);
}

/// A piece of game content (cases, achievements, missions) in both languages.
/// Interface text lives in the ARB files under lib/l10n instead.
class L {
  const L(this.ms, this.en);

  final String ms;
  final String en;

  String of(Lang lang) => lang == Lang.ms ? ms : en;
}
