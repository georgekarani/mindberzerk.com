import '../alerts/alerts_screen.dart' show AlertsBell;
import '../design/g_icons.dart';
import '../design/meridian.dart';
import '../design/meridian_widgets.dart';
import '../design/theme_mode.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_network/g_network.dart' show Transport;

import '../design/wifi_name_prompt.dart';
import '../history/recents_row.dart';
import '../history/stats_screen.dart';
import '../onion/onion_home_card.dart';
import '../onion/onion_state.dart';
import '../onion/onion_ui.dart';
import '../i18n/strings.g.dart';
import '../map/full_map_screen.dart';
import '../map/g_map.dart';
import '../map/map_data.dart';
import '../map/server_sheet.dart';
import '../presets/presets_screen.dart';
import '../rules/apps_screen.dart';
import '../rules/rules_store.dart';
import '../rules/shield_screen.dart';
import '../tools/speed_screen.dart';
import '../tools/tools_providers.dart' show directSpeedProvider;
import '../vpn/vpn_controller.dart';
import 'connect_card.dart';
import 'dart:async';
import 'dart:math' as math;
import 'home_scan.dart';
import 'ip_sheet.dart';

/// Meridian home. A country map heads the page: exposed, it spotlights
/// where you are in red; protected, it flies to the server's region in
/// green with nearby free servers marked. The connection card overlaps the
/// map's lower edge, and everything below scrolls with it.
class MeridianHome extends ConsumerWidget {
  const MeridianHome({
    super.key,
    required this.openServers,
    required this.openTools,
    required this.openRules,
    required this.openPro,
  });

  final VoidCallback openServers;
  final VoidCallback openTools;
  final VoidCallback openRules;
  final VoidCallback openPro;

  /// Header 56, status line, clock and IP chip: the band at the top that
  /// the camera keeps clear.
  static const _overlayBand = 56.0 + 112.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final vpn = ref.watch(vpnProvider);
    final on = vpn.phase == VpnPhase.on;
    final busy = vpn.phase == VpnPhase.connecting || vpn.phase == VpnPhase.disconnecting;
    final paused = vpn.pausedUntil != null;
    final top = MediaQuery.paddingOf(context).top;
    // Onion mode replaces the server card and speaks in its own violet.
    final onion = ref.watch(onionActiveProvider);

    Future<void> connect() => connectFromHome(ref, openServers: openServers);
    void openMap() => FullMapScreen.open(context);

    final statusColor = on && (vpn.reconnecting || paused)
        ? m.warn
        : on
            ? m.good
            : busy
                ? (onion ? m.violet : m.warn)
                : m.bad;
    final status = switch (vpn.phase) {
      VpnPhase.on => paused
          ? t.home.status.paused
          : vpn.reconnecting
              ? t.home.status.reconnecting
              : t.home.status.protected,
      VpnPhase.connecting => onion ? t.onion.connecting : t.home.status.connecting,
      VpnPhase.disconnecting => t.home.status.stopping,
      VpnPhase.off => t.home.status.notProtected,
    };
    final statusIcon = on
        ? GDuo.shieldCheck
        : busy
            ? GDuo.arrowsClockwise
            : GDuo.shieldWarning;

