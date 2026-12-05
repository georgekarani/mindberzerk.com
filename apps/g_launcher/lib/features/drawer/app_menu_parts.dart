/// The shared pieces of every app's long-press menu (design C, 6.2).
///
/// The menu leads with the app's own shortcuts (New chat, Camera), then a
/// strip of icons: the launcher's own actions, Play Store when Play installed
/// the app, and More. Everything else lives behind More, in a second menu
/// anchored where the first one was, so it takes each distro's own shape.
///
/// The drawer, both docks and folders each keep their own primary actions
/// (pin, add to desktop, remove from folder); what they share is built here,
/// so the four menus cannot drift apart again.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/app_repository.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import '../../i18n/i18n.dart';
import '../../platform/launcher_api.g.dart';
import '../../system/app_source.dart';

/// The most shortcuts the menu shows. Apps publish up to five; four keeps a
/// long-press menu from becoming a page.
const _kMaxShortcuts = 4;

/// Waited for before the menu opens, so it appears complete rather than
/// growing a frame later. Both answers are cached after the first time.
const _kPrefetch = Duration(milliseconds: 350);

/// What the menu needs to know that only native can say.
class AppMenuExtras {
  const AppMenuExtras({required this.fromPlay, required this.shortcuts});

  /// Play installed it, so Play Store and Share lead somewhere.
  final bool fromPlay;

  /// The app's own enabled shortcuts, at most [_kMaxShortcuts].
  final List<AppShortcut> shortcuts;

  static const none = AppMenuExtras(fromPlay: false, shortcuts: []);
}

/// Shortcuts by component key for this process. A shortcut set changes only
/// when the app updates or the user pins one, and a stale set costs nothing
/// worse than one menu showing yesterday's list.
final Map<String, List<AppShortcut>> _shortcutCache = {};

/// Reads both answers, never waiting longer than [_kPrefetch].
Future<AppMenuExtras> loadAppMenuExtras(WidgetRef ref, AppEntry entry) async {
  if (entry.isWorkProfile) return AppMenuExtras.none;
  final api = ref.read(launcherHostApiProvider);

  Future<List<AppShortcut>> shortcuts() async {
    final cached = _shortcutCache[entry.componentKey];
    if (cached != null) return cached;
    try {
      final all = await api.shortcutsFor(entry.componentKey);
      final enabled = [
        for (final s in all)
          if (!s.disabled) s,
      ].take(_kMaxShortcuts).toList();
      return _shortcutCache[entry.componentKey] = enabled;
    } catch (_) {
      return const [];
    }
  }

  final play = AppSource.fromPlay(entry.packageName);
  final list = shortcuts();
  try {
    await Future.wait([play, list]).timeout(_kPrefetch);
  } on TimeoutException {
    // Open with what is known. Anything slower shows on the next menu.
  }
  return AppMenuExtras(
    fromPlay: AppSource.cachedFromPlay(entry.packageName) ?? false,
    shortcuts: _shortcutCache[entry.componentKey] ?? const [],
  );
}

/// The app's shortcuts as menu rows. Each opens and closes the menu.
List<Widget> appShortcutRows(
  BuildContext menuContext,
  WidgetRef ref,
  AppEntry entry,
  AppMenuExtras extras,
) =>
    [
      for (final s in extras.shortcuts)
        ThemedListRow(
          icon: Icons.north_east_rounded,
          title: s.label,
          onTap: () {
            final box = menuContext.findRenderObject() as RenderBox?;
            final rect = box != null && box.hasSize
                ? box.localToGlobal(Offset.zero) & box.size
                : Rect.zero;
            Navigator.pop(menuContext);
            ref.read(launcherHostApiProvider).launchShortcut(
                  entry.componentKey,
                  s.id,
                  rect.left,
                  rect.top,
                  rect.right,
                  rect.bottom,
                );
          },
        ),
    ];

/// The Play Store icon for the strip, or nothing when Play did not install it.
MenuAction? playStoreAction(
  BuildContext context,
  AppEntry entry,
  AppMenuExtras extras,
) =>
    extras.fromPlay
        ? MenuAction(
            icon: Icons.shop_outlined,
            label: context.t('drawer.playStore'),
            onTap: () => AppSource.openListing(entry.packageName),
          )
        : null;

/// The Share row for the More menu, or nothing when Play did not install it.
Widget? shareRow(
  BuildContext menuContext,
  AppEntry entry,
  AppMenuExtras extras,
) =>
    extras.fromPlay
        ? ThemedListRow(
            icon: Icons.share_outlined,
            title: menuContext.t('drawer.shareApp'),
            onTap: () {
              Navigator.pop(menuContext);
              AppSource.share(entry.packageName, entry.label);
            },
          )
        : null;

/// The More icon: opens [rows] in a second menu, anchored where the first was.
///
/// The strip pops the first menu before calling this, so the second one opens
/// in its place rather than on top of it.
MenuAction moreAction(
  BuildContext host, {
  required EffectiveTheme theme,
  required AppEntry entry,
  required Rect? anchor,
  required List<Widget> Function(BuildContext menuContext) rows,
}) =>
    MenuAction(
      icon: Icons.more_horiz,
      label: host.t('search.more'),
      onTap: () {
        if (!host.mounted) return;
        AnchoredMenu.show(
          context: host,
          chrome: appMenuChrome(theme),
          anchor: anchor,
          width: 236,
          held: entry.componentKey,
          title: entry.label,
          rows: rows,
        );
      },
    );

/// The chrome every app menu draws with: this distro's palette and family.
ChromeData appMenuChrome(EffectiveTheme theme) => ChromeData.fromPalette(
      theme.palette,
      typography: theme.typography,
      textScale: theme.textScale,
      family: theme.chromeFamily,
      opacity: theme.surfaceOpacity,
      panelBlur: theme.panelBlur,
      panelTint: theme.panelTint,
      panelRadius: theme.panelRadius,
    );
