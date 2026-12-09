import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Color;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/effective_theme.dart';
import '../engine/theme_spec.dart' show ShellKind;

/// Notification badges: how many live notifications each app has.
///
/// ─── WHY A METHOD CHANNEL AND NOT PIGEON ────────────────────────────────────
///
/// Everything else native goes through Pigeon. This does not, and the reason is
/// written at length in `NotificationBadges.kt`: a badge feature wants a "dot
/// or count or none" enum, Pigeon numbers enums positionally, and a third enum
/// in `launcher_api.dart` renumbers every class in a codec that a shipped APK
/// already agrees on. `pack_api.dart` is a separate schema for exactly this
/// reason. A plain channel needs no schema and cannot shift anything.
///
/// ─── THE KEY IS PACKAGE PLUS USER, NOT PACKAGE ──────────────────────────────
///
/// A work-profile app is a separate [AppEntry] with the SAME package name, so
/// counts keyed on package alone would put the work chat's unread number on the
/// personal one. Native keys on `packageName#userSerial` and [badgeFor] below
/// composes the same string from the entry.
const _channel = MethodChannel('g_launcher/notifications');

/// Live counts, keyed `packageName#userSerial`.
///
/// Empty until the user grants notification access, and empty again the moment
/// they revoke it: the service publishes an empty map on disconnect rather than
/// leaving the last numbers on screen, because every one of them is by then a
/// claim it cannot support.
/// Where pushed status icons go: set by [StatusIconsNotifier] while it lives.
void Function(Object? raw)? _statusIconsSink;

final badgeCountsProvider = NotifierProvider<BadgeCounts, Map<String, int>>(
  BadgeCounts.new,
);

class BadgeCounts extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() {
    _channel.setMethodCallHandler((call) async {
      // The custom status bar's icons share this channel, and a channel has
      // one handler, so they are routed from here.
      if (call.method == 'statusIcons') {
        // Handed over directly rather than through `ref`: a read of another
        // provider from inside this closure threw (and the channel swallows
        // handler errors), so the icons never arrived.
        _statusIconsSink?.call(call.arguments);
        return null;
      }
      if (call.method != 'badges') return null;
      final raw = call.arguments;
      if (raw is! Map) return null;
      state = {
        for (final e in raw.entries)
          if (e.key is String && e.value is int)
            e.key as String: e.value as int,
      };
      return null;
    });

    // Ask once on start. The listener service is constructed by the SYSTEM and
    // may have connected long before this provider existed, in which case there
    // is no future push to wait for: the counts are already sitting in the
    // bridge's cache and nothing would arrive until the next notification, which
    // on a quiet phone could be an hour of blank icons.
    //
    // Post-frame is not needed. This is an async call whose result lands in a
    // later microtask, so it cannot write to the provider during build.
    _refresh();

    ref.onDispose(() => _channel.setMethodCallHandler(null));

    return const {};
  }

  Future<void> _refresh() async {
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>('refresh');
      if (raw == null) return;
      state = {
        for (final e in raw.entries)
          if (e.key is String && e.value is int)
            e.key as String: e.value as int,
      };
    } on PlatformException {
      // Never granted, or the channel is not up on this build. An absent badge
      // is the correct rendering of "we do not know", and it is not worth a log
      // line on every cold start.
    } on MissingPluginException {
      // The Dart half shipped ahead of the native half. Same answer.
    }
  }

  /// Pull the current state again. Call after returning from the system's
  /// notification-access screen, where a grant produces no event we can see.
  Future<void> refresh() => _refresh();
}

