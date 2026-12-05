/// Applications, Motion: how the app you hold moves while its menu is open.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/repositories/shell_apps.dart';
import '../../data/usage/usage_repository.dart';
import '../../design/components/components.dart';
import '../../design/held_app.dart';
import '../../engine/effective_theme.dart';
import '../../platform/launcher_api.g.dart' show AppEntry;
import '../drawer/app_icon.dart';
import 'settings_rows.dart';
import 'settings_sheets.dart';

/// How the app you hold moves while its menu is open.
///
/// One answer for every distro, so it is read from its own provider rather
/// than this theme's prefs, and the sheet shows each choice moving rather than
/// describing it.
FilterRow heldAppRow(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
) {
  final motion = ref.watch(heldMotionProvider);
  return FilterRow(
    const [
      'hold',
      'held',
      'long press',
      'bounce',
      'wiggle',
      'pulse',
      'menu',
      'animation',
      'motion',
    ],
    SettingsRow(
      icon: Icons.back_hand_outlined,
      accent: true,
      title: context.t('settings.heldApp'),
      subtitle: context.t('held.${motion.name}'),
      keepSubtitle: true,
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => settingsSheet<void>(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            settingsSheetHead(context, context.t('settings.heldApp')),
            _HeldPicker(theme: theme),
          ],
        ),
      ),
    ),
  );
}

/// Five tiles, each playing its own motion, so the choice needs no words
/// beyond its name. Tapping one picks it and replays it.
///
/// ─── YOUR APP, NOT A SQUARE ─────────────────────────────────────────────────
///
/// Each tile moves the app you open most, so the sheet shows exactly what a
/// long press will look like on your own home screen. With no usage yet it
/// takes one of your apps at random, chosen once per sheet so the five tiles
/// agree.
class _HeldPicker extends ConsumerStatefulWidget {
  const _HeldPicker({required this.theme});

  final EffectiveTheme theme;

  @override
  ConsumerState<_HeldPicker> createState() => _HeldPickerState();
}

class _HeldPickerState extends ConsumerState<_HeldPicker> {
  /// Drawn once per sheet, for the random fallback, so the tiles never
  /// change app while the sheet is open.
  final int _seed = math.Random().nextInt(1 << 30);

  Color get accent => widget.theme.palette.accent;

  /// The launcher itself, which is the most opened app on any phone where it is
  /// home and is no picture of anything the user would hold.
  static const _self = 'com.mindhunter.g_launcher';

  /// The app to move in the tiles: the first one pinned to the dock, else the
  /// most opened app the home screen shows, else a random one of those, else
  /// null while the list loads.
  ///
  /// The dock first because it is what the user chose to keep in front of
  /// them, so it is the icon they know best on this distro's own pack.
  ///
  /// From the shell's own list, not the raw one: that drops hidden apps and the
  /// system Settings app, so the tile is always an icon the user sees on their
  /// desktop rather than a placeholder or something they chose to hide.
  AppEntry? _subject(WidgetRef ref) {
    final apps = [
      for (final a in ref.watch(shellAppsProvider(widget.theme)))
        if (a.packageName != _self) a,
    ];
    if (apps.isEmpty) return null;
    final byKey = {for (final a in apps) a.componentKey: a};
    for (final key in [
      ...widget.theme.prefs.favourites,
      ...ref.watch(frequentAppsProvider),
    ]) {
      final app = byKey[key];
      if (app != null) return app;
    }
    return apps[_seed % apps.length];
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(heldMotionProvider);
    final d = ChromeScope.of(context);
    final subject = _subject(ref);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 22),
      child: Row(
        children: [
          for (final m in HeldMotion.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: m == current,
                label: context.t('held.${m.name}'),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(heldMotionProvider.notifier).set(m);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: m == current
                          ? accent.withValues(alpha: 0.16)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        // theme-exempt: an unselected tile has no edge.
                        color: m == current ? accent : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Keyed on the selection so Lift, which plays once,
                        // plays again whenever the choice changes.
                        HeldMotionView(
                          key: ValueKey('${m.name}-${current.name}'),
                          motion: m,
                          child: subject != null
                              ? AppIcon(
                                  entry: subject,
                                  size: 44,
                                  showBadge: false,
                                )
                              : Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            context.t('held.${m.name}'),
                            maxLines: 1,
                            style: d.text.caption.copyWith(
                              color: d.colors.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
