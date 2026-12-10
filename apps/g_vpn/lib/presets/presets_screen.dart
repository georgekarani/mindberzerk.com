import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/appear.dart';
import '../design/countries.dart';
import '../design/flag.dart';
import '../design/g_icons.dart';
import '../design/meridian.dart';
import '../i18n/strings.g.dart';
import '../map/map_data.dart';
import '../rules/rules_store.dart';
import '../rules/shield_screen.dart';
import '../vpn/vpn_controller.dart';
import 'preset_glyph.dart';
import 'presets.dart';

/// Connects with [preset]. False when no free server fits it right now.
Future<bool> runPreset(BuildContext context, Preset preset) =>
    applyPreset(ProviderScope.containerOf(context, listen: false), preset);

// ── Home: the chips ───────────────────────────────────────────────────────

/// Home's presets as round chips under the Connect card. Tap connects with
/// that preset; hold edits it; the last chip makes a new one. A preset with
/// no fitting server says so under the row for a moment.
class PresetsRow extends ConsumerStatefulWidget {
  const PresetsRow({super.key});

  @override
  ConsumerState<PresetsRow> createState() => _PresetsRowState();
}

class _PresetsRowState extends ConsumerState<PresetsRow> {
  static const _chip = 58.0;
  static const _noFitFor = Duration(seconds: 4);

  /// The preset that just found no server, while its note shows.
  String? _noFit;
  Timer? _noFitTimer;

  @override
  void dispose() {
    _noFitTimer?.cancel();
    super.dispose();
  }

  Future<void> _run(Preset p) async {
    setState(() => _noFit = null);
    final ok = await runPreset(context, p);
    if (ok || !mounted) return;
    setState(() => _noFit = p.id);
    _noFitTimer?.cancel();
    _noFitTimer = Timer(_noFitFor, () {
      if (mounted) setState(() => _noFit = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final state = ref.watch(presetsProvider).value;
    final phase = ref.watch(vpnProvider.select((s) => s.phase));
    if (state == null) return const SizedBox.shrink();
    final busy = phase == VpnPhase.connecting || phase == VpnPhase.disconnecting;
    final presets = state.presets;

    Widget chip(int i, Preset p) {
      final tone = presetColor(p.tone, m);
      final applied = state.applied == p.id;
      final failed = _noFit == p.id;
      final ring = failed ? m.bad : applied ? tone : Colors.transparent;
      return Appear(
        index: i,
        child: Semantics(
          button: true,
          selected: applied,
          label: p.label,
          onLongPressHint: t.presets.edit,
          child: InkResponse(
            radius: _chip * .7,
            onTap: busy ? null : () => _run(p),
            onLongPress: () => showPresetSheet(context, p),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ring, width: 2)),
                child: PresetGlyph(
                  icon: p.icon,
                  tone: p.tone,
                  size: _chip,
                  round: true,
                  active: applied && phase == VpnPhase.on,
                  working: applied && phase == VpnPhase.connecting,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                p.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: m.text),
              ),
            ]),
          ),
        ),
      );
    }

    final add = Semantics(
      button: true,
      label: t.presets.newPreset,
      child: InkResponse(
        radius: _chip * .7,
        onTap: () => showPresetSheet(context, Preset(id: 'p${DateTime.now().microsecondsSinceEpoch}')),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.all(5),
            child: CustomPaint(
              painter: _DashedCircle(color: m.line, width: 1.5),
              child: SizedBox.square(dimension: _chip, child: Icon(GIcons.plus, size: 22, color: m.muted)),
            ),
          ),
          const SizedBox(height: 6),
          Text(t.presets.newChip, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: m.muted)),
        ]),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LayoutBuilder(builder: (context, box) {
          // Five to a row share the width; more scroll sideways.
          final count = presets.length + 1;
          final itemW = count <= 5 ? box.maxWidth / count : math.max(76.0, box.maxWidth / 4.5);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: count <= 5 ? const NeverScrollableScrollPhysics() : null,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final (i, p) in presets.indexed) SizedBox(width: itemW, child: chip(i, p)),
              SizedBox(width: itemW, child: add),
            ]),
          );
        }),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _noFit == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                  child: Text(
                    t.presets.none,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: m.bad),
                  ),
                ),
        ),
      ]),
    );
  }
}

/// The outline of the New chip.
class _DashedCircle extends CustomPainter {
  _DashedCircle({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - width / 2;
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    const dashes = 24;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), i * sweep, sweep * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCircle old) => old.color != color || old.width != width;
}

// ── The edit sheet ────────────────────────────────────────────────────────

Future<T?> _sheet<T>(BuildContext context, Widget child) {
  final m = context.mer;
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: m.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => child,
  );
}

