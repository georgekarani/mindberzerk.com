/// Google Play's rating sheet, asked at the moment G VPN has just worked.
///
/// Most of the listing's low ratings are about the old template build that
/// could not connect. People on the rebuilt app rarely rate it, because
/// nothing asks. This asks the way Play allows: the in-app review sheet, which
/// Play itself rations and which never leaves the app.
///
/// When, all of these:
///   * at least [kReviewGoodSessions] sessions that stayed connected for
///     [kReviewSessionLength] or longer, so the user has seen it work;
///   * the VPN has just connected again, which is the moment it works;
///   * the app is still in front [kReviewSettle] later;
///   * never within [kReviewGap] of the last ask.
///
/// No pre-question about whether they like the app and no star picker of our
/// own: Play forbids gating the sheet on sentiment.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kReviewGoodSessions = 3;
const kReviewSessionLength = Duration(minutes: 2);
const kReviewSettle = Duration(seconds: 4);
const kReviewGap = Duration(days: 120);

const _key = 'review.record.v1';

abstract final class ReviewPrompt {
  static Timer? _settle;

  /// A session ended. Long enough ones count towards asking.
  static Future<void> sessionEnded(Duration length) async {
    if (length < kReviewSessionLength) return;
    final prefs = await SharedPreferences.getInstance();
    final r = _read(prefs);
    await _write(prefs, good: r.good + 1, askedAt: r.askedAt);
  }

  /// The VPN just connected. Asks a few seconds later, if it is due.
  static Future<void> connected() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final prefs = await SharedPreferences.getInstance();
    if (!_due(_read(prefs))) return;
    _settle?.cancel();
    _settle = Timer(kReviewSettle, _ask);
  }

  static Future<void> _ask() async {
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    try {
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      final prefs = await SharedPreferences.getInstance();
      final r = _read(prefs);
      if (!_due(r)) return;
      // Recorded BEFORE the request: Play does not say whether it showed the
      // sheet, and this must not retry into Play's quota.
      await _write(prefs, good: 0, askedAt: DateTime.now());
      await review.requestReview();
    } catch (e) {
      debugPrint('Review prompt unavailable: $e');
    }
  }

  static bool _due(({int good, DateTime? askedAt}) r) =>
      r.good >= kReviewGoodSessions &&
      (r.askedAt == null || DateTime.now().difference(r.askedAt!) >= kReviewGap);

  static ({int good, DateTime? askedAt}) _read(SharedPreferences prefs) {
    try {
      final raw = prefs.getString(_key);
      if (raw == null) return (good: 0, askedAt: null);
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final at = m['askedAt'] as String?;
      return (
        good: m['good'] as int? ?? 0,
        askedAt: at == null ? null : DateTime.tryParse(at),
      );
    } catch (_) {
      // A corrupt record starts a fresh count, never an immediate ask.
      return (good: 0, askedAt: null);
    }
  }

  static Future<void> _write(
    SharedPreferences prefs, {
    required int good,
    DateTime? askedAt,
  }) =>
      prefs.setString(
        _key,
        jsonEncode({
          'good': good,
          if (askedAt != null) 'askedAt': askedAt.toIso8601String(),
        }),
      );
}
