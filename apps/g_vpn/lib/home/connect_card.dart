import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/connect_motion.dart';
import '../design/countries.dart';
import '../design/flag.dart';
import '../design/g_icons.dart';
import '../design/meridian.dart';
import '../design/meridian_widgets.dart';
import '../gservers/stealth.dart';
import '../design/sheet.dart';
import '../i18n/strings.g.dart';
import '../rules/rules_store.dart';
import '../servers/community.dart';
import '../vpn/fallback.dart';
import '../vpn/tunnel_store.dart';
import '../vpn/vpn_controller.dart';
import 'home_scan.dart';

/// How many distinct countries the "picked from" row looks across.
const _pickedFromDepth = 12;

/// The one connect action Home offers, from the card and the IP sheet:
/// resume a pause, else connect the selected server, else the free server
/// the Worker ranks best right now. With nothing to connect to, it opens
/// Servers.
Future<void> connectFromHome(WidgetRef ref, {required VoidCallback openServers}) async {
  final vpn = ref.read(vpnProvider);
  final controller = ref.read(vpnProvider.notifier);
  if (vpn.pausedUntil != null) return controller.resume();
  if (vpn.phase != VpnPhase.off) return;

  final choice = ref.read(tunnelsProvider).value?.choice;
  if (choice is CommunityChoice) return connectFreeWithFallback(ref, choice.server);
  if (choice != null) return controller.connect(choice);

  final best = ref.read(communityProvider).value?.servers.firstOrNull;
  if (best == null) {
    openServers();
    return;
  }
  await connectFreeWithFallback(ref, best);
}

/// Protocol label for a choice, shared by both card states.
/// [stealth] is the way a G Server connection actually went, when known.
String protocolOf(ServerChoice choice, {GProtocol? stealth}) => switch (choice) {
      OwnServer() => switch (stealth) {
          GProtocol.reality => t.gs.stealthVia(way: 'Reality'),
          GProtocol.amneziawg => t.gs.stealthVia(way: 'AmneziaWG'),
          _ => t.home.card.wireguard,
        },
      CommunityChoice(:final server) =>
        server.sstpHost != null ? 'SSTP' : t.home.card.openvpn(proto: server.proto.toUpperCase()),
    };

/// Home's main card. Ready: what Connect will do. Connecting: the shield
/// emblem and its steps. Protected: where the traffic comes out, with
/// Disconnect and Change. Between connecting and protected it holds the
/// finished emblem for a moment, so the change is felt, not just seen.
class HomeConnectCard extends ConsumerStatefulWidget {
  const HomeConnectCard({super.key, required this.openServers});

  final VoidCallback openServers;

  @override
  ConsumerState<HomeConnectCard> createState() => _HomeConnectCardState();
}

class _HomeConnectCardState extends ConsumerState<HomeConnectCard> {
  static const _celebrate = Duration(milliseconds: 1100);

  bool _celebrating = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vpnProvider.select((s) => s.phase), (was, now) {
      if (was == VpnPhase.connecting && now == VpnPhase.on && !MediaQuery.disableAnimationsOf(context)) {
        setState(() => _celebrating = true);
        _timer?.cancel();
        _timer = Timer(_celebrate, () {
          if (mounted) setState(() => _celebrating = false);
        });
      }
    });
    final vpn = ref.watch(vpnProvider);
    final choice = ref.watch(tunnelsProvider).value?.choice;
    final Widget card;
    if (vpn.phase == VpnPhase.connecting || (_celebrating && vpn.phase == VpnPhase.on)) {
      card = _ConnectingCard(choice: choice, done: vpn.phase == VpnPhase.on);
    } else if (vpn.phase == VpnPhase.on && choice != null) {
      card = _ProtectedCard(choice: choice, vpn: vpn, openServers: widget.openServers);
    } else {
      card = _ReadyCard(choice: choice, phase: vpn.phase, openServers: widget.openServers);
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, if (current != null) current]),
      child: KeyedSubtree(key: ValueKey(card.runtimeType), child: card),
    );
  }
}

/// A connect in progress: the shield emblem, three steps and the server.
/// The steps advance on a short clock (engines report no finer progress);
/// the last one holds until the tunnel is really up.
class _ConnectingCard extends ConsumerStatefulWidget {
  const _ConnectingCard({required this.choice, required this.done});

