import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import '../../design/components/chrome_theme.dart';
import '../../design/components/themed_button.dart';
import '../../design/components/themed_scaffold.dart';
import '../../design/tokens/radii.dart';
import '../../design/tokens/spacing.dart';
import '../permissions/permission_guide.dart';

/// THE ONLY DOOR TO THE ACCESSIBILITY SETTINGS INTENT.
///
/// ─── WHY THIS FILE EXISTS AT ALL ────────────────────────────────────────────
///
/// Play rejected 6.0.x twice on the same day: "Accessibility API policy:
/// Missing prominent disclosure". A prominent disclosure must be shown IN THE
/// APP, BEFORE the permission is requested, must not be buried behind a tap
/// most users never make, and must be accepted by an affirmative action.
///
/// So `openAccessibilitySettings()` is unreachable except through
/// [requestGestureService]. Treat that as a hard invariant, the same shape as
/// the no-SnackBar and no-bare-update rules:
///
///   grep -rn "openAccessibilitySettings" lib/ \
///     | grep -v "accessibility_disclosure.dart"
///
/// must come back empty. A second call site that skips this screen is a second
/// rejection, and it will look identical to working code.
///
/// ─── WHY A ROUTE AND NOT A SHEET OR A DIALOG ────────────────────────────────
///
/// [ThemedSheet] and [ThemedDialog] are both dismissible by tapping the scrim.
/// A scrim tap is not a decision. A full-screen route has no scrim, and system
/// back resolves to null, which this file treats as a decline. There is no
/// path off this screen that fires the intent except the primary button.

/// Set once the person accepts the disclosure; see [requestGestureService].
const _kConsentKey = 'gestures.disclosureAccepted';

/// Whether the gesture service is on, re-read every time the app resumes.
///
/// The user grants the service on Android's own settings page, so the only
/// moment the answer can change is while this app is in the background. An
/// [AppLifecycleListener] invalidating on resume means every watcher (the
/// settings card, the gesture rows) reflects the new state the moment the user
/// comes back, with no polling and no manual refresh.
final gestureServiceEnabledProvider = FutureProvider.autoDispose<bool>((ref) {
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);
  return ref.read(launcherHostApiProvider).isGestureServiceEnabled();
});

/// Shows the disclosure, then, if and only if the user affirmatively accepts,
/// the permission guide that walks them to the switch on this phone.
///
/// Returns true when the service is on: already, or switched on through the
/// guide (which waits for it). False on a decline or when the guide is left
/// without turning it on. [gestureServiceEnabledProvider] still picks up the
/// real answer on resume for every other watcher.
Future<bool> requestGestureService(BuildContext context, WidgetRef ref) async {
  final api = ref.read(launcherHostApiProvider);
  final store = ref.read(prefsStoreProvider);

  if (await api.isGestureServiceEnabled()) return true;

  // ─── CONSENT IS ASKED ONCE ────────────────────────────────────────────
  //
  // Someone who already accepted this screen goes straight to the phone
  // guide: a reinstall or Android switching the service off is not a reason
  // to make them read and accept the same promise again. The disclosure still
  // comes before the first request on this phone, which is what Play asks.
  final consented = await store.read(_kConsentKey) == 'yes';

  // The awaits above crossed a platform channel. The desktop can be torn
  // down and rebuilt in that window (a theme switch, a home press), so the
  // context has to be re-checked before it is used to push.
  if (!context.mounted) return false;

  if (!consented) {
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AccessibilityDisclosureScreen(),
        fullscreenDialog: true,
      ),
    );

    // NULL IS A DECLINE. System back and the close button both pop with no
    // result. Only an explicit true here is consent.
    if (accepted != true) return false;
    await store.write(_kConsentKey, 'yes');
  }

  // Not a bare settings page: the guide shows the path on this phone, opens
  // it scrolled to our row, and comes back when the switch is on.
  if (!context.mounted) return false;
  return showPermissionGuide(context, GuideKind.accessibility);
}

