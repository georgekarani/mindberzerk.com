import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/meridian.dart';
import '../design/meridian_widgets.dart';
import '../vpn/vpn_api.g.dart';
import '../vpn/vpn_controller.dart';

/// Onion mode test panel. DEBUG BUILDS ONLY: [OnionDebugCard.maybe] returns
/// nothing in profile and release, so none of this (or its English-only
/// text) can reach users. The real Onion UI follows the approved mockup.
class OnionDebugCard extends ConsumerStatefulWidget {
  const OnionDebugCard._();

  /// The card in debug builds, an empty box everywhere else.
  static Widget maybe() => kDebugMode ? const OnionDebugCard._() : const SizedBox.shrink();

  @override
  ConsumerState<OnionDebugCard> createState() => _OnionDebugCardState();
}

class _OnionDebugCardState extends ConsumerState<OnionDebugCard> {
  /// "auto-blocked" simulates a network that blocks Tor (debug builds only),
  /// to watch Automatic fall back from direct to a bridge.
  static const _modes = ['auto', 'auto-blocked', 'direct', 'snowflake', 'obfs4', 'meek'];

  Timer? _poll;
  TorInfo? _info;
  String _mode = 'auto';

  @override
  void initState() {
    super.initState();
    // Tor reports progress natively; one cheap call a second while visible.
    _poll = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final info = await ref.read(vpnApiProvider).torInfo();
      if (mounted) setState(() => _info = info);
    } on Exception {
      // Host not ready (hot restart): try again next tick.
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final vpn = ref.watch(vpnProvider);
    final controller = ref.read(vpnProvider.notifier);
    final onion = vpn.tunnelId == VpnController.onionId;
    final busy = vpn.phase == VpnPhase.connecting || vpn.phase == VpnPhase.disconnecting;
    final info = _info;
    final circuit = info?.circuit.map((c) => c.toUpperCase()).join('  >  ') ?? '';

    TextStyle mono(Color c) => TextStyle(fontFamily: Meridian.mono, fontSize: 12, color: c);

    return MerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ONION (DEBUG)', style: mono(m.muted)),
          const SizedBox(height: 8),
          Text('phase ${vpn.phase.name}${onion ? '  onion' : ''}', style: mono(m.text)),
          Text('bootstrap ${info?.bootstrapPercent ?? 0}%', style: mono(m.text)),
          if (info?.bridge != null) Text('via ${info!.bridge}', style: mono(m.text)),
          if (circuit.isNotEmpty) Text('circuit $circuit', style: mono(m.text)),
          if (info?.error != null) Text('error ${info!.error}', style: mono(m.bad)),
          if (vpn.error != null) Text(vpn.error!, style: mono(m.bad)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final mode in _modes)
                ChoiceChip(
                  label: Text(mode),
                  selected: _mode == mode,
                  onSelected: busy || vpn.phase == VpnPhase.on ? null : (_) => setState(() => _mode = mode),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // One primary button: Connect when off, Disconnect when on.
              FilledButton(
                onPressed: busy
                    ? null
                    : vpn.phase == VpnPhase.on
                        ? controller.disconnect
                        : () => controller.connectTor(bridgeMode: _mode),
                child: Text(vpn.phase == VpnPhase.on ? 'Disconnect' : 'Connect'),
              ),
              OutlinedButton(
                onPressed: busy || vpn.phase == VpnPhase.on ? null : () => controller.connectTor(exitCountry: 'de', bridgeMode: _mode),
                child: const Text('Exit DE'),
              ),
              OutlinedButton(
                onPressed: onion && vpn.phase == VpnPhase.on ? () => ref.read(vpnApiProvider).newTorIdentity() : null,
                child: const Text('New identity'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
