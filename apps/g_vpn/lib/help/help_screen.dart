import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analytics/events.dart';
import '../design/g_icons.dart';
import '../design/list_ui.dart';
import '../design/meridian.dart';
import '../design/meridian_widgets.dart';
import '../home/connect_card.dart' show formatBytes;
import '../i18n/strings.g.dart';
import '../tools/tool_widgets.dart';
import 'help_api.dart';

/// Monthly data limits offered, in MB; 0 is no limit.
const _limits = [500, 1000, 2000, 5000, 0];

/// "Help someone connect": one switch, three counts, three rules.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = context.mer;
    final s = ref.watch(helpProvider).value ?? const HelpStatus();
    final ctl = ref.read(helpProvider.notifier);

    final (status, tone) = switch (s) {
      HelpStatus(on: false) => (t.common.off, m.muted),
      HelpStatus(active: true) => (t.tools.helpOnNow, m.good),
      HelpStatus(paused: 'wifi') => (t.tools.helpWaitingWifi, m.warn),
      HelpStatus(paused: 'charging') => (t.tools.helpWaitingCharging, m.warn),
      HelpStatus(paused: 'limit') => (t.tools.helpLimitReached, m.warn),
      _ => (t.tools.helpStarting, m.muted),
    };

    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: m.surface2, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, maxLines: 1, style: m.monoStyle(size: 20, color: m.text)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: m.muted)),
            ]),
          ),
        );

    return ToolPage(
      title: t.tools.helpTitle,
      icon: GIcons.handHeart,
      color: m.good,
      info: t.tools.helpInfo,
      children: [
        MerCard(
          child: Column(children: [
            Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: m.good.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                child: Icon(GIcons.handHeart, size: 26, color: m.good),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.tools.helpTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: m.text)),
                  const SizedBox(height: 2),
                  Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tone)),
                ]),
              ),
              Switch(
                value: s.on,
                onChanged: (on) {
                  Events.help(on ? 'on' : 'off');
                  ctl.setOn(on);
                },
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              stat('${s.today}', t.tools.helpedToday),
              const SizedBox(width: 10),
              stat('${s.month}', t.tools.helpThisMonth),
              const SizedBox(width: 10),
              stat(formatBytes(s.monthBytes), t.tools.helpShared),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        ListGroup(children: [
          ListItem(
            title: t.tools.helpWifiOnly,
            trailing: Switch(
              value: s.wifiOnly,
              onChanged: (v) {
                Events.help(v ? 'wifi_only_on' : 'wifi_only_off');
                ctl.setRules(wifiOnly: v);
              },
            ),
          ),
          ListItem(
            title: t.tools.helpChargingOnly,
            trailing: Switch(
              value: s.chargingOnly,
              onChanged: (v) {
                Events.help(v ? 'charging_only_on' : 'charging_only_off');
                ctl.setRules(chargingOnly: v);
              },
            ),
          ),
          ListItem(
            title: t.tools.helpDataLimit,
            subtitle: _limitName(s.limitMb),
            trailing: Icon(GIcons.caretRight, size: 16, color: m.muted),
            onTap: () async {
              final picked = await _pickLimit(context, s.limitMb);
              if (picked == null) return;
              Events.help('limit_$picked');
              await ctl.setRules(limitMb: picked);
            },
          ),
        ]),
      ],
    );
  }
}

String _limitName(int mb) => switch (mb) {
      0 => t.tools.helpNoLimit,
      < 1000 => '$mb MB',
      _ => '${(mb / 1000).toStringAsFixed(mb % 1000 == 0 ? 0 : 1)} GB',
    };

Future<int?> _pickLimit(BuildContext context, int current) => showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final m = context.mer;
        return SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(t.tools.helpDataLimit, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: m.text)),
              ),
            ),
            for (final mb in _limits)
              ListTile(
                title: Text(_limitName(mb)),
                trailing: mb == current ? Icon(GIcons.check, color: m.brand) : null,
                onTap: () => Navigator.of(context).pop(mb),
              ),
            const SizedBox(height: 8),
          ]),
        );
      },
    );
