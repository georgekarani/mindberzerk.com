/// When a free server will not connect: try the next best ones, then Onion.
///
/// Most failed connects come from networks that block VPN protocols, where
/// one more free server rarely helps but Tor with bridges usually does. So a
/// connect from Home walks a short list of free servers and, if none comes
/// up, starts Onion mode with automatic bridges instead of leaving the user
/// on an error.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analytics/events.dart';
import '../i18n/strings.g.dart';
import '../servers/community.dart';
import 'community_server.dart';
import 'tunnel_store.dart';
import 'vpn_controller.dart';

/// Free servers tried, the user's pick included, before switching to Onion.
const kFallbackServers = 3;

/// True while an Onion session started by the fallback is up or starting,
/// so the Onion card can say why it appeared. Cleared when the VPN stops.
final onionFallbackProvider = NotifierProvider<OnionFallback, bool>(OnionFallback.new);

class OnionFallback extends Notifier<bool> {
  @override
  bool build() {
    ref.listen<VpnState>(vpnProvider, (prev, next) {
      if (prev != null && prev.phase != VpnPhase.off && next.phase == VpnPhase.off) {
        state = false;
      }
    });
    return false;
  }

  void mark() => state = true;
}

/// Connects [first], then the next best free servers, then Onion mode.
/// Stops at once when the user cancels or declines the VPN permission.
Future<void> connectFreeWithFallback(WidgetRef ref, CommunityServer first) async {
  final vpn = ref.read(vpnProvider.notifier);
  final tunnels = ref.read(tunnelsProvider.notifier);
  final fallback = ref.read(onionFallbackProvider.notifier);
  final ranked = ref.read(communityProvider).value?.servers ?? const <CommunityServer>[];
  final candidates = [
    first,
    ...ranked.where((s) => s.id != first.id).take(kFallbackServers - 1),
  ];

  for (final server in candidates) {
    await tunnels.selectCommunity(server);
    await vpn.connect(CommunityChoice(server));
    final s = ref.read(vpnProvider);
    if (s.phase != VpnPhase.off) return;
    // No error means the user cancelled; a refused permission ends it too.
    if (s.error == null || s.error == t.errors.notAuthorized) return;
  }

  Events.onionFallback();
  fallback.mark();
  await vpn.connectTor(bridgeMode: 'auto');
}
