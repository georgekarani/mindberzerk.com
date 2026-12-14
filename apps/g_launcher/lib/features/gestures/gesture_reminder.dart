import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import '../../design/components/chrome_theme.dart';
import '../../design/components/themed_button.dart';
import '../../design/components/themed_sheet.dart';
import '../../design/tokens/radii.dart';
import '../../design/tokens/spacing.dart';
import '../../engine/effective_theme.dart';
import '../statusbar/status_overlay_sync.dart' show kBarOverApps;
import '../statusbar/status_stickers.dart';
import 'accessibility_disclosure.dart';
import 'gesture_actions.dart';

/// Reminds the person, on the desktop, that features THEY set up are paused
/// because Android's gestures switch is off.
///
/// ─── WHY IT EXISTS ──────────────────────────────────────────────────────────
///
/// Android turns an accessibility service off on its own: after an update or
/// a reinstall, on some phones after a reboot or a battery saver pass. The
/// launcher then quietly stops doing what it was set up to do: the bar is
/// gone from other apps and a bound swipe does nothing. Nobody goes looking
/// for a switch they already turned on once, so the launcher has to say so.
///
/// ─── WHO SEES IT, AND HOW OFTEN ─────────────────────────────────────────────
///
/// Only people with something to lose: the bar over apps chosen, or a gesture
/// bound to a gated action by the person themselves, or any gated default
/// once the service has ever been on (they were using it). A fresh install
/// with only the distro's defaults never sees it; their first paused gesture
/// still opens the disclosure, as before.
///
/// At most once per 24 hours after Later. Stop using these switches the paused
/// features off, which ends the reminders for good because nothing is paused.
///
/// ─── POLICY ─────────────────────────────────────────────────────────────────
///
/// Turn on goes through [requestGestureService], the one door to Android's
/// accessibility settings, so the disclosure still comes first for anyone who
/// has not accepted it.
///
/// Renders nothing. Mounted inside the desktop's Stack beside
/// `WidgetStageSync`, so it lives and dies with the desktop and its sheet
/// opens in the distro's chrome.
class GestureReminder extends ConsumerStatefulWidget {
  const GestureReminder({super.key, required this.theme});

  final EffectiveTheme theme;

  @override
  ConsumerState<GestureReminder> createState() => _GestureReminderState();
}

/// What the reminder remembers between runs, under one key.
class _ReminderState {
  const _ReminderState({this.wasOn = false, this.snoozedUntil = 0});

  /// The service has been seen on at least once on this phone.
  final bool wasOn;

  /// Milliseconds since epoch; no reminder before then.
  final int snoozedUntil;

  static const key = 'gestures.reminder';

