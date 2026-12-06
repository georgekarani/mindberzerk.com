/// Studio styles: generated icon looks sold as one product.
///
/// The drawing is native (`StudioRenderer.kt`); this file owns what Dart has
/// to know: which styles exist, which are free, who owns the paid ones, and
/// what choosing one writes to prefs.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/billing/bundle_offer.dart' show kAllDistrosSku;
import '../../data/billing/entitlements.dart';
import '../../data/cdn/pack_repository.dart';
import '../../data/prefs/launcher_prefs.dart';
import '../../data/prefs/prefs_repository.dart';
import '../../data/repositories/app_repository.dart';
import '../../engine/effective_theme.dart';
import '../../i18n/i18n.dart';
import '../../platform/launcher_api.g.dart';
import 'icon_store_model.dart';

/// The Play product that unlocks every paid style. Also unlocked by the All
/// distros bundle, so nobody who bought everything is asked again.
const String kIconsStudioSku = 'icons_studio';

/// One style as Dart knows it. [id] matches `StudioStyles` in Kotlin and is
/// stored in prefs, so ids are append-only.
class StudioStyle {
  const StudioStyle(this.id, {this.free = false, this.names, this.from});

  final String id;

  /// Free styles apply without a purchase: the taste that sells the rest.
  /// Drops are never free; the Studio product covers them.
  final bool free;

  /// A drop's names by language code, `en` always present. Null for the
  /// launch styles, whose names are i18n strings.
  final Map<String, String>? names;

  /// The day a drop shows up. Null for the launch styles.
  final DateTime? from;

  bool get isDrop => names != null;

  /// i18n key for a launch style's name.
  String get nameKey => 'icons.style.$id';

  /// The name to show in the active language.
  String label(WidgetRef ref) => nameIn(ref.watch(translationsProvider));

  /// The name in [t]'s language: a drop's own name, else the i18n string.
  String nameIn(Translations t) {
    final names = this.names;
    if (names == null) return t.t(nameKey);
    final code = t.code.split(RegExp('[-_]')).first;
    return names[code] ?? names['en'] ?? id;
  }

  /// A drop in its first month carries the NEW tag.
  bool isNewOn(DateTime today) {
    final from = this.from;
    return from != null && today.difference(from).inDays < _newForDays;
  }

  static const _newForDays = 30;
}

/// Launch order: the free three first, then glass and depth, then the rest.
const builtInStudioStyles = <StudioStyle>[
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

/// The verified drops, as native holds them: the cache first, then a
/// refresh from the CDN in the background. Empty when offline with no cache.
class StudioDropsNotifier extends AsyncNotifier<List<StudioStyle>> {
  @override
  Future<List<StudioStyle>> build() async {
    final cached = await _read(refresh: false);
    unawaited(_refresh());
    return cached;
  }

  /// Fetch the signed drop file (a 304 when nothing changed) and publish the
  /// result. Called on build and whenever the Styles page opens.
  Future<void> _refresh() async {
    final fresh = await _read(refresh: true);
    if (!ref.mounted) return;
    state = AsyncData(fresh);
  }

  Future<void> refresh() => _refresh();

  Future<List<StudioStyle>> _read({required bool refresh}) async {
    try {
      final raw = await ref.read(launcherHostApiProvider).studioDrops(refresh);
      return parseStudioDrops(raw);
    } catch (_) {
      return state.asData?.value ?? const [];
    }
  }
}

/// Native's drop JSON (`[{id, from, names}]`) as styles. A malformed entry
/// costs only itself.
List<StudioStyle> parseStudioDrops(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! List) return const [];
  final out = <StudioStyle>[];
  for (final e in decoded) {
    if (e is! Map) continue;
    final id = e['id'];
    final from = DateTime.tryParse('${e['from']}');
    final names = e['names'];
    if (id is! String || from == null || names is! Map) continue;
    final clean = {
      for (final MapEntry(:key, :value) in names.entries)
        if (key is String && value is String) key: value,
    };
    if (!clean.containsKey('en')) continue;
    out.add(StudioStyle(id, names: clean, from: from));
  }
  return out;
}

final studioDropsProvider =
    AsyncNotifierProvider<StudioDropsNotifier, List<StudioStyle>>(
        StudioDropsNotifier.new);

/// Today at midnight, local. Drops are dated by day, so this is what decides
/// whether one has arrived.
DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// Every style this phone can show: drops that have arrived, newest first,
/// then the launch styles in launch order.
final studioStylesProvider = Provider<List<StudioStyle>>((ref) {
  final drops =
      ref.watch(studioDropsProvider).asData?.value ?? const <StudioStyle>[];
  final today = _today();
  final arrived = [
    for (final d in drops)
      if (!d.from!.isAfter(today)) d,
  ]..sort((a, b) => b.from!.compareTo(a.from!));
  return [...arrived, ...builtInStudioStyles];
});

/// Whether the drop list is still being read from native, so a worn drop is
/// not mistaken for an unknown id during a cold start.
final studioDropsLoadingProvider = Provider<bool>(
  (ref) =>
      ref.watch(studioDropsProvider).isLoading &&
      !ref.watch(studioDropsProvider).hasValue,
);

/// The worn look as one name, "Glass · Bold": the style, then the line
/// family drawn under it, or Original for the apps' own art. Null when no
/// style is worn.
final studioLookLabelProvider = Provider<String?>((ref) {
  final theme = ref.watch(effectiveThemeProvider).value;
  final id = theme?.prefs.iconStudioStyle;
  if (theme == null || id == null) return null;
  final t = ref.watch(translationsProvider);
  final name = studioStyleIn(ref.watch(studioStylesProvider), id)?.nameIn(t) ??
      t.t('icons.style.$id');

  final catalogue = ref.watch(catalogueProvider).value ?? const [];
  final chosen = theme.prefs.iconBrandPackId;
  final line = chosen == kNoIconPack
      ? null
      : chosen ?? distroLinePackFor(theme, catalogue);
  final family = line == null ? null : brandFamilyOf(line);
  // The apps' own art under the style is a choice too: "Glass · Original".
  String? title = chosen == kNoIconPack ? t.t('icons.original') : null;
  for (final f in ref.watch(iconFamiliesProvider)) {
    if (f.id == family) title = f.title;
  }
  return title == null ? name : '$name · $title';
});

/// [id] among [all], or null.
StudioStyle? studioStyleIn(Iterable<StudioStyle> all, String? id) {
  for (final s in all) {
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

  /// Wear [style] without the paid check. Only for callers that have already
  /// checked ownership ([apply] does).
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
