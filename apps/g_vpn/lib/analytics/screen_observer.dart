import 'package:flutter/material.dart';

import 'events.dart';

/// Logs a screen view for every page and sheet the app opens, and for the
/// page shown again when one closes, so Firebase's "Pages and screens"
/// report covers the whole app without naming each route by hand.
///
/// A route's name is its [RouteSettings.name] when set, else the type of the
/// widget its builder returns (`SpeedScreen` becomes `speed`). Sheets and
/// dialogs are logged with a `sheet_` prefix.
class ScreenObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _log(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The first route is the shell, which logs its own tabs.
    if (previousRoute != null && !previousRoute.isFirst) _log(previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) _log(newRoute);
  }

  void _log(Route<dynamic> route) {
    if (route.isFirst) return;
    final name = _nameOf(route);
    if (name == null) return;
    Events.screen(route is PopupRoute ? 'sheet_$name' : name);
  }

  String? _nameOf(Route<dynamic> route) {
    final given = route.settings.name;
    if (given != null && given.isNotEmpty && given != '/') return given;
    final context = navigator?.context;
    if (context == null) return null;
    try {
      // Builders here only construct widgets, so calling one is cheap and
      // has no side effects; the widget's type names the screen.
      final Widget widget = switch (route) {
        MaterialPageRoute(:final builder) => builder(context),
        ModalBottomSheetRoute(:final builder) => builder(context),
        _ => const SizedBox(),
      };
      if (widget is SizedBox) return route is DialogRoute ? 'dialog' : null;
      final slug = screenSlug(widget.runtimeType.toString());
      // An obfuscated build turns type names into a letter or two: skip
      // those rather than fill the report with noise.
      return slug.length > 2 ? slug : null;
    } catch (_) {
      return null;
    }
  }
}

/// `SpeedScreen` → `speed`, `_WhereSheet` → `where`, `GDevicesScreen` →
/// `g_devices`.
String screenSlug(String type) {
  var s = type.replaceAll(RegExp(r'<.*>'), '').replaceFirst(RegExp('^_+'), '');
  s = s.replaceFirst(RegExp(r'(Screen|Page|Sheet)$'), '');
  s = s.replaceAllMapped(RegExp('(?<=[a-z0-9])([A-Z])|(?<=[A-Z])([A-Z])(?=[a-z])'), (m) => '_${m[0]}');
  s = s.toLowerCase();
  return s.isEmpty ? 'unnamed' : (s.length > 90 ? s.substring(0, 90) : s);
}