/// Edits [preset] (or makes it, when it is new) in a short sheet: name,
/// icon and colour, then Where, Protection and Connection, each with its
/// own picker.
Future<void> showPresetSheet(BuildContext context, Preset preset) => _sheet(context, _PresetSheet(preset: preset));

class _PresetSheet extends ConsumerStatefulWidget {
  const _PresetSheet({required this.preset});

  final Preset preset;

  @override
  ConsumerState<_PresetSheet> createState() => _PresetSheetState();
}

class _PresetSheetState extends ConsumerState<_PresetSheet> {
  late final _draft = ValueNotifier(widget.preset);
  late final _name = TextEditingController(text: widget.preset.label);

  @override
  void dispose() {
    _draft.dispose();
    _name.dispose();
    super.dispose();
  }

  void _set(Preset p) => _draft.value = p;

  Future<void> _save() async {
    final draft = _draft.value;
    final typed = _name.text.trim();
    // A built-in keeps its translated name unless it was actually renamed.
    final name = typed.isEmpty || (draft.builtIn && draft.name == null && typed == widget.preset.label) ? draft.name : typed;
    final nav = Navigator.of(context);
    await ref.read(presetsProvider.notifier).save(draft.named(name));
    nav.pop();
  }

  Future<void> _remove() async {
    final nav = Navigator.of(context);
    await ref.read(presetsProvider.notifier).remove(_draft.value.id);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final exists = ref.watch(presetsProvider).value?.presets.any((p) => p.id == widget.preset.id) ?? false;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ValueListenableBuilder(
        valueListenable: _draft,
        builder: (context, draft, _) {
          final tone = presetColor(draft.tone, m);
          final needsCountry = draft.place == PresetPlace.country && draft.country == null;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                PresetGlyph(icon: draft.icon, tone: draft.tone, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: m.text),
                    decoration: InputDecoration(
                      hintText: t.presets.namePlaceholder,
                      labelText: t.presets.name,
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                if (exists)
                  TextButton(
                    onPressed: _remove,
                    style: TextButton.styleFrom(foregroundColor: draft.builtIn ? m.muted : m.bad, minimumSize: const Size(48, 44)),
                    child: Text(draft.builtIn ? t.presets.reset : t.presets.delete),
                  ),
              ]),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final icon in PresetIcon.values)
                  _Pick(
                    selected: icon == draft.icon,
                    onTap: () => _set(draft.copyWith(icon: icon)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: icon == draft.icon ? tone : m.surface2, borderRadius: BorderRadius.circular(14)),
                      child: DuoIcon(presetIconData(icon), size: 22, color: icon == draft.icon ? Colors.white : m.muted),
                    ),
                  ),
              ]),
              const SizedBox(height: 14),
              Wrap(spacing: 14, runSpacing: 10, children: [
                for (final tn in PresetTone.values)
                  _Pick(
                    selected: tn == draft.tone,
                    onTap: () => _set(draft.copyWith(tone: tn)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: presetColor(tn, m),
                        shape: BoxShape.circle,
                        border: Border.all(color: tn == draft.tone ? m.surface : Colors.transparent, width: 3),
                        boxShadow: [if (tn == draft.tone) BoxShadow(color: presetColor(tn, m), spreadRadius: 2)],
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 10),
              _Row(
                icon: GIcons.globe,
                label: t.presets.where,
                value: _whereValue(draft, m),
                onTap: () => _sheet(context, _WhereSheet(draft: _draft)),
              ),
              Divider(height: 1, color: m.line),
              _Row(
                icon: GIcons.shieldCheck,
                label: t.presets.protection,
                value: _plain([
                  draft.shield == null ? t.presets.followRules : shieldLevelName(draft.shield!),
                  if (draft.allApps) t.presets.allAppsShort,
                ].join(' · '), m),
                onTap: () => _sheet(context, _ProtectionSheet(draft: _draft)),
              ),
              Divider(height: 1, color: m.line),
              _Row(
                icon: GIcons.lightning,
                label: t.presets.connection,
                value: _plain(_protocolName(draft.protocol), m),
                onTap: () => _sheet(context, _ConnectionSheet(draft: _draft)),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: needsCountry ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(fontFamily: Meridian.sans, fontSize: 16, fontWeight: FontWeight.w800),
                ),
                child: Text(t.presets.save),
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _whereValue(Preset p, Meridian m) {
    if (p.place == PresetPlace.country) {
      final code = p.country;
      if (code == null) return _plain(t.presets.pickCountry, m);
      return Row(mainAxisSize: MainAxisSize.min, children: [
        CountryFlag(code, width: 20),
        const SizedBox(width: 6),
        Flexible(child: _plain(countryName(code, code), m)),
      ]);
    }
    return _plain(p.skipMyCountry ? '${t.presets.fastestOption} · ${t.presets.notMine}' : t.presets.fastestOption, m);
  }
}

String _protocolName(PresetProtocol p) => switch (p) {
      PresetProtocol.auto => t.presets.auto,
      PresetProtocol.sstp => 'SSTP',
      PresetProtocol.openvpn => 'OpenVPN',
    };

Widget _plain(String text, Meridian m) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: m.muted),
    );

