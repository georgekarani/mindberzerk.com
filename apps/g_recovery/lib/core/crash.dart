/// Crash and error reporting through Firebase Crashlytics.
///
/// Until this existed, G Recovery sent Analytics and nothing else, so the
/// console showed it as 100% crash-free: not because nothing crashed, but
/// because nothing was listening.
///
/// Guarded the way G Launcher's is: a phone without Google services, or a
/// Firebase that fails to start, leaves the app running and simply unreported.
/// Debug builds collect nothing, so testing never pollutes the numbers.
library;

import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'logging.dart';

abstract final class GCrash {
  static bool _ready = false;

  /// Starts Firebase and routes every uncaught error to Crashlytics.
  ///
  /// Call once, after the binding is up and before `runApp`. Never throws.
  static Future<void> start() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

      // Errors inside the framework: build, layout, paint, gestures.
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        previous?.call(details);
        crashlytics.recordFlutterFatalError(details);
      };

      // Everything else that escapes: async gaps, platform channels.
      PlatformDispatcher.instance.onError = (error, stack) {
        crashlytics.recordError(error, stack, fatal: true);
        return true;
      };
      _ready = true;
    } on Object catch (cause) {
      GLog.w('crash reporting unavailable', scope: 'boot', cause: cause);
    }
  }

  /// A handled problem worth knowing about. A no-op when reporting is off.
  static void report(Object error, StackTrace stack, {String? reason}) {
    if (!_ready) return;
    unawaited(
      FirebaseCrashlytics.instance.recordError(error, stack, reason: reason),
    );
  }
}
