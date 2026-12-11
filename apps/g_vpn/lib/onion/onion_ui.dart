
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/countries.dart';
import '../design/flag.dart';
import '../design/g_icons.dart';
import '../design/meridian.dart';
import '../design/sheet.dart';
import '../i18n/strings.g.dart';
import '../vpn/vpn_controller.dart';
import 'onion_state.dart';

/// Onion mode's mark: three nested layers. Drawn, not an asset, so it takes
/// any colour and size.
class OnionGlyph extends StatelessWidget {
  const OnionGlyph({super.key, this.size = 20, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _OnionPainter(color ?? context.mer.violet),
      );
}

class _OnionPainter extends CustomPainter {
  _OnionPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 48;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * s
      ..strokeCap = StrokeCap.round;
    // One teardrop, scaled three times around the same base point.
    for (final k in const [1.0, .6, .25]) {
      final w = 14 * k, top = 28 - 22 * k;
      final path = Path()
        ..moveTo(24 * s, top * s)
        ..cubicTo((24 - w * .65) * s, (top + 9 * k) * s, (24 - w) * s, (28 + 2 * k) * s, (24 - w) * s, 30 * s)
        ..arcToPoint(Offset((24 + w) * s, 30 * s), radius: Radius.circular(w * s), clockwise: false)
        ..cubicTo((24 + w) * s, (28 + 2 * k) * s, (24 + w * .65) * s, (top + 9 * k) * s, 24 * s, top * s);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_OnionPainter old) => old.color != color;
}

/// The name of a way in ("auto", "snowflake", ...), as the sheet shows it.
String onionWayName(String? id) => switch (id) {
      'direct' => t.onion.ways.direct,
      'snowflake' => t.onion.ways.snowflake,
      'obfs4' => t.onion.ways.obfs4,
      'meek' => t.onion.ways.meek,
      'webtunnel' => t.onion.ways.webtunnel,
      'custom' => t.onion.ways.custom,
      _ => t.onion.ways.auto,
    };

String _waySub(String id) => switch (id) {
      'direct' => t.onion.ways.directSub,
      'snowflake' => t.onion.ways.snowflakeSub,
      'obfs4' => t.onion.ways.obfs4Sub,
      'webtunnel' => t.onion.ways.webtunnelSub,
      'meek' => t.onion.ways.meekSub,
      'custom' => t.onion.ways.customSub,
      _ => t.onion.ways.autoSub,
    };

/// A country's name for a circuit hop or the exit list (lower-case code in).
String onionCountry(String code) => countryName(code.toUpperCase(), code.toUpperCase());

/// What Onion mode is, behind the info button.
Future<void> showOnionInfo(BuildContext context) => showInfoSheet(
      context,
      color: context.mer.violet,
      title: t.onion.title,
      subtitle: t.onion.poweredBy,
      sections: [SheetSection.text(t.onion.title, t.onion.info)],
      button: t.common.gotIt,
    );

/// Starts Onion mode again with the saved settings, when it is running:
/// a new way in or exit only applies to a fresh circuit. Takes the
/// container, not a ref: the sheet that asks has closed by then.
Future<void> _restartIfOn(ProviderContainer container) async {
  final vpn = container.read(vpnProvider);
  if (vpn.tunnelId != VpnController.onionId || vpn.phase != VpnPhase.on) return;
  final c = container.read(vpnProvider.notifier);
  await c.disconnect();
  await c.connectTor();
}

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

/// Title row of the Onion sheets: the heading, and the info button.
class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
      child: Row(children: [
        Expanded(child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: m.text))),
        InfoIcon(onPressed: () => showOnionInfo(context)),
      ]),
    );
  }
}

/// A radio mark in the Onion violet.
class _Radio extends StatelessWidget {
  const _Radio(this.on);

  final bool on;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? m.violet : m.line, width: 2)),
      alignment: Alignment.center,
      child: on ? Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: m.violet)) : null,
    );
  }
}

// ── Ways in ─────────────────────────────────────────────────────────────

Future<void> showWaysInSheet(BuildContext context) => _sheet(context, const _WaysInSheet());

class _WaysInSheet extends ConsumerWidget {
  const _WaysInSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final settings = ref.watch(onionSettingsProvider).value ?? const OnionSettings();
    final remembered = ref.watch(torInfoProvider).value?.remembered;

    Future<void> pick(String id) async {
      final nav = Navigator.of(context);
      final container = ProviderScope.containerOf(context, listen: false);
      if (id == 'custom') {
        nav.pop();
        // The navigator outlives this sheet; its context opens the next one.
        await showCustomBridgesSheet(nav.context);
        return;
      }
      await ref.read(onionSettingsProvider.notifier).setWay(id);
      nav.pop();
      await _restartIfOn(container);
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetTitle(t.onion.waysIn),
            for (final id in onionWays)
              _WayRow(
                id: id,
                selected: settings.way == id,
                customCount: id == 'custom' ? settings.customBridges.length : 0,
                onTap: () => pick(id),
              ),
            if (remembered != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(children: [
                  Icon(GIcons.check, size: 16, color: m.good),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.onion.lastWorked(way: onionWayName(remembered)),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: m.muted),
                    ),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

class _WayRow extends StatelessWidget {
  const _WayRow({required this.id, required this.selected, required this.customCount, required this.onTap});

  final String id;
  final bool selected;
  final int customCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final name = id == 'custom' && customCount > 0 ? t.onion.ways.customCount(n: customCount) : onionWayName(id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        color: selected ? m.violet.withValues(alpha: .08) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: m.text)),
                      if (id == 'auto')
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: m.violet.withValues(alpha: .12), borderRadius: BorderRadius.circular(99)),
                          child: Text(t.onion.recommended,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: m.violet)),
                        ),
                    ]),
                    const SizedBox(height: 2),
                    Text(_waySub(id), style: TextStyle(fontSize: 13, color: m.muted)),
                  ]),
                ),
                const SizedBox(width: 12),
                if (id == 'custom' && !selected)
                  Icon(GIcons.caretRight, color: m.muted)
                else
                  _Radio(selected),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Custom bridges ──────────────────────────────────────────────────────

