/// Studio styles: generated icon looks sold as one product.
///
/// The drawing is native (`StudioRenderer.kt`); this file owns what Dart has
/// to know: which styles exist, which are free, who owns the paid ones, and
/// what choosing one writes to prefs.
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/billing/bundle_offer.dart' show kAllDistrosSku;
import '../../data/billing/entitlements.dart';
import '../../data/prefs/launcher_prefs.dart';
import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import '../../engine/effective_theme.dart';
import '../../platform/launcher_api.g.dart';

/// The Play product that unlocks every paid style. Also unlocked by the All
/// distros bundle, so nobody who bought everything is asked again.
const String kIconsStudioSku = 'icons_studio';

/// One style as Dart knows it. [id] matches `StudioStyles` in Kotlin and is
/// stored in prefs, so ids are append-only.
class StudioStyle {
  const StudioStyle(this.id, {this.free = false});

  final String id;

  /// Free styles apply without a purchase: the taste that sells the rest.
  final bool free;

  /// i18n key for the style's name.
  String get nameKey => 'icons.style.$id';
}

/// Launch order: the free three first, then glass and depth, then the rest.
const studioStyles = <StudioStyle>[
  StudioStyle('glassLite', free: true),
  StudioStyle('mono', free: true),
  StudioStyle('pastel', free: true),
  StudioStyle('glass'),
  StudioStyle('clear'),
  StudioStyle('tinted'),
  StudioStyle('dark'),
  StudioStyle('clay'),
  StudioStyle('emboss'),
  StudioStyle('glossy'),
  StudioStyle('neon'),
  StudioStyle('grad'),
  StudioStyle('you'),
  StudioStyle('amoled'),
  StudioStyle('shadow'),
  StudioStyle('pill'),
  StudioStyle('pixel'),
  StudioStyle('terminal'),
  StudioStyle('sticker'),
  StudioStyle('doodle'),
];

StudioStyle? studioStyleById(String? id) {
  for (final s in studioStyles) {
    if (s.id == id) return s;
  }
  return null;
}

/// Whether [owned] unlocks the paid styles.
bool ownsStudio(Set<String> owned) =>
    owned.contains(kIconsStudioSku) || owned.contains(kAllDistrosSku);

final studioUnlockedProvider = Provider<bool>((ref) {
  final owned = ref.watch(ownedSkusProvider).asData?.value ?? const <String>{};
  return ownsStudio(owned);
});

final studioPriceProvider = Provider<String?>((ref) {
  return ref.watch(productPriceProvider(kIconsStudioSku));
});

/// Up to [count] of the user's apps drawn in [styleId], before it is applied.
/// Auto-disposing and uncached, like the other icon previews.
final studioPreviewProvider = FutureProvider.autoDispose
    .family<List<Uint8List?>, ({String styleId, int sizePx, int count})>(
        (ref, key) async {
  final apps = ref.watch(appListProvider).asData?.value ?? const <AppEntry>[];
  if (apps.isEmpty) return const [];
  // Re-render when the applied look changes: the swatches draw over the
  // current line pack and shape, so they must follow them.
  ref.watch(effectiveThemeProvider.select((t) => t.value?.iconCacheId));

  // Well-known apps first: they have pack drawings, so the preview shows the
  // style rather than one old full-colour icon sitting on every plate.
  int rank(AppEntry a) {
    final i = _previewPackages.indexOf(a.packageName);
    return i < 0 ? _previewPackages.length : i;
  }

  final ordered = [...apps]..sort((a, b) => rank(a).compareTo(rank(b)));
  final keys = [for (final a in ordered.take(key.count)) a.componentKey];
  try {
    return await ref
        .read(launcherHostApiProvider)
        .previewStudioIcons(keys, key.styleId, key.sizePx);
  } catch (_) {
    return const [];
  }
});

/// Apps most phones have and most packs draw, in preview order.
const _previewPackages = <String>[
  'com.whatsapp',
  'com.android.chrome',
  'com.google.android.youtube',
  'com.instagram.android',
  'com.spotify.music',
  'com.google.android.gm',
  'org.telegram.messenger',
  'com.google.android.apps.maps',
  'com.facebook.katana',
  'com.google.android.apps.photos',
  'com.netflix.mediaclient',
  'com.zhiliaoapp.musically',
];

/// What choosing or leaving a style writes.
class StudioActions {
  StudioActions(this.ref, this.theme);

  final WidgetRef ref;
  final EffectiveTheme theme;

  PrefsNotifier get _prefs => ref.read(prefsProvider(theme.spec.id).notifier);

  /// Wear [style]. Turns off a Linux theme and a Play pack, which are finished
  /// art the style would otherwise sit underneath; keeps the line pack, whose
  /// drawings the style uses as its glyphs.
  ///
  /// Refuses a paid style the person does not own, so no caller can apply one
  /// by forgetting to check.
  Future<bool> apply(StudioStyle style) async {
    if (!style.free && !ref.read(studioUnlockedProvider)) return false;
    await applyOwned(style);
    return true;
  }

  /// Wear [style] straight after a purchase, before the entitlement stream
  /// has caught up with what Play just confirmed.
  Future<void> applyOwned(StudioStyle style) => _prefs.edit((p) => p
      .copyWith(iconStudioStyle: style.id, iconPackId: kNoIconPack)
      .clearing(systemIconPack: true));

  /// Back to the distro's own look, line pack untouched.
  Future<void> remove() => _prefs.edit((p) => p.clearing(
        iconStudioStyle: true,
        // Wearing a style switched the distro's Linux theme off; leaving it
        // lets that theme back in.
        iconPackId: p.iconPackId == kNoIconPack,
      ));

  /// Buy the paid styles. True once Play reports the purchase.
  Future<bool> buy() => ref.read(buyProvider)(kIconsStudioSku);
}
