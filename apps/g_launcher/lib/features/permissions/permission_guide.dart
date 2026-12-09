/// Shows exactly where a permission's switch is on THIS phone, takes the
/// person there, and brings them back when it is on.
///
/// ─── WHY A GUIDE, NOT A BUTTON ─────────────────────────────────────────────
///
/// "Open settings" alone drops people on Android's accessibility list, which
/// is laid out differently by every skin and names our row nowhere near the
/// top. Most never find it. This page draws the path as the phone will show
/// it (Samsung says "Installed apps", Xiaomi and Transsion "Downloaded apps"),
/// highlights the row to tap at each step, and the native side opens the list
/// scrolled to our row where the skin allows, toasts the next tap, and
/// returns to the launcher the moment the switch is flipped.
///
/// The steps are data (`GuideStep`), so the admin's phone guides can replace
/// the bundled ones without an app update.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/repositories/app_repository.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import '../../system/notification_badges.dart';

enum GuideKind { accessibility, notifications }

const _channel = MethodChannel('g_launcher/status_row');

/// Which phone this is, for picking the steps.
class GuideDevice {
  const GuideDevice({this.manufacturer = '', this.brand = '', this.sdk = 0});

  final String manufacturer;
  final String brand;
  final int sdk;

  /// The skin family the steps are written for.
  String get family {
    final m = '$manufacturer $brand';
    if (m.contains('samsung')) return 'samsung';
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) {
      return 'xiaomi';
    }
    if (m.contains('tecno') || m.contains('infinix') || m.contains('itel')) {
      return 'transsion';
    }
    if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) {
      return 'oppo';
    }
    return 'android';
  }

  /// The brand as people say it, for "on your Samsung".
  String get displayBrand {
    final b = brand.isEmpty ? manufacturer : brand;
    if (b.isEmpty) return 'Android';
    return b[0].toUpperCase() + b.substring(1);
  }
}

final guideDeviceProvider = FutureProvider<GuideDevice>((ref) async {
  try {
    final raw = await _channel.invokeMapMethod<String, Object?>('device');
    return GuideDevice(
      manufacturer: raw?['manufacturer'] as String? ?? '',
      brand: raw?['brand'] as String? ?? '',
      sdk: raw?['sdk'] as int? ?? 0,
    );
  } on Exception {
    return const GuideDevice();
  }
});

/// The admin's guides (Phase 4), verified natively. Fetched once per run;
/// empty offline or before the first publish, when the bundled steps apply.
final cloudGuidesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final raw = await _channel.invokeMethod<String>('guides', {'refresh': true});
    final list = jsonDecode(raw ?? '[]');
    return [
      if (list is List)
        for (final g in list)
          if (g is Map<String, dynamic>) g,
    ];
  } on Exception {
    return const [];
  }
});

/// One tap on the way to the switch.
class GuideStep {
  const GuideStep(this.label, {this.toggle = false, this.note});

  /// The words on the phone's own row, so it can be matched by eye.
  final String label;

  /// The step is a switch to turn on rather than a row to tap.
  final bool toggle;

  /// A line under the row, for skins that differ.
  final String? note;
}

/// The steps for [kind] on [device]: the admin's guide for this phone family
/// and Android version when there is one, else the bundled steps. Labels are
/// the phones' own wording.
List<GuideStep> guideSteps(
  BuildContext context,
  GuideKind kind,
  GuideDevice device, {
  List<Map<String, dynamic>> cloud = const [],
}) {
  final lang = Localizations.localeOf(context).languageCode;
  String? pick(Object? texts) => texts is Map
      ? (texts[lang] as String? ?? texts['en'] as String?)
      : null;
  for (final g in cloud) {
    if (g['kind'] != kind.name || g['family'] != device.family) continue;
    final min = g['minSdk'] as int? ?? 0;
    final max = g['maxSdk'] as int? ?? 99;
    if (device.sdk != 0 && (device.sdk < min || device.sdk > max)) continue;
    final steps = [
      for (final st in (g['steps'] as List? ?? const []))
        if (st is Map && pick(st['label']) != null)
          GuideStep(
            pick(st['label'])!,
            toggle: st['toggle'] == true,
            note: pick(st['note']),
          ),
    ];
    if (steps.isNotEmpty) return steps;
  }
  return _bundledSteps(context, kind, device);
}

List<GuideStep> _bundledSteps(BuildContext context, GuideKind kind, GuideDevice device) {
  if (kind == GuideKind.notifications) {
    // Android 11+ opens G Launcher's own switch directly.
    return [
      if (device.sdk < 30) GuideStep(context.t('guide.listenerRow')),
      GuideStep(context.t('guide.allowNotificationAccess'), toggle: true),
      GuideStep(context.t('guide.allow')),
    ];
  }
  final list = switch (device.family) {
    'samsung' => context.t('guide.list.samsung'),
    'xiaomi' => context.t('guide.list.downloaded'),
    'transsion' => context.t('guide.list.downloaded'),
    'oppo' => context.t('guide.list.downloaded'),
    _ => context.t('guide.list.downloaded'),
  };
  return [
    GuideStep(
      list,
      note: switch (device.family) {
        'transsion' => context.t('guide.note.transsion'),
        'xiaomi' => context.t('guide.note.xiaomi'),
        'android' => context.t('guide.note.android'),
        _ => null,
      },
    ),
    GuideStep(context.t('guide.serviceRow')),
    GuideStep(context.t('guide.useService'), toggle: true),
    GuideStep(context.t('guide.allow')),
  ];
}