    return LayoutBuilder(
      builder: (context, box) {
        // The map fills the page. A clear window under the status band
        // shows it; the cards ride up over it as a sheet when scrolled.
        final height = box.maxHeight;
        final window = (height * .40).clamp(220.0, 380.0);
        final sheetTop = top + _overlayBand + window;
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: _HomeMap(padding: EdgeInsets.fromLTRB(0, top + _overlayBand, 0, height - sheetTop)),
              ),
            ),
            // Keeps the header and status legible over any part of the map.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: top + _overlayBand + 24,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [m.bg.withValues(alpha: .92), m.bg.withValues(alpha: .55), m.bg.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: top),
                  _Header(onPro: openPro, onMap: openMap),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DuoIcon(statusIcon, size: 22, color: statusColor),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          status,
                          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.4, color: statusColor),
                        ),
                      ),
                      if (onion && on) ...[
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: m.violet.withValues(alpha: .12), borderRadius: BorderRadius.circular(99)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const OnionGlyph(size: 14),
                            const SizedBox(width: 4),
                            Text(t.onion.tab, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: m.violet)),
                          ]),
                        ),
                      ],
                    ],
                  ),
                  if (paused)
                    Center(
                      child: TextButton(
                        onPressed: () => ref.read(vpnProvider.notifier).resume(),
                        style: TextButton.styleFrom(foregroundColor: m.muted, minimumSize: const Size(48, 36)),
                        child: Text(
                          t.home.resumesAt(time: TimeOfDay.fromDateTime(vpn.pausedUntil!).format(context)),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                  else if (on)
                    Center(child: _Clock(since: vpn.connectedAt)),
                  const SizedBox(height: 8),
                  Center(child: _IpChip(onTap: () => showIpSheet(context, onHide: connect))),
                  if (vpn.error != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                      child: Text(vpn.error!, textAlign: TextAlign.center, style: TextStyle(color: m.bad, fontSize: 13)),
                    ),
                  // The window onto the map: a tap on a server marker opens its
                  // servers; anywhere else opens the full map.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) async {
                      final id = await _homeMap.currentState?.markerAt(d.globalPosition);
                      if (!context.mounted) return;
                      final hit = id == null ? null : ref.read(countryServersProvider).where((c) => c.code == id).firstOrNull;
                      if (hit != null) {
                        await showServerSheet(context, country: hit);
                      } else {
                        openMap();
                      }
                    },
                    child: SizedBox(height: window),
                  ),
                  // The sheet: opaque page colour so the map stays behind it.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: m.bg,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                      boxShadow: [BoxShadow(color: m.shadow, blurRadius: 24, offset: const Offset(0, -6))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (onion) ...[
                            const OnionHomeCard(),
                          ] else ...[
                            HomeConnectCard(openServers: openServers),
                            const PresetsRow(),
                            RecentsRow(openServers: openServers),
                          ],
                          if (!on) ...[const SizedBox(height: 14), _ScanCard(openServers: openServers)],
                          const SizedBox(height: 14),
                          const StatsCard(),
                          const SizedBox(height: 14),
                          _Tiles(openRules: openRules, openTools: openTools),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Home's map, reachable from the window above it for marker taps. Only
/// one Home exists at a time.
final _homeMap = GlobalKey<GMapState>();

