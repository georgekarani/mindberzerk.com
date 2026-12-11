import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../analytics/events.dart';
import '../design/g_icons.dart';
import '../design/list_ui.dart';
import '../design/meridian.dart';
import '../home/connect_card.dart' show formatBytes;
import '../i18n/strings.g.dart';

const _playUrl = 'https://play.google.com/store/apps/details?id=com.mindberzerk.gvpn';

/// The universal APK, uploaded beside each Play release, for places where
/// Play cannot be reached. Overridable per build.
const _apkUrl = String.fromEnvironment('APK_URL', defaultValue: 'https://cdn.mindberzerk.com/gvpn/g-vpn.apk');

const _app = MethodChannel('com.mindberzerk.gvpn/app');

/// This install's APK when it is one file that can be sent as is; null for
/// a Play install split into parts.
Future<({String path, int bytes})?> _sendableApk() async {
  try {
    final m = await _app.invokeMapMethod<String, Object?>('apk');
    if (m == null || (m['splits'] as num? ?? 1) > 0) return null;
    return (path: m['path'] as String, bytes: (m['bytes'] as num).toInt());
  } on PlatformException {
    return null;
  }
}

/// Share G VPN: a QR code for Play, the app itself (works with no internet,
/// over Nearby Share or Bluetooth), or a link. Every choice is counted.
class ShareAppSheet extends StatefulWidget {
  const ShareAppSheet({super.key});

  static Future<void> show(BuildContext context) {
    Events.share('open');
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: context.mer.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const ShareAppSheet(),
    );
  }

  @override
  State<ShareAppSheet> createState() => _ShareAppSheetState();
}

class _ShareAppSheetState extends State<ShareAppSheet> {
  late final Future<({String path, int bytes})?> _apk = _sendableApk();
  bool _busy = false;

  /// Sends the installed APK as "G VPN.apk".
  Future<void> _sendApp(String path) async {
    setState(() => _busy = true);
    try {
      // share_plus copies the file into its own share cache, under this name.
      final r = await SharePlus.instance.share(ShareParams(
        files: [XFile(path, mimeType: 'application/vnd.android.package-archive')],
        fileNameOverrides: ['G VPN.apk'],
      ));
      Events.share('apk', done: r.status == ShareResultStatus.success);
    } on Exception {
      Events.share('apk', done: false);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendLink(String method, String url) async {
    final r = await SharePlus.instance.share(ShareParams(text: t.share.appMessage(url: url)));
    Events.share(method, done: r.status == ShareResultStatus.success);
  }

  @override
  Widget build(BuildContext context) {
    final m = context.mer;

    Widget option(IconData icon, Color tone, String title, String sub, VoidCallback? onTap) => ListItem(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: tone.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 22, color: tone),
          ),
          title: title,
          subtitle: sub,
          trailing: Icon(GIcons.caretRight, size: 16, color: m.muted),
          onTap: onTap,
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Text(t.share.appTitle, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: m.text)),
            ),
            InfoAction(title: t.share.appTitle, body: t.share.appInfo, icon: GIcons.shareNetwork, color: m.brand),
          ]),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              // Showing the code is the QR way of sharing; count it once.
              onTap: () => Events.share('qr'),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: QrImageView(data: _playUrl, size: 168, backgroundColor: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(t.share.appScanHint, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m.muted)),
          const SizedBox(height: 12),
          FutureBuilder(
            future: _apk,
            builder: (context, snap) {
              final apk = snap.data;
              return Column(children: [
                if (apk != null)
                  option(GIcons.package, m.good, t.share.appSendApp, t.share.appSendAppSub(size: formatBytes(apk.bytes)),
                      _busy ? null : () => _sendApp(apk.path))
                else
                  option(GIcons.package, m.good, t.share.appDownload, t.share.appDownloadSub, () => _sendLink('apk_link', _apkUrl)),
                option(GIcons.link, m.brand, t.share.appSendLink, t.share.appSendLinkSub, () => _sendLink('link', _playUrl)),
              ]);
            },
          ),
        ],
      ),
    );
  }
}