/// Opens the guide for [kind]. True once the permission is on.
Future<bool> showPermissionGuide(BuildContext context, GuideKind kind) async {
  final done = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(builder: (_) => PermissionGuidePage(kind: kind)),
  );
  return done ?? false;
}

class PermissionGuidePage extends ConsumerStatefulWidget {
  const PermissionGuidePage({super.key, required this.kind});

  final GuideKind kind;

  @override
  ConsumerState<PermissionGuidePage> createState() => _PermissionGuidePageState();
}

class _PermissionGuidePageState extends ConsumerState<PermissionGuidePage> {
  late final AppLifecycleListener _lifecycle;
  bool _granted = false;

  @override
  void initState() {
    super.initState();
    // Back from Settings: if the switch is on, say so and finish.
    _lifecycle = AppLifecycleListener(onResume: _check);
    unawaited(_check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<bool> _isOn() async {
    if (widget.kind == GuideKind.accessibility) {
      return ref.read(launcherHostApiProvider).isGestureServiceEnabled();
    }
    ref.invalidate(notificationAccessProvider);
    return ref.read(notificationAccessProvider.future);
  }

  Future<void> _check() async {
    final on = await _isOn();
    if (!mounted || !on || _granted) return;
    HapticFeedback.mediumImpact();
    setState(() => _granted = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) unawaited(Navigator.of(context).maybePop(true));
  }

  Future<void> _open(List<GuideStep> steps) async {
    HapticFeedback.selectionClick();
    await _channel.invokeMethod<bool>('openGuide', {
      'kind': widget.kind.name,
      'hint': context.t('guide.toast', {'step': steps.first.label}),
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(effectiveThemeProvider).value;
    final device = ref.watch(guideDeviceProvider).value ?? const GuideDevice();
    final c = ChromeScope.of(context).colors;
    final steps = guideSteps(context, widget.kind, device,
        cloud: ref.watch(cloudGuidesProvider).value ?? const []);
    final title = context.t(widget.kind == GuideKind.accessibility
        ? 'guide.title.accessibility'
        : 'guide.title.notifications');

    return ThemedScaffold(
      body: Column(
        children: [
          _Hero(
            theme: theme,
            title: _granted ? context.t('guide.done') : title,
            subtitle: context.t('guide.subtitle',
                {'n': '${steps.length}', 'brand': device.displayBrand}),
            granted: _granted,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                for (var i = 0; i < steps.length; i++)
                  _StepRow(index: i + 1, step: steps[i], last: i == steps.length - 1),
                if (widget.kind == GuideKind.accessibility && device.sdk >= 33)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      context.t('guide.restricted'),
                      style: TextStyle(color: c.textMuted, fontSize: 12.5),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ThemedButton(
                expand: true,
                label: context.t('guide.open'),
                onPressed: _granted ? null : () => unawaited(_open(steps)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.granted,
  });

  final EffectiveTheme? theme;
  final String title;
  final String subtitle;
  final bool granted;

  static const _ink = Colors.white; // theme-exempt: on the distro's dark base

  @override
  Widget build(BuildContext context) {
    final palette = theme?.spec.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: palette == null
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [palette.bgTop, palette.bgBottom],
              ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: _ink),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(false),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                            color: _ink, fontSize: 26, fontWeight: FontWeight.w800),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: granted
                          ? const Icon(Icons.check_circle, color: _ink, size: 32)
                          : const SizedBox(width: 32),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Text(subtitle,
                    style: TextStyle(color: _ink.withValues(alpha: 0.72))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One step drawn like the phone's own settings row, so it can be found by
/// eye, with the step number beside it.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.step, required this.last});

  final int index;
  final GuideStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                  child: Text('$index',
                      style: TextStyle(
                          color: c.onAccent, fontWeight: FontWeight.w800)),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, color: c.line),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.accent, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(step.label,
                              style: TextStyle(
                                  color: c.text, fontWeight: FontWeight.w600)),
                        ),
                        if (step.toggle)
                          const IgnorePointer(
                            child: ThemedToggle(value: true, onChanged: null),
                          )
                        else
                          Icon(Icons.touch_app_outlined, color: c.accent, size: 20),
                      ],
                    ),
                  ),
                  if (step.note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, left: 4),
                      child: Text(step.note!,
                          style: TextStyle(color: c.textMuted, fontSize: 12.5)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