/// The page-filling map behind Home. Exposed, it opens on the continent,
/// moves to the user's country outlined in red, then their spot; connecting,
/// it spins; protected, it flies into the server's country outlined in
/// green with nearby free servers. Taps go to the full map, not into this.
class _HomeMap extends ConsumerWidget {
  const _HomeMap({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = ref.watch(mapSceneProvider);
    final countries = ref.watch(countryServersProvider);
    return GMap(
      key: _homeMap,
      choreograph: true,
      padding: padding,
      scene: scene.mood == MapMood.protected ? scene.withMarkers([for (final c in countries) c.marker]) : scene,
    );
  }
}

/// Country and IP that sites see; opens the IP sheet.
class _IpChip extends ConsumerWidget {
  const _IpChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final identity = ref.watch(identityProvider);
    final (name, ip) = switch (identity) {
      AsyncData(:final value) => (approximatePlace(value.city, value.country), value.ip),
      AsyncError() => (t.home.ipFailed, null),
      _ => (t.home.ipChecking, null),
    };
    return Material(
      color: m.surface.withValues(alpha: .92),
      shape: StadiumBorder(side: BorderSide(color: m.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (name != null) Text(name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: m.text)),
                if (name != null && ip != null) const SizedBox(width: 8),
                if (ip != null) Text(ip, style: m.monoStyle(size: 13, color: m.muted)),
                const SizedBox(width: 6),
                Icon(GIcons.caretRight, size: 18, color: m.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.onPro, required this.onMap});

  final VoidCallback onPro;
  final VoidCallback onMap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final mode = ref.watch(themeModeProvider);
    final (icon, next, label) = switch (mode) {
      ThemeMode.system => (GIcons.circleHalf, ThemeMode.light, t.home.themeSystem),
      ThemeMode.light => (GIcons.sun, ThemeMode.dark, t.home.themeLight),
      ThemeMode.dark => (GIcons.moon, ThemeMode.system, t.home.themeDark),
    };
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 20),
          Image.asset('assets/brand/gvpn_mark.png', width: 26, height: 26),
          const SizedBox(width: 10),
          Text('G VPN', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.3, color: m.text)),
          const Spacer(),
          const AlertsBell(),
          IconButton(
            tooltip: t.map.open,
            onPressed: onMap,
            icon: Icon(GIcons.mapTrifold, color: m.muted),
          ),
          IconButton(
            tooltip: label,
            onPressed: () => ref.read(themeModeProvider.notifier).set(next),
            icon: Icon(icon, color: m.muted),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Material(
              color: m.brandSoft,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onPro,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(t.home.free, style: TextStyle(color: m.brand, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Ticks once a second, and only while connected and visible.
class _Clock extends StatefulWidget {
  const _Clock({required this.since});

  final DateTime? since;

  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Clock old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.since != null && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    } else if (widget.since == null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final since = widget.since;
    final d = since == null ? Duration.zero : DateTime.now().difference(since);
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}',
      style: context.mer.monoStyle(size: 14, color: context.mer.muted),
    );
  }
}


/// "This network": one verdict in its colour, the network's name, and three
/// facts (security, ping, lookups). When a VPN would fix what it found, one
/// button connects. While it checks, the Wi-Fi arcs pulse and the facts
/// shimmer.
class _ScanCard extends ConsumerWidget {
  const _ScanCard({required this.openServers});

  final VoidCallback openServers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final scan = ref.watch(networkScanProvider);
    final value = scan.value;
    final checking = scan.isLoading;
    Color tone(Tone level) => switch (level) {
          Tone.bad => m.bad,
          Tone.warn => m.warn,
          Tone.ok => m.good,
        };
    final verdictColor = checking || value == null ? m.muted : tone(value.verdictTone);
    final glyph = switch (value?.transport) {
      Transport.cellular => GIcons.cellSignalHigh,
      Transport.none => GIcons.wifiSlash,
      _ => GIcons.wifiHigh,
    };
    final name = value?.name ?? (value?.nameHidden == true ? t.home.network.wifi : null);

    return MerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(shape: BoxShape.circle, color: verdictColor.withValues(alpha: .12)),
              child: checking ? _Pulsing(child: Icon(glyph, size: 26, color: verdictColor)) : Icon(glyph, size: 26, color: verdictColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  checking ? t.home.network.checking : scan.hasError ? t.home.network.title : value!.verdict,
                  maxLines: 2,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: checking || scan.hasError ? m.text : verdictColor),
                ),
                const SizedBox(height: 2),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                  if (name != null) Text(name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: m.muted)),
                  if (value?.nameHidden == true)
                    _Link(t.home.network.showName, () => askForWifiNames(context, ref))
                  else if (!checking)
                    _Link(t.home.network.refresh, () => ref.invalidate(networkScanProvider)),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          Divider(height: 1, color: m.line),
          const SizedBox(height: 14),
          switch (scan) {
            AsyncData(:final value) when !checking => Row(children: [
                for (final (i, f) in value.facts.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: _Fact(fact: f, color: f.tone == Tone.ok ? m.text : tone(f.tone), iconColor: tone(f.tone))),
                ],
              ]),
            AsyncError() => Text(t.home.network.scanFailed, style: TextStyle(color: m.muted, fontSize: 13)),
            _ => Row(children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  const Expanded(child: _Shimmer(height: 44)),
                ],
              ]),
          },
          if (!checking && value != null && value.coverable) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: FilledButton.icon(
                onPressed: () => connectFromHome(ref, openServers: openServers),
                icon: DuoIcon(GDuo.shieldCheck, size: 18, color: verdictColor),
                label: Text(t.home.network.coverIt),
                style: FilledButton.styleFrom(
                  backgroundColor: verdictColor.withValues(alpha: .12),
                  foregroundColor: verdictColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(fontFamily: Meridian.sans, fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small text action inside the card's subtitle line.
class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: context.mer.brand,
          minimumSize: const Size(44, 36),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          tapTargetSize: MaterialTapTargetSize.padded,
          textStyle: const TextStyle(fontFamily: Meridian.sans, fontSize: 13, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      );
}

/// One fact: icon and label, then the value in its tone.
class _Fact extends StatelessWidget {
  const _Fact({required this.fact, required this.color, required this.iconColor});

  final ScanFact fact;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final (icon, label) = switch (fact.kind) {
      FactKind.security => (GIcons.lock, t.home.network.security),
      FactKind.ping => (GIcons.pulse, t.home.network.ping),
      FactKind.lookups => (GIcons.eye, t.home.network.lookups),
    };
    return Semantics(
      label: '$label: ${fact.value}',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(width: 6),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: m.muted))),
        ]),
        const SizedBox(height: 6),
        Text(fact.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }
}

/// A placeholder that shimmers while the check runs.
class _Shimmer extends StatefulWidget {
  const _Shimmer({required this.height});

  final double height;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = .5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(m.surface2, m.line, _c.value),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

/// Gently pulses its child while the check runs.
class _Pulsing extends StatefulWidget {
  const _Pulsing({required this.child});

  final Widget child;

