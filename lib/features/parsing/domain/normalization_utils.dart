import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Utilities for normalizing text, parsing amounts, dates, and handling masked numbers.
class NormalizationUtils {
  NormalizationUtils._();

  /// Cleans up whitespace, CRLF, and non-breaking spaces.
  static String normalizeText(String raw) {
    return raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll('\u00A0', ' ')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();
  }

  /// Parses an amount string (e.g., "1,250.50", "ETB 500.00", "35.00 Birr")
  /// into integer minor currency units (cents), e.g. 125050.
  static int? parseAmountToMinor(String text) {
    final clean = text
        .replaceAll(RegExp(r'[^\d.,]'), '')
        .replaceAll(',', '')
        .trim();
    if (clean.isEmpty) return null;

    final parsed = double.tryParse(clean);
    if (parsed == null) return null;
    return (parsed * 100).round();
  }

  /// Extracts amount from a labeled pattern like:
  /// "ETB 500.00", "Birr 50.00", "50.00 Birr", "1,250.00"
  static int? extractAmountWithRegex(String text, RegExp pattern, [int groupIndex = 1]) {
    final match = pattern.firstMatch(text);
    if (match != null && match.groupCount >= groupIndex) {
      final value = match.group(groupIndex);
      if (value != null) {
        return parseAmountToMinor(value);
      }
    }
    return null;
  }

  /// Parses various date & time formats commonly found in Ethiopian SMS messages.
  /// Formats:
  /// - `2026-11-20 14:30:15`
  /// - `22/11/2026 at 11:20:45`
  /// - `22/11/2026 15:10:02`
  /// - `22/11/2026 10:30`
  static DateTime? parseDateTime(String text) {
    var cleaned = text.replaceAll(' at ', ' ').trim();

    // Some banks write a 12-hour clock: "08/07/2026 at 05:31:40 PM". The
    // meridiem is stripped here and applied after the digits are read,
    // because every pattern below expects a 24-hour figure.
    final meridiemPattern = RegExp(r'\b([AaPp])\.?[Mm]\.?\b');
    final meridiem = meridiemPattern.firstMatch(cleaned)?.group(1)?.toUpperCase();
    if (meridiem != null) {
      cleaned = cleaned.replaceAll(meridiemPattern, '').trim();
    }

    int applyMeridiem(int hour) {
      if (meridiem == null) return hour;
      if (meridiem == 'A') return hour == 12 ? 0 : hour;
      return hour == 12 ? 12 : hour + 12;
    }

    // Try standard ISO first: YYYY-MM-DD HH:mm:ss
    final isoMatch = RegExp(
      r'(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?',
    ).firstMatch(cleaned);

    if (isoMatch != null) {
      final year = int.parse(isoMatch.group(1)!);
      final month = int.parse(isoMatch.group(2)!);
      final day = int.parse(isoMatch.group(3)!);
      final hour = applyMeridiem(
        isoMatch.group(4) != null ? int.parse(isoMatch.group(4)!) : 0,
      );
      final minute = isoMatch.group(5) != null ? int.parse(isoMatch.group(5)!) : 0;
      final second = isoMatch.group(6) != null ? int.parse(isoMatch.group(6)!) : 0;
      // Local, not UTC: providers write the time where the customer is, with
      // no zone marker. Treating it as UTC would shift every transaction by
      // the offset once it is displayed.
      return DateTime(year, month, day, hour, minute, second);
    }

    // Ethiopian bank format, with either separator and a two- or four-digit
    // year: 22/11/2026, 24-11-2026 and 20/11/26 all appear in real messages.
    final dmyMatch = RegExp(
      r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?',
    ).firstMatch(cleaned);

    if (dmyMatch != null) {
      final day = int.parse(dmyMatch.group(1)!);
      final month = int.parse(dmyMatch.group(2)!);
      final rawYear = int.parse(dmyMatch.group(3)!);
      // A two-digit year is this century: these are transaction notices, not
      // historical records.
      final year = rawYear < 100 ? 2000 + rawYear : rawYear;
      final hour = applyMeridiem(
        dmyMatch.group(4) != null ? int.parse(dmyMatch.group(4)!) : 0,
      );
      final minute = dmyMatch.group(5) != null ? int.parse(dmyMatch.group(5)!) : 0;
      final second = dmyMatch.group(6) != null ? int.parse(dmyMatch.group(6)!) : 0;
      return DateTime(year, month, day, hour, minute, second);
    }

    return null;
  }

  /// Ensures phone numbers are masked properly.
  /// If already masked like `2519****1234` or `+2519****1234`, keeps it intact.
  /// If unmasked, masks the middle digits e.g. `251911223344` -> `2519****3344`.
  static String maskPhoneNumber(String phone) {
    final trimmed = phone.trim();
    if (trimmed.contains('*')) {
      return trimmed;
    }

    // Mask standard 9 to 12 digit phone numbers
    final digits = trimmed.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.length >= 9) {
      final prefix = digits.substring(0, 4);
      final suffix = digits.substring(digits.length - 4);
      return '$prefix****$suffix';
    }
    return trimmed;
  }

  /// Generates a SHA-256 fingerprint for deduplication (FR-09).
  static String generateFingerprint(
    String? sender,
    DateTime receivedAt,
    String rawBody,
  ) {
    final normalized = normalizeText(rawBody);
    final key = '${sender ?? ''}|${receivedAt.millisecondsSinceEpoch}|$normalized';
    return sha256.convert(utf8.encode(key)).toString();
  }
}