/// A tappable choice that announces whether it is the selected one.
class _Pick extends StatelessWidget {
  const _Pick({required this.selected, required this.onTap, required this.child});

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: InkResponse(radius: 28, onTap: onTap, child: child),
      );
}

/// One setting of the sheet: its name, its current value, a way in.
class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, required this.onTap});

  final IconData icon;
  final String label;
  final Widget value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(children: [
          Icon(icon, size: 20, color: m.muted),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: m.text)),
          const SizedBox(width: 12),
          Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: value)),
          const SizedBox(width: 4),
          Icon(GIcons.caretRight, size: 16, color: m.muted),
        ]),
      ),
    );
  }
}

/// Title of a picker sheet.
class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Text(text, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.mer.text)),
      );
}

/// A radio line of a picker sheet, with an optional leading picture.
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.selected, required this.onTap, this.leading});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: m.text))),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? m.brand : m.line, width: 2)),
                alignment: Alignment.center,
                child: selected ? Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: m.brand)) : null,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A switch line of a picker sheet.
class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: m.text)),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Fastest, fastest but not my country, or one country.
class _WhereSheet extends ConsumerWidget {
  const _WhereSheet({required this.draft});

  final ValueNotifier<Preset> draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final countries = ref.watch(countryServersProvider);
    return ValueListenableBuilder(
      valueListenable: draft,
      builder: (context, p, _) {
        final codes = {
          for (final c in countries) if (c.servers.isNotEmpty) c.code.toUpperCase(),
          if (p.country != null) p.country!.toUpperCase(),
        }.toList()
          ..sort((a, b) => countryName(a, a).compareTo(countryName(b, b)));
        void pick(Preset next) {
          draft.value = next;
          Navigator.of(context).pop();
        }

        final fastest = p.place == PresetPlace.fastest;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Title(t.presets.where),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
                children: [
                  _Option(
                    label: t.presets.fastestOption,
                    selected: fastest && !p.skipMyCountry,
                    leading: Icon(GIcons.lightning, color: m.brand),
                    onTap: () => pick(p.copyWith(place: PresetPlace.fastest, skipMyCountry: false)),
                  ),
                  _Option(
                    label: '${t.presets.fastestOption} · ${t.presets.notMine}',
                    selected: fastest && p.skipMyCountry,
                    leading: Icon(GIcons.globe, color: m.brand),
                    onTap: () => pick(p.copyWith(place: PresetPlace.fastest, skipMyCountry: true)),
                  ),
                  Divider(height: 17, indent: 20, endIndent: 20, color: m.line),
                  for (final code in codes)
                    _Option(
                      label: countryName(code, code),
                      selected: !fastest && p.country?.toUpperCase() == code,
                      leading: CountryFlag(code, width: 28),
                      onTap: () => pick(p.copyWith(place: PresetPlace.country, country: code)),
                    ),
                ],
              ),
            ),
          ]),
        );
      },
    );
  }
}

/// Shield for this preset's connections, and whether every app goes in.
class _ProtectionSheet extends StatelessWidget {
  const _ProtectionSheet({required this.draft});

  final ValueNotifier<Preset> draft;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: draft,
        builder: (context, p, _) => Padding(
          padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Title(t.presets.protection),
            for (final (level, label) in [
              (null, t.presets.followRules),
              (ShieldLevel.off, t.shield.off),
              (ShieldLevel.malware, t.shield.malware),
              (ShieldLevel.family, t.shield.family),
            ])
              _Option(label: label, selected: p.shield == level, onTap: () => draft.value = p.copyWith(shield: () => level)),
            const SizedBox(height: 4),
            _Toggle(label: t.presets.allApps, value: p.allApps, onChanged: (v) => draft.value = p.copyWith(allApps: v)),
          ]),
        ),
      );
}

/// Protocol, and whether a blocked server hands over to the next.
class _ConnectionSheet extends StatelessWidget {
  const _ConnectionSheet({required this.draft});

  final ValueNotifier<Preset> draft;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: draft,
        builder: (context, p, _) => Padding(
          padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Title(t.presets.connection),
            for (final protocol in PresetProtocol.values)
              _Option(
                label: _protocolName(protocol),
                selected: p.protocol == protocol,
                onTap: () => draft.value = p.copyWith(protocol: protocol),
              ),
            const SizedBox(height: 4),
            _Toggle(label: t.presets.tryNext, value: p.tryNext, onChanged: (v) => draft.value = p.copyWith(tryNext: v)),
          ]),
        ),
      );
}