  final ServerChoice? choice;
  final bool done;

  @override
  ConsumerState<_ConnectingCard> createState() => _ConnectingCardState();
}

class _ConnectingCardState extends ConsumerState<_ConnectingCard> {
  static const _stepEvery = Duration(milliseconds: 900);

  int _step = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_stepEvery, (t) {
      if (_step >= 2) return t.cancel();
      setState(() => _step++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final c = widget.choice;
    final done = widget.done;
    MotionStepState state(int i) => done || i < _step
        ? MotionStepState.done
        : i == _step
            ? MotionStepState.active
            : MotionStepState.pending;
    return MerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            ShieldEmblem(done: done, tone: m.brand, doneTone: m.good),
            const SizedBox(width: 18),
            Expanded(
              child: Column(children: [
                MotionStep(label: t.home.card.stepRoute, state: state(0), tone: m.brand),
                MotionStep(label: t.home.card.stepHandshake, state: state(1), tone: m.brand),
                MotionStep(label: t.home.card.stepEncrypt, state: state(2), tone: m.brand),
              ]),
            ),
          ]),
          if (c != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: m.surface2, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                if (c.countryCode != null)
                  CountryFlag(c.countryCode!, width: 24)
                else
                  Icon(GIcons.hardDrives, size: 20, color: m.brand),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: m.text)),
                ),
                const SizedBox(width: 8),
                Text(protocolOf(c), style: m.monoStyle(size: 12, color: m.muted)),
              ]),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: done ? null : () => ref.read(vpnProvider.notifier).cancelConnect(),
              style: OutlinedButton.styleFrom(
                foregroundColor: m.text,
                side: BorderSide(color: m.line, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(t.common.cancel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyCard extends ConsumerWidget {
  const _ReadyCard({required this.choice, required this.phase, required this.openServers});

  final ServerChoice? choice;
  final VpnPhase phase;
  final VoidCallback openServers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final c = choice;
    final community = ref.watch(communityProvider);
    final busy = phase == VpnPhase.connecting || phase == VpnPhase.disconnecting;
    final fastest = c == null;
    final failed = fastest && community.hasError && !community.hasValue;
    final waiting = fastest && !community.hasValue && !failed;

    final VoidCallback? onPressed = busy || waiting
        ? null
        : failed
            ? () => ref.invalidate(communityProvider)
            : () => connectFromHome(ref, openServers: openServers);

    return MerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Badge(
                child: c == null
                    ? DuoIcon(GDuo.lightning, color: m.brand)
                    : c.countryCode != null
                        ? CountryFlag(c.countryCode!, width: 26)
                        : DuoIcon(GDuo.hardDrives, color: m.brand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!fastest) _Label(t.home.card.selected),
                    Text(
                      c == null ? t.home.fastest.title : c.name,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: m.text),
                    ),
                    const SizedBox(height: 3),
                    if (c == null)
                      _PickedFrom(community: community, failed: failed)
                    else
                      Text(protocolOf(c), style: TextStyle(fontSize: 13, color: m.muted)),
                  ],
                ),
              ),
              if (fastest)
                IconButton(
                  tooltip: t.home.fastest.how,
                  icon: Icon(GIcons.info, color: m.muted),
                  onPressed: () => showInfoSheet(
                    context,
                    icon: GIcons.lightning,
                    title: t.home.fastest.title,
                    sections: [SheetSection.text(t.home.fastest.how, t.home.fastest.sheetBody)],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontFamily: Meridian.sans, fontSize: 17, fontWeight: FontWeight.w800),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy || waiting)
                    SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: m.muted))
                  else
                    Icon(failed ? GIcons.arrowClockwise : GIcons.power, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    busy
                        ? (phase == VpnPhase.connecting ? t.home.status.connecting : t.home.status.stopping)
                        : waiting
                            ? t.home.fastest.finding
                            : failed
                                ? t.common.retry
                                : t.common.connect,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Align(alignment: Alignment.centerRight, child: MerAction(t.home.pickServer, onPressed: openServers)),
        ],
      ),
    );
  }
}