Future<void> showCustomBridgesSheet(BuildContext context) => _sheet(context, const _CustomBridgesSheet());

class _CustomBridgesSheet extends ConsumerStatefulWidget {
  const _CustomBridgesSheet();

  @override
  ConsumerState<_CustomBridgesSheet> createState() => _CustomBridgesSheetState();
}

class _CustomBridgesSheetState extends ConsumerState<_CustomBridgesSheet> {
  late final TextEditingController _text = TextEditingController(
    text: (ref.read(onionSettingsProvider).value?.customBridges ?? const []).join('\n'),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetTitle(t.onion.ways.custom),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _text,
                minLines: 4,
                maxLines: 8,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: TextInputType.multiline,
                style: m.monoStyle(size: 12),
                decoration: InputDecoration(
                  hintText: t.onion.customHint,
                  filled: true,
                  fillColor: m.surface2,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: FilledButton(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  final container = ProviderScope.containerOf(context, listen: false);
                  await ref.read(onionSettingsProvider.notifier).setCustomBridges(_text.text.split('\n'));
                  nav.pop();
                  await _restartIfOn(container);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: m.violet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(t.onion.save, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Exit country ────────────────────────────────────────────────────────

/// Countries with many Tor exits, so a pinned exit still connects quickly.
const onionExitCountries = ['de', 'nl', 'us', 'ch', 'se', 'fr', 'fi', 'ca', 'gb', 'at', 'no', 'ro', 'lu', 'pl', 'cz', 'is'];

Future<void> showExitCountrySheet(BuildContext context) => _sheet(context, const _ExitCountrySheet());

class _ExitCountrySheet extends ConsumerStatefulWidget {
  const _ExitCountrySheet();

  @override
  ConsumerState<_ExitCountrySheet> createState() => _ExitCountrySheetState();
}

class _ExitCountrySheetState extends ConsumerState<_ExitCountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final current = ref.watch(onionSettingsProvider).value?.exitCountry;
    final q = _query.trim().toLowerCase();
    final codes = [...onionExitCountries]..sort((a, b) => onionCountry(a).compareTo(onionCountry(b)));
    final shown = [for (final c in codes) if (q.isEmpty || onionCountry(c).toLowerCase().contains(q)) c];

    Future<void> pick(String? code) async {
      final nav = Navigator.of(context);
      final container = ProviderScope.containerOf(context, listen: false);
      await ref.read(onionSettingsProvider.notifier).setExitCountry(code);
      nav.pop();
      await _restartIfOn(container);
    }

    Widget row({required Widget lead, required String title, String? sub, required bool on, required VoidCallback onTap}) =>
        InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(children: [
                lead,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: m.text)),
                    if (sub != null) Text(sub, style: TextStyle(fontSize: 12, color: m.muted)),
                  ]),
                ),
                _Radio(on),
              ]),
            ),
          ),
        );

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetTitle(t.onion.exitCountry),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: t.onion.searchCountries,
                prefixIcon: const Icon(GIcons.magnifyingGlass),
                filled: true,
                fillColor: m.surface2,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (q.isEmpty)
                  row(
                    lead: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: m.violet.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)),
                      child: Icon(GIcons.globe, size: 20, color: m.violet),
                    ),
                    title: t.onion.anyCountry,
                    sub: t.onion.anyCountrySub,
                    on: current == null,
                    onTap: () => pick(null),
                  ),
                for (final c in shown)
                  row(
                    lead: SizedBox(width: 36, child: Center(child: CountryFlag(c, width: 30))),
                    title: onionCountry(c),
                    on: current == c,
                    onTap: () => pick(c),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small shared pieces ─────────────────────────────────────────────────

/// "Free", "No account", "Slower" style tag.
class OnionTag extends StatelessWidget {
  const OnionTag(this.text, {super.key, this.good = false});

  final String text;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: good ? m.good.withValues(alpha: .12) : m.surface2, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: good ? m.good : m.muted)),
    );
  }
}

/// You, three relays, the web: the whole idea in one line.
class OnionPathLine extends StatelessWidget {
  const OnionPathLine({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    Widget dot(Color c) => Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: c));
    Widget line(Color c) => Expanded(child: Container(height: 2, color: c.withValues(alpha: .35)));
    final label = TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: m.text);
    return ExcludeSemantics(
      child: Row(children: [
        Text(t.onion.you, style: label),
        const SizedBox(width: 6),
        line(m.violet), dot(m.violet), line(m.violet), dot(m.violet), line(m.violet), dot(m.good), line(m.good),
        const SizedBox(width: 6),
        Text(t.onion.web, style: label),
      ]),
    );
  }
}