  @override
  State<_Pulsing> createState() => _PulsingState();
}

class _PulsingState extends State<_Pulsing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: Tween(begin: .35, end: 1.0).animate(_c), child: widget.child);
}

class _Tiles extends ConsumerWidget {
  const _Tiles({required this.openRules, required this.openTools});

  final VoidCallback openRules;
  final VoidCallback openTools;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final rules = ref.watch(rulesProvider).value ?? const RulesState();
    final direct = ref.watch(directSpeedProvider).value;
    final auto = switch (rules.autoConnect) {
      AutoConnectChoice.off => t.common.off,
      AutoConnectChoice.open => t.home.tiles.autoOpen,
      AutoConnectChoice.any => t.home.tiles.autoAny,
    };
    final autoOn = rules.autoConnect != AutoConnectChoice.off;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.12,
      children: [
        _Tile(
          icon: GDuo.shieldCheck,
          tone: m.good,
          title: t.home.tiles.shield,
          sub: shieldLevelName(rules.shieldLevel),
          accessory: _Switch(on: rules.shield),
          onTap: () => ShieldScreen.open(context),
        ),
        _Tile(
          icon: GDuo.path,
          tone: m.brand,
          title: t.home.tiles.appsDirect,
          sub: rules.excluded.isEmpty ? t.home.tiles.appsAll : t.home.tiles.appsSkip(n: rules.excluded.length),
          accessory: rules.excluded.isEmpty ? null : _Count(rules.excluded.length),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AppsScreen())),
        ),
        _Tile(
          icon: GDuo.arrowsClockwise,
          tone: m.onBrand,
          title: t.home.tiles.autoConnect,
          sub: auto,
          filled: autoOn,
          spin: autoOn,
          accessory: autoOn ? const _OnChip() : null,
          onTap: openRules,
        ),
        _Tile(
          icon: GDuo.gauge,
          tone: m.warn,
          title: t.home.tiles.speed,
          sub: direct == null ? t.home.tiles.speedTap : t.home.tiles.speedDirect(mbps: direct.toStringAsFixed(1)),
          accessory: const _Bars(),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SpeedScreen())),
        ),
      ],
    );
  }
}

/// A home tile: an icon in a soft square, an accessory top-right that shows
/// state at a glance, and a title with one line of live detail.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.tone,
    required this.title,
    required this.sub,
    required this.onTap,
    this.accessory,
    this.filled = false,
    this.spin = false,
  });

  final DuoIconData icon;
  final Color tone;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final Widget? accessory;

  /// Brand-filled: the feature is actively doing something.
  final bool filled;
  final bool spin;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    final fg = filled ? m.onBrand : m.text;
    final iconColor = filled ? m.onBrand : tone;
    final iconBox = filled ? m.onBrand.withValues(alpha: .18) : tone.withValues(alpha: .13);
    return Material(
      color: filled ? m.brand : m.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Meridian.rCard),
        side: BorderSide(color: filled ? Colors.transparent : m.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Meridian.rCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: iconBox, borderRadius: BorderRadius.circular(14)),
                    child: spin ? _Spin(child: DuoIcon(icon, color: iconColor)) : DuoIcon(icon, color: iconColor),
                  ),
                  const Spacer(),
                  if (accessory != null) accessory!,
                ],
              ),
              const Spacer(),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg)),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: filled ? fg.withValues(alpha: .85) : m.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 24,
      padding: const EdgeInsets.all(3),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(color: on ? m.good : m.line, borderRadius: BorderRadius.circular(999)),
      child: Container(width: 18, height: 18, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.n);

  final int n;

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: m.brandSoft, borderRadius: BorderRadius.circular(999)),
      child: Text('$n', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: m.brand)),
    );
  }
}

class _OnChip extends StatelessWidget {
  const _OnChip();

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: m.onBrand.withValues(alpha: .18), borderRadius: BorderRadius.circular(999)),
      child: Text('ON', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: m.onBrand)),
    );
  }
}

/// Slow rotation for an active feature; still when animations are off.
class _Spin extends StatefulWidget {
  const _Spin({required this.child});

  final Widget child;

  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: widget.child);
}

/// Three bars breathing out of step: a meter that reads as "measuring".
class _Bars extends StatefulWidget {
  const _Bars();

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Container(
              width: 5,
              // Each bar is a third of a cycle behind the last.
              height: 9 + 17 * (0.5 + 0.5 * math.sin((_c.value + i / 3) * 2 * math.pi)),
              decoration: BoxDecoration(color: m.warn, borderRadius: BorderRadius.circular(3)),
            ),
          ],
        ],
      ),
    );
  }
}