/// "Picked from" and the flags of the best-ranked countries.
class _PickedFrom extends StatelessWidget {
  const _PickedFrom({required this.community, required this.failed});

  final AsyncValue<CommunityList> community;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    if (failed) return Text(t.home.fastest.failed, style: TextStyle(fontSize: 13, color: m.bad));
    final servers = community.value?.servers ?? const [];
    final codes = <String>{for (final s in servers.take(_pickedFromDepth * 4)) s.countryCode.toUpperCase()}
        .take(_pickedFromDepth)
        .toList();
    if (codes.isEmpty) return Text(t.home.fastest.finding, style: TextStyle(fontSize: 13, color: m.muted));
    final shown = codes.take(3).toList();
    return Row(
      children: [
        Text(t.home.fastest.pickedFrom, style: TextStyle(fontSize: 13, color: m.muted)),
        for (final code in shown) ...[const SizedBox(width: 6), CountryFlag(code, width: 18)],
        if (codes.length > shown.length) ...[
          const SizedBox(width: 6),
          Text(t.home.fastest.more(n: codes.length - shown.length),
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: m.muted)),
        ],
      ],
    );
  }
}

class _ProtectedCard extends ConsumerWidget {
  const _ProtectedCard({required this.choice, required this.vpn, required this.openServers});

  final ServerChoice choice;
  final VpnState vpn;
  final VoidCallback openServers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final shield = ref.watch(rulesProvider.select((r) => r.value?.shield ?? true));
    final id = ref.watch(identityProvider).value;
    final code = choice.countryCode ?? (id?.country?.length == 2 ? id!.country : null);
    final country = code == null ? null : countryName(code, code);
    // The city only once the IP lookup agrees with the server's country:
    // until then it still describes the address from before connecting.
    final city = id?.country?.toUpperCase() == code?.toUpperCase() ? id?.city : null;
    final place = [city, country].whereType<String>().where((s) => s.isNotEmpty).join(', ');

    return MerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Badge(
                color: m.good.withValues(alpha: .12),
                child: code != null ? CountryFlag(code, width: 26) : Icon(GIcons.hardDrives, color: m.good),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label(t.home.card.browsingFrom),
                    Text(
                      place.isEmpty ? choice.name : place,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: m.text),
                    ),
                    const SizedBox(height: 2),
                    Text('${choice.name} · ${protocolOf(choice, stealth: vpn.stealth)}', style: m.monoStyle(size: 12, color: m.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: vpn.phase == VpnPhase.on ? () => ref.read(vpnProvider.notifier).disconnect() : null,
                    icon: const Icon(GIcons.power, size: 18),
                    label: Text(t.home.card.disconnect),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: m.bad,
                      side: BorderSide(color: m.bad.withValues(alpha: .55), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: const TextStyle(fontFamily: Meridian.sans, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: openServers,
                    icon: const Icon(GIcons.arrowsLeftRight, size: 18),
                    label: Text(t.home.card.change),
                    style: FilledButton.styleFrom(
                      backgroundColor: m.surface2,
                      foregroundColor: m.text,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: const TextStyle(fontFamily: Meridian.sans, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _Stat(label: t.home.card.downloaded, value: formatBytes(vpn.rxBytes), mono: true)),
              const SizedBox(width: 8),
              Expanded(child: _Stat(label: t.home.card.uploaded, value: formatBytes(vpn.txBytes), mono: true)),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                  label: t.home.card.shield,
                  value: shield ? t.home.card.enabled : t.common.off,
                  color: shield ? m.good : m.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bytes as KB, MB or GB.
String formatBytes(int b) {
  if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(0)} KB';
  if (b < 1024 * 1024 * 1024) return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(b / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

class _Badge extends StatelessWidget {
  const _Badge({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color ?? context.mer.brandSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Text(
          text,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .6, color: context.mer.muted),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.mono = false, this.color});

  final String label;
  final String value;
  final bool mono;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final fg = color ?? m.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(color: m.surface2, borderRadius: BorderRadius.circular(Meridian.rChip)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .4, color: m.muted)),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: mono
                  ? m.monoStyle(size: 14, color: fg)
                  : TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