  static _ReminderState parse(String? raw) {
    if (raw == null) return const _ReminderState();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return _ReminderState(
        wasOn: j['wasOn'] as bool? ?? false,
        snoozedUntil: (j['snoozedUntil'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return const _ReminderState();
    }
  }

  String encode() => jsonEncode({'wasOn': wasOn, 'snoozedUntil': snoozedUntil});

  _ReminderState copyWith({bool? wasOn, int? snoozedUntil}) => _ReminderState(
        wasOn: wasOn ?? this.wasOn,
        snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      );
}

/// One paused feature, as the sheet lists it.
class _Paused {
  const _Paused({required this.icon, required this.title, this.subtitle, this.gesture});

  final IconData icon;
  final String title;
  final String? subtitle;

  /// The gesture to unbind on Stop using these; null for the bar over apps.
  final Gesture? gesture;
}

class _GestureReminderState extends ConsumerState<GestureReminder> {
  static const _snooze = Duration(hours: 24);

  /// Settles the desktop (boot, a theme switch) before anything slides up.
  static const _settle = Duration(milliseconds: 1200);

  late final AppLifecycleListener _lifecycle =
      AppLifecycleListener(onResume: _schedule);

  Timer? _timer;

  /// True while a check, the sheet or the flow after it is running, so a
  /// resume from Android's settings mid-flow does not stack a second sheet.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(_settle, () => unawaited(_check()));
  }

  Future<void> _check() async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      await _checkNow();
    } finally {
      _busy = false;
    }
  }

  Future<void> _checkNow() async {
    final store = ref.read(prefsStoreProvider);
    final api = ref.read(launcherHostApiProvider);
    var memory = _ReminderState.parse(await store.read(_ReminderState.key));

    if (await api.isGestureServiceEnabled()) {
      if (!memory.wasOn) await store.write(_ReminderState.key, memory.copyWith(wasOn: true).encode());
      return;
    }
    if (DateTime.now().millisecondsSinceEpoch < memory.snoozedUntil) return;

    final stickers = await ref.read(stickerPrefsProvider.future);
    if (!mounted) return;
    final paused = _pausedFeatures(memory.wasOn, stickers);
    if (paused.isEmpty) return;

    // Only over the bare desktop: never on top of Settings, a sheet or the
    // drawer the person is busy in.
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    final choice = await ThemedSheet.show<String>(
      context,
      dismissible: false,
      isScrollControlled: true,
      builder: (_) => _ReminderSheet(paused: paused),
    );
    if (!mounted) return;

    switch (choice) {
      case 'on':
        final on = await requestGestureService(context, ref);
        // Not turned on in the end: wait a day rather than ask again on the
        // very next return to the desktop.
        if (!on) memory = memory.copyWith(snoozedUntil: _later());
      case 'stop':
        await _stopUsing(paused, stickers);
      default:
        // Later, system back, or a window's own close button.
        memory = memory.copyWith(snoozedUntil: _later());
    }
    await store.write(_ReminderState.key, memory.encode());
  }

  int _later() => DateTime.now().add(_snooze).millisecondsSinceEpoch;

  /// The person's features that cannot work with the service off.
  List<_Paused> _pausedFeatures(bool wasOn, StickerPrefs stickers) {
    final theme = widget.theme;
    final out = <_Paused>[];

    final pack = ref.read(wornStickerPackProvider(theme.spec.id));
    if (kBarOverApps && pack != null && stickers.overApps) {
      final lang = Localizations.localeOf(context).languageCode;
      out.add(_Paused(
        icon: Icons.web_asset_rounded,
        title: context.t('gestures.barInOtherApps', {'name': pack.name(lang)}),
      ));
    }

    final chosen = theme.prefs.gestures;
    final handleOn = (theme.prefs.edgeHandleSide ?? 'off') != 'off';
    for (final g in Gesture.values) {
      if (g.onHandle && !handleOn) continue;
      final binding = bindingFor(theme, g);
      if (binding.isApp || !binding.action.needsService) continue;
      // A distro default counts only once the person has used the service;
      // their own choice always counts.
      if (!wasOn && !chosen.containsKey(g.id)) continue;
      out.add(_Paused(
        icon: _iconFor(binding.action),
        title: g.label,
        subtitle: binding.action.label,
        gesture: g,
      ));
    }
    return out;
  }

  static IconData _iconFor(GestureAction a) => switch (a) {
        GestureAction.notifications => Icons.south_rounded,
        GestureAction.quickSettings => Icons.tune_rounded,
        GestureAction.recents => Icons.view_carousel_outlined,
        GestureAction.lockScreen => Icons.lock_outline_rounded,
        _ => Icons.gesture_rounded,
      };

  /// Switches the paused features off, so nothing stays quietly broken and
  /// the reminder has nothing left to say.
  Future<void> _stopUsing(List<_Paused> paused, StickerPrefs stickers) async {
    if (paused.any((p) => p.gesture == null)) {
      await ref
          .read(stickerPrefsProvider.notifier)
          .set(stickers.copyWith(overAppsMode: OverAppsMode.off));
    }
    final unbind = [for (final p in paused) if (p.gesture != null) p.gesture!.id];
    if (unbind.isEmpty) return;
    await ref.read(prefsProvider(widget.theme.spec.id).notifier).edit(
          (p) => p.copyWith(gestures: {
            ...p.gestures,
            for (final id in unbind) id: GestureAction.none.id,
          }),
        );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The sheet: what is paused, then the three ways out.
class _ReminderSheet extends StatelessWidget {
  const _ReminderSheet({required this.paused});

  final List<_Paused> paused;

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final title = paused.length == 1
        ? context.t('gestures.pausedOne')
        : context.t('gestures.pausedCount', {'n': '${paused.length}'});

    return Padding(
      padding: const EdgeInsets.fromLTRB(GSpace.xl, GSpace.sm, GSpace.xl, GSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: d.text.title.copyWith(color: c.text, height: 1.2)),
          const SizedBox(height: GSpace.xs),
          Text(
            context.t('gestures.switchedOff'),
            style: d.text.body.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: GSpace.lg),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.surface, borderRadius: GRadius.lgAll),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: paused.length,
                separatorBuilder: (context, index) => Divider(height: 0.5, thickness: 0.5, color: c.line),
                itemBuilder: (_, i) => _PausedRow(item: paused[i]),
              ),
            ),
          ),
          const SizedBox(height: GSpace.lg),
          ThemedButton(
            label: context.t('gestures.turnOnGestures'),
            expand: true,
            onPressed: () => Navigator.of(context).pop('on'),
          ),
          const SizedBox(height: GSpace.xs),
          Row(
            children: [
              Expanded(
                child: ThemedButton(
                  label: context.t('gestures.later'),
                  kind: ThemedButtonKind.text,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop('later'),
                ),
              ),
              const SizedBox(width: GSpace.sm),
              Expanded(
                child: ThemedButton(
                  label: context.t('gestures.stopUsing'),
                  kind: ThemedButtonKind.text,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop('stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PausedRow extends StatelessWidget {
  const _PausedRow({required this.item});

  final _Paused item;

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final subtitle = item.subtitle;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GSpace.lg, vertical: GSpace.md),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: 0.16),
              borderRadius: GRadius.mdAll,
            ),
            child: Icon(item.icon, size: 18, color: c.accent),
          ),
          const SizedBox(width: GSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: d.text.body.copyWith(color: c.text, fontWeight: FontWeight.w600),
                ),
                if (subtitle != null)
                  Text(subtitle, style: d.text.label.copyWith(color: c.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: GSpace.sm),
          const PausedPill(),
        ],
      ),
    );
  }
}

/// The small "Paused" mark, shared by the reminder and the settings rows.
class PausedPill extends StatelessWidget {
  const PausedPill({super.key});

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        context.t('gestures.paused'),
        style: d.text.label.copyWith(color: c.accent, fontWeight: FontWeight.w700),
      ),
    );
  }
}
