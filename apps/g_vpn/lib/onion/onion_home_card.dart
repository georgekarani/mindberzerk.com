import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/meridian.dart';
import '../i18n/strings.g.dart';
import '../vpn/vpn_controller.dart';
import 'onion_state.dart';
import 'onion_ui.dart';

/// Home's card while Onion mode runs, in place of the server card:
/// tor's progress while it builds, the three hops once it is up.
class OnionHomeCard extends ConsumerWidget {
  const OnionHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vpn = ref.watch(vpnProvider);
    return vpn.phase == VpnPhase.on ? const _Connected() : const _Connecting();
  }
}

class _Connecting extends ConsumerWidget {
  const _Connecting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final info = ref.watch(torInfoProvider).value;
    final mode = ref.watch(onionSettingsProvider.select((s) => s.value?.way ?? 'auto'));
    final percent = (info?.bootstrapPercent ?? 0).clamp(0, 100);
    // tor's bootstrap phases: under 25 reaching the network (or a bridge),
    // to 75 fetching the relay list, then building circuits.
    final step = percent < 25 ? 0 : percent < 75 ? 1 : 2;

    Widget stepRow(int i, String label) {
      final done = i < step, now = i == step;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? m.violet : null,
              border: done ? null : Border.all(color: now ? m.violet : m.line, width: 2),
            ),
            alignment: Alignment.center,
            child: done
                ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                : now
                    ? Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: m.violet))
                    : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: TextStyle(fontSize: 14, fontWeight: now ? FontWeight.w700 : FontWeight.w600, color: i > step ? m.muted : m.text)),
          ),
        ]),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: percent / 100),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => CircularProgressIndicator(
                    value: v,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                    color: m.violet,
                    backgroundColor: m.violet.withValues(alpha: .15),
                  ),
                ),
              ),
              Text('$percent%', style: m.monoStyle(size: 26, weight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(children: [
              stepRow(0, t.onion.stepReach),
              stepRow(1, t.onion.stepRelays),
              stepRow(2, t.onion.stepCircuit),
            ]),
          ),
        ]),
        if (info?.bridge != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: m.violet.withValues(alpha: .10), borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              Icon(Icons.door_front_door_outlined, size: 18, color: m.violet),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.onion.via(way: onionWayName(info!.bridge)),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: m.text)),
              ),
              if (mode == 'auto') Text(t.onion.ways.auto, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m.muted)),
            ]),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => ref.read(vpnProvider.notifier).cancelTor(),
          style: OutlinedButton.styleFrom(
            foregroundColor: m.text,
            minimumSize: const Size.fromHeight(52),
            side: BorderSide(color: m.line, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text(t.onion.cancel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _Connected extends ConsumerStatefulWidget {
  const _Connected();

  @override
  ConsumerState<_Connected> createState() => _ConnectedState();
}

class _ConnectedState extends ConsumerState<_Connected> {
  /// Shows "New circuit, new exit" on the button for a moment after a tap.
  bool _renewed = false;
  Timer? _renewedTimer;

  @override
  void dispose() {
    _renewedTimer?.cancel();
    super.dispose();
  }

  Future<void> _newIdentity() async {
    final ok = await ref.read(vpnApiProvider).newTorIdentity();
    if (!ok || !mounted) return;
    setState(() => _renewed = true);
    _renewedTimer?.cancel();
    _renewedTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _renewed = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final info = ref.watch(torInfoProvider).value;
    final circuit = splitCircuit(info?.circuit ?? const []);

    Widget hop({required Widget badge, required String name, required Color tone}) => Expanded(
          child: Column(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
              alignment: Alignment.center,
              child: badge,
            ),
            const SizedBox(height: 6),
            Text(name,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: m.text)),
          ]),
        );
    Widget code(String c, Color tone) => Text(c.toUpperCase(), style: m.monoStyle(size: 12, weight: FontWeight.w600, color: tone));
    Widget arrow() => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Icon(Icons.chevron_right_rounded, size: 16, color: m.muted),
        );
    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: Material(
            color: m.surface2,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(icon, size: 20, color: m.text),
                    const SizedBox(height: 6),
                    Text(label,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: m.text)),
                  ]),
                ),
              ),
            ),
          ),
        );

    // The first hop: a bridge when one is used (it has no public country),
    // else the guard relay. Then the middle relays, then the exit.
    final first = circuit.viaBridge
        ? hop(badge: Icon(Icons.vpn_lock_outlined, size: 18, color: m.violet), name: t.onion.bridge, tone: m.violet)
        : circuit.middles.isNotEmpty
            ? hop(badge: code(circuit.middles.first, m.violet), name: onionCountry(circuit.middles.first), tone: m.violet)
            : hop(badge: Icon(Icons.more_horiz_rounded, color: m.violet), name: t.onion.relay, tone: m.violet);
    final middle = circuit.viaBridge ? circuit.middles.firstOrNull : circuit.middles.elementAtOrNull(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(child: Text(t.onion.hops, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: m.text))),
          if (info?.bridge != null)
            Text(t.onion.via(way: onionWayName(info!.bridge)), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: m.muted)),
        ]),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          first,
          arrow(),
          middle != null
              ? hop(badge: code(middle, m.violet), name: onionCountry(middle), tone: m.violet)
              : hop(badge: Icon(Icons.more_horiz_rounded, color: m.violet), name: t.onion.relay, tone: m.violet),
          arrow(),
          circuit.exit != null
              ? hop(badge: code(circuit.exit!, m.good), name: t.onion.exitHop(country: circuit.exit!.toUpperCase()), tone: m.good)
              : hop(badge: Icon(Icons.more_horiz_rounded, color: m.good), name: t.onion.relay, tone: m.good),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          action(Icons.refresh_rounded, _renewed ? t.onion.newIdentityDone : t.onion.newIdentity, _newIdentity),
          const SizedBox(width: 8),
          action(Icons.flag_outlined, t.onion.exitCountry, () => showExitCountrySheet(context)),
          const SizedBox(width: 8),
          action(Icons.door_front_door_outlined, t.onion.waysIn, () => showWaysInSheet(context)),
        ]),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => ref.read(vpnProvider.notifier).disconnect(),
          icon: const Icon(Icons.power_settings_new_rounded, size: 20),
          label: Text(t.onion.disconnect, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          style: FilledButton.styleFrom(
            backgroundColor: m.buttonOn,
            foregroundColor: m.onButtonOn,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ],
    );
  }
}
