import 'package:intl/intl.dart';

import '../domain/rebate_decimal.dart';

/// Number and date formatting of the supplier rebates screens: Swiss separators for the Swiss locales, the agreement
/// currency (CHF/EUR) printed before the amount.
abstract final class RebateFormat {
  /// The `intl` locale of a language code (`de`, `de-CH`, `it_IT`...): the Swiss conventions for it/de/fr, except
  /// `it-IT`, which keeps the Italian ones.
  static String intlLocale(String languageCode) {
    final List<String> tag = languageCode.split(RegExp('[-_]'));
    final String region = tag.length > 1 ? tag[1].toUpperCase() : '';
    return switch (tag.first.toLowerCase()) {
      'it' => region == 'IT' ? 'it_IT' : 'it_CH',
      'de' => 'de_CH',
      'fr' => 'fr_CH',
      _ => 'en',
    };
  }

  /// `CHF 1’234.50`, rounded half away from zero to two decimals.
  static String money(Dec value, String currency, String languageCode) {
    final NumberFormat f = NumberFormat.decimalPatternDigits(
      locale: intlLocale(languageCode),
      decimalDigits: 2,
    );
    return '$currency ${_swiss(f.format(value.round2().toDouble()))}';
  }

  /// intl's `*_CH` data groups with a plain apostrophe; the app prints `’`.
  static String _swiss(String text) => text.replaceAll("'", '’');

  /// A quantity with up to three decimals.
  static String quantity(Dec value, String languageCode) => _swiss(
    NumberFormat(
      '#,##0.###',
      intlLocale(languageCode),
    ).format(value.toDouble()),
  );

  /// `12.5%`, two decimals at most.
  static String percent(Dec value, String languageCode) =>
      '${NumberFormat('0.##', intlLocale(languageCode)).format(value.round2().toDouble())}%';

  /// `31.12.2027` (`2027-12-31` in English).
  static String date(DateTime? date, String languageCode) {
    if (date == null) {
      return '';
    }
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return languageCode.toLowerCase().startsWith('en')
        ? '$y-$m-$d'
        : '$d.$m.$y';
  }

  /// `01.01.2027 – 31.12.2027`.
  static String range(DateTime? from, DateTime? to, String languageCode) =>
      '${date(from, languageCode)} – ${date(to, languageCode)}';
}
