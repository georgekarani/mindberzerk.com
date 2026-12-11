import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/g_icons.dart';
import '../design/meridian.dart';
import '../i18n/strings.g.dart';
import '../rules/apps_screen.dart';
import '../rules/rules_store.dart';
import '../vpn/vpn_controller.dart';
import 'onion_state.dart';
import 'onion_ui.dart';

/// Servers › Onion: the one card that starts Onion mode, and its three
/// settings. Everything else lives behind the info button.
class OnionTab extends ConsumerWidget {
  const OnionTab({super.key, required this.openHome});

  /// Home shows the connection as it builds.
  final VoidCallback openHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final vpn = ref.watch(vpnProvider);
    final settings = ref.watch(onionSettingsProvider).value ?? const OnionSettings();
    final apps = ref.watch(rulesProvider).value?.excluded.length ?? 0;
    final onionOn = vpn.tunnelId == VpnController.onionId && vpn.phase == VpnPhase.on;
    final busy = vpn.phase == VpnPhase.connecting || vpn.phase == VpnPhase.disconnecting;

    void connect() {
      // Home tells the story (ring, steps, map); the connect runs on.
      openHome();
      ref.read(vpnProvider.notifier).connectTor();
    }

    Widget row(IconData icon, String label, String value, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: m.surface2, borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, size: 18, color: m.text),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: m.text))),
                Flexible(
                  child: Text(value,
                      textAlign: TextAlign.end, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: m.muted)),
                ),
                Icon(GIcons.caretRight, color: m.muted),
              ]),
            ),
          ),
        );

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        Material(
          color: m.surface,
          borderRadius: BorderRadius.circular(Meridian.rCard),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: m.violet.withValues(alpha: .12), borderRadius: BorderRadius.circular(18)),
                    alignment: Alignment.center,
                    child: const OnionGlyph(size: 34),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.onion.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: m.text)),
                        const SizedBox(height: 2),
                        Text(t.onion.poweredBy, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: m.muted)),
                      ]),
                    ),
                  ),
                  IconButton(
                    tooltip: t.common.about,
                    onPressed: () => showOnionInfo(context),
                    icon: Icon(GIcons.info, color: m.muted),
                  ),
                ]),
                const SizedBox(height: 18),
                const OnionPathLine(),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: busy ? null : onionOn ? () => ref.read(vpnProvider.notifier).disconnect() : connect,
                  icon: const Icon(GIcons.power, size: 20),
                  label: Text(onionOn ? t.onion.disconnect : t.onion.connect,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  style: FilledButton.styleFrom(
                    backgroundColor: onionOn ? m.good : m.violet,
                    foregroundColor: onionOn ? m.onButtonOn : Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OnionTag(t.onion.free, good: true),
                  OnionTag(t.onion.noAccount),
                  OnionTag(t.onion.slower),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: m.surface,
          borderRadius: BorderRadius.circular(Meridian.rCard),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            row(GIcons.door, t.onion.waysIn,
                settings.way == 'custom' ? t.onion.ways.customCount(n: settings.customBridges.length) : onionWayName(settings.way),
                () => showWaysInSheet(context)),
            Divider(height: 1, color: m.line),
            row(GIcons.flag, t.onion.exitCountry,
                settings.exitCountry == null ? t.onion.anyCountry : onionCountry(settings.exitCountry!),
                () => showExitCountrySheet(context)),
            Divider(height: 1, color: m.line),
            row(GIcons.squaresFour, t.onion.appsDirect, '$apps',
                () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'apps'), builder: (_) => const AppsScreen()))),
          ]),
        ),
      ],
    );
  }
}