/// The uses the service exists for, in the order the disclosure lists them.
/// Kept beside the copy so a use cannot be added to the service without
/// someone editing the screen that discloses it.
///
/// Keys are passed to `context.t` as literals, not stored in a const list, so
/// tools/i18n_audit.py can see them and never offers them up as unused.
List<(IconData, String)> _capabilities(BuildContext context) => [
      (Icons.web_asset_rounded, context.t('gestures.useStatusBar')),
      (Icons.south_rounded, context.t('gestures.useNotifications')),
      (Icons.view_carousel_outlined, context.t('gestures.useQuickRecents')),
      (Icons.lock_outline_rounded, context.t('gestures.useLock')),
    ];

/// The privacy promises. Every line is checkable against
/// accessibility_service_config.xml (no canRetrieveWindowContent) and
/// `StatusOverlay.kt` (package and class names only, for the bar's colour).
List<(IconData, String)> _promises(BuildContext context) => [
      (Icons.visibility_off_outlined, context.t('gestures.promiseNoRead')),
      (Icons.palette_outlined, context.t('gestures.promiseAppOpen')),
      (Icons.cloud_off_outlined, context.t('gestures.privacyNoData')),
    ];

/// The disclosure itself: one screen, no scrolling at default text scale.
/// A glyph and a short title, the uses as one card, the promises under it,
/// and the decision pinned at the bottom. Drawn in the distro's chrome, so
/// its colours and buttons are the distro's own.
class AccessibilityDisclosureScreen extends StatelessWidget {
  const AccessibilityDisclosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // No title bar: a bar repeating the headline is noise. The close button
    // is drawn in the body instead, so the screen is still escapable by touch.
    return const ThemedScaffold(body: _DisclosureBody());
  }
}

class _DisclosureBody extends StatelessWidget {
  const _DisclosureBody();

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;

    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.all(GSpace.sm),
              child: IconButton(
                icon: Icon(Icons.close_rounded, color: c.textMuted),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                // Pops null, which [requestGestureService] reads as a decline.
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(GSpace.xl, 0, GSpace.xl, GSpace.lg),
              children: [
                Icon(Icons.swipe_down_alt_rounded, size: 56, color: c.accent),
                const SizedBox(height: GSpace.lg),
                Text(
                  context.t('gestures.turnOnTitle'),
                  style: d.text.display.copyWith(color: c.text, height: 1.15),
                ),
                const SizedBox(height: GSpace.sm),
                Text(
                  context.t('gestures.oneSwitch'),
                  style: d.text.body.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: GSpace.xl),
                const _CapabilityList(),
                const SizedBox(height: GSpace.lg),
                const _Promises(),
              ],
            ),
          ),

          // ── THE DECISION ──────────────────────────────────────────────
          //
          // Pinned outside the scroll view so the choice is reachable without
          // reading to the end. Full width and stacked, the pattern for a
          // full-screen consent page.
          Padding(
            padding: const EdgeInsets.fromLTRB(GSpace.xl, GSpace.sm, GSpace.xl, GSpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ThemedButton(
                  label: context.t('gestures.continue'),
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: GSpace.xs),
                ThemedButton(
                  label: context.t('settings.notNow'),
                  kind: ThemedButtonKind.text,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The uses as one grouped card with hairline dividers, each with its glyph
/// in an accent tile.
class _CapabilityList extends StatelessWidget {
  const _CapabilityList();

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final items = _capabilities(context);

    return DecoratedBox(
      decoration: BoxDecoration(color: c.surface, borderRadius: GRadius.lgAll),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 0.5, thickness: 0.5, color: c.line),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: GSpace.lg, vertical: GSpace.md),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: c.accent.withValues(alpha: 0.16),
                      borderRadius: GRadius.mdAll,
                    ),
                    child: Icon(items[i].$1, size: 18, color: c.accent),
                  ),
                  const SizedBox(width: GSpace.md),
                  Expanded(
                    child: Text(
                      items[i].$2,
                      style: d.text.body.copyWith(color: c.text, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the service does and does not do: three lines under the uses, each
/// with a glyph for what it is about (not a tick: these are promises, not a
/// checklist). The load-bearing half of the disclosure, always on screen.
class _Promises extends StatelessWidget {
  const _Promises();

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final promises = _promises(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < promises.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : GSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(promises[i].$1, size: 16, color: c.textMuted),
                  ),
                  const SizedBox(width: GSpace.sm),
                  Expanded(
                    child: Text(
                      promises[i].$2,
                      style: d.text.body.copyWith(color: c.textMuted, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