/// Whether the user has granted notification access.
///
/// Deliberately NOT cached in prefs. It is revocable from Android's own
/// settings at any moment and we are never told, so a stored flag would go
/// stale silently and the launcher would show a settings row claiming badges
/// are on while none were being drawn. Asked fresh; invalidate to re-ask.
final notificationAccessProvider = FutureProvider<bool>((ref) async {
  try {
    return await _channel.invokeMethod<bool>('isEnabled') ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
});

/// Open Android's notification-access screen.
///
/// A full page with a confirmation dialog, because there is no runtime-prompt
/// form of this permission. The caller should invalidate
/// [notificationAccessProvider] and call [BadgeCounts.refresh] when the user
/// comes back, since nothing tells us a grant happened.
Future<void> openNotificationAccessSettings() async {
  try {
    await _channel.invokeMethod<void>('openSettings');
  } on PlatformException {
    // Handled natively with a fallback to the top-level settings screen; if
    // even that failed there is nothing useful to say here.
  } on MissingPluginException {
    // Nothing to open.
  }
}

/// How a badge is drawn.
enum BadgeStyle {
  /// No badge at all.
  none,

  /// A plain dot. No number.
  dot,

  /// A number, capped for display.
  count,

  /// A number in a wide pill, low on the corner.
  pill,

  /// A number in a thin ring, see-through inside.
  ring,

  /// A dot with a soft halo. No number.
  glow,

  /// A rounded tab folded over the top-right corner, with the number.
  corner,

  /// A short bar under the icon, like a dock's running indicator. No number.
  underline,
}

/// The badge's colour for the active distro: the person's choice, else the
/// distro's accent. One of `accent`, `red`, `white`.
/// How solid badges are drawn, 0.3 to 1.
double badgeOpacityFor(EffectiveTheme theme) =>
    (theme.prefs.badgeOpacity ?? 1).clamp(0.3, 1.0);

/// The badge fill for a colour choice: the distro's accent, a notification
/// red, or white. Shared by the icons and the status bar.
Color badgeFill(String name, Color accent) => switch (name) {
      'red' => const Color(0xFFE5484D), // theme-exempt: the universal unread red
      'white' => const Color(0xFFFFFFFF), // theme-exempt: a plain white badge
      _ => accent,
    };

String badgeColorFor(EffectiveTheme theme) => switch (theme.prefs.badgeColor) {
      'red' => 'red',
      'white' => 'white',
      _ => 'accent',
    };

/// The badge style for the active distro, with the user's override on top.
///
/// ─── WHY THE DEFAULT COMES FROM THE SHELL ───────────────────────────────────
///
/// A count and a dot are not two skins of one idea, they are what two different
/// desktops actually do, and this launcher's whole argument is that it imitates
/// them rather than averaging them.
///
/// GNOME shows a dot. Its own dash-to-dock draws an unread indicator without a
/// number, and Adwaita has no numeric badge anywhere; a count on an Ubuntu
/// desktop is a thing from a different operating system. Plasma counts, because
/// KDE's task manager badge is a number and always has been. A tiling WM has no
/// icons to badge and a terminal has no icons at all, so both are none rather
/// than an invented answer.
///
/// Derived from [ShellKind] rather than from a new `theme.json` field, and that
/// is a deliberate first cut. The shell IS the per-distro fact here: Ubuntu and
/// Fedora share a desktop and should share a badge, which shell-derivation gives
/// for free and a per-theme field would let a pack author get wrong. If a distro
/// ever genuinely disagrees with its own shell, that is the moment to add the
/// field, and this getter is the one place it would land.
BadgeStyle badgeStyleFor(EffectiveTheme theme) {
  final override = theme.prefs.badgeStyle;

  return switch (override) {
    'off' => BadgeStyle.none,
    'dot' => BadgeStyle.dot,
    'count' => BadgeStyle.count,
    'pill' => BadgeStyle.pill,
    'ring' => BadgeStyle.ring,
    'glow' => BadgeStyle.glow,
    'corner' => BadgeStyle.corner,
    'underline' => BadgeStyle.underline,
    // 'auto', null, or a value written by a newer build. Falling through to the
    // distro's own answer rather than to a fixed one means an unknown string
    // degrades to sensible rather than to wrong.
    _ => shellBadgeStyle(theme),
  };
}

/// What the distro's own desktop draws, ignoring the person's override.
BadgeStyle shellBadgeStyle(EffectiveTheme theme) => switch (theme.shell) {
      ShellKind.gnome => BadgeStyle.dot,
      ShellKind.aqua => BadgeStyle.count,
      ShellKind.plasma => BadgeStyle.count,
      ShellKind.tiling => BadgeStyle.none,
      ShellKind.tui => BadgeStyle.none,
    };

/// The count for one app, or 0.
int badgeFor(Map<String, int> counts, String packageName, int userSerial) =>
    counts['$packageName#$userSerial'] ?? 0;

/// One app's notification icon on the custom status bar.
class StatusIcon {
  const StatusIcon(
      {required this.package, required this.png, required this.color});

  final String package;

  /// The app's small icon, rendered white at 48 px.
  final Uint8List png;

  /// The app's accent colour as Android reports it; 0 when it set none.
  final int color;
}

/// The newest apps with notifications, one icon each, and how many apps have
/// any. Empty unless the custom status bar asked for them.
class StatusIcons {
  const StatusIcons({this.icons = const [], this.apps = 0, this.bound = true});

  final List<StatusIcon> icons;
  final int apps;

  /// False when access is granted but Android has not connected the listener
  /// (it can drop it across an update). Only the answer to a request says.
  final bool bound;
}

class StatusIconsNotifier extends Notifier<StatusIcons> {
  bool? _wanted;

  @override
  StatusIcons build() {
    // The handler that feeds this lives on [BadgeCounts].
    ref.watch(badgeCountsProvider.notifier);
    _statusIconsSink = take;
    ref.onDispose(() {
      if (_statusIconsSink == take) _statusIconsSink = null;
    });
    return const StatusIcons();
  }

  void take(Object? raw) {
    if (raw is! Map) return;
    final list = raw['icons'];
    state = StatusIcons(
      apps: raw['apps'] is int ? raw['apps'] as int : 0,
      bound: raw['bound'] is bool ? raw['bound'] as bool : state.bound,
      icons: [
        if (list is List)
          for (final e in list)
            if (e is Map && e['png'] is Uint8List)
              StatusIcon(
                package: e['pkg'] as String? ?? '',
                png: e['png'] as Uint8List,
                color: e['color'] is int ? e['color'] as int : 0,
              ),
      ],
    );
  }

  /// Ask native to render icons, or to stop. Called from a build, so it only
  /// crosses the channel when the answer changes.
  void want(bool on) {
    if (_wanted == on) return;
    _wanted = on;
    Future(() async {
      try {
        take(
            await _channel.invokeMethod<Object?>('setStatusIcons', {'on': on}));
      } on PlatformException {
        // No notification access: the bar simply shows no icons.
      } on MissingPluginException {
        // Native half not in this build.
      }
    });
  }
}

final statusIconsProvider = NotifierProvider<StatusIconsNotifier, StatusIcons>(
  StatusIconsNotifier.new,
);
