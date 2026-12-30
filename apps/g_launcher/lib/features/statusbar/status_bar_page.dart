/// Settings › Status bar: its own page, not a row inside Desktop.
///
/// ─── CONTENT FIRST ──────────────────────────────────────────────────────────
///
/// The page opens on the bar itself, drawn full width over the distro's
/// colours, so every choice below is judged on the thing it changes. Under
/// it: one switch for who draws the row (Android, nobody, or a sticker pack),
/// the shelves, and the packs as whole bars rather than lone stickers.
///
/// Tapping a pack opens its sheet: a live preview and four tabs (Stickers,
/// Battery, Icons, Alerts). Choices there are the person's own and apply to
/// whichever pack is worn; the sheet's button wears the pack.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/prefs/prefs_repository.dart';
import '../../design/branded_message.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import '../../system/notification_badges.dart' show statusIconsProvider;
import '../../system/status_bar_mode.dart';
import '../gestures/accessibility_disclosure.dart';
import '../../data/billing/entitlements.dart' show buyProvider;
import '../icons/studio_styles.dart'
    show kIconsStudioSku, studioUnlockedProvider;
import 'custom_status_bar.dart';
import 'status_overlay_sync.dart' show kBarOverApps;
import 'status_stickers.dart';

/// Who draws the top row.
enum BarMode { android, hidden, stickers }

/// Open the page from Settings.
void openStatusBarPage(BuildContext context) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const StatusBarPage()));
}

class StatusBarPage extends ConsumerStatefulWidget {
  const StatusBarPage({super.key});

  @override
  ConsumerState<StatusBarPage> createState() => _StatusBarPageState();
}

class _StatusBarPageState extends ConsumerState<StatusBarPage> {
  static const _shelves = ['all', 'cute', 'linux', 'seasonal'];
  String _shelf = 'all';

  /// True until this visit's fetch of the signed list returns.
  bool _fetching = true;

  @override
  void initState() {
    super.initState();
    // The signed list once per visit; packs added in the admin show up here.
    unawaited(
      ref.read(stickerCatalogueProvider.notifier).refresh().whenComplete(() {
        if (mounted) setState(() => _fetching = false);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) return const ThemedScaffold(body: SizedBox.shrink());

    final c = ChromeScope.of(context).colors;
    final prefs = ref.watch(stickerPrefsProvider).value ?? const StickerPrefs();
    final catalogue = ref.watch(stickerCatalogueProvider);
    final cat = catalogue.value ?? StickerCatalogue.empty;
    final studio = ref.watch(studioUnlockedProvider);
    final worn = wornPack(cat, prefs, themeId: theme.spec.id, studio: studio);
    final mode = barModeOf(theme, prefs);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final live = [
      for (final p in cat.packs)
        if (p.liveOn(today)) p,
    ];
    final shown = [
      for (final p in live)
        if (_shelf == 'all' || p.category == _shelf) p,
    ];

    return ThemedScaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Hero(
              theme: theme,
              pack: mode == BarMode.stickers ? worn : null,
              prefs: prefs,
              subtitle: _subtitle(context, mode, worn),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Segmented<BarMode>(
                value: mode,
                options: {
                  BarMode.android: context.t('statusBar.mode.android'),
                  BarMode.hidden: context.t('statusBar.mode.hidden'),
                  BarMode.stickers: context.t('statusBar.mode.stickers'),
                },
                onChanged: (m) => setBarMode(ref, theme, prefs, m),
              ),
            ),
          ),
          if (mode == BarMode.stickers && kBarOverApps)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_OverAppsRow(prefs: prefs)],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                children: [
                  for (final s in _shelves)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _Chip(
                        label: context.t('statusBar.shelf.$s'),
                        selected: s == _shelf,
                        onTap: () => setState(() => _shelf = s),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // The list is fetched on open; until it lands, say nothing rather
          // than "No packs yet", which read as broken for a few seconds.
          if (shown.isEmpty && (catalogue.isLoading || _fetching))
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: ThemedProgress.circular()),
              ),
            )
          else if (shown.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  context.t('statusStickers.none'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textMuted),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.75,
                children: [
                  for (final p in shown)
                    _PackCard(
                      theme: theme,
                      pack: p,
                      prefs: prefs,
                      worn: mode == BarMode.stickers && p.id == worn?.id,
                      locked: !p.free && !studio,
                      onTap: () => _openPack(context, p, studio),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _subtitle(BuildContext context, BarMode mode, StickerPack? worn) {
    if (mode == BarMode.hidden) return context.t('statusBar.hiddenNote');
    if (mode == BarMode.stickers && worn != null) {
      final lang = Localizations.localeOf(context).languageCode;
      return context.t('statusBar.wearing', {'name': worn.name(lang)});
    }
    return context.t('statusBar.androidNote');
  }

  void _openPack(BuildContext context, StickerPack pack, bool studio) {
    HapticFeedback.selectionClick();
    unawaited(
      ThemedSheet.show<void>(
        context,
        isScrollControlled: true,
        builder: (_) => PackSheet(pack: pack, locked: !pack.free && !studio),
      ),
    );
  }
}

/// The mode the row is in now. A theme without Android's bar is Hidden
/// whatever the sticker switch says: the custom bar takes Android's row.
BarMode barModeOf(EffectiveTheme theme, StickerPrefs prefs) {
  if (!theme.statusBar) return BarMode.hidden;
  return prefs.enabled ? BarMode.stickers : BarMode.android;
}

/// Hand the row to [mode]: the theme's status bar switch and the sticker
/// switch move together, so the two can never disagree.
void setBarMode(
  WidgetRef ref,
  EffectiveTheme theme,
  StickerPrefs prefs,
  BarMode mode,
) {
  HapticFeedback.selectionClick();
  final show = mode != BarMode.hidden;
  if (theme.statusBar != show) {
    unawaited(
      ref
          .read(prefsProvider(theme.spec.id).notifier)
          .edit((p) => p.copyWith(statusBar: show)),
    );
  }
  final stickers = mode == BarMode.stickers;
  ref.read(statusIconsProvider.notifier).want(stickers && prefs.notifications);
  if (prefs.enabled != stickers) {
    unawaited(
      ref
          .read(stickerPrefsProvider.notifier)
          .set(prefs.copyWith(enabled: stickers)),
    );
  }
}

/// The bar, full width, over the distro's own colours.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.theme,
    required this.pack,
    required this.prefs,
    required this.subtitle,
  });

  final EffectiveTheme theme;
  final StickerPack? pack;
  final StickerPrefs prefs;
  final String subtitle;

  static const _ink = Colors.white; // theme-exempt: on the distro's dark base

  @override
  Widget build(BuildContext context) {
    final palette = theme.spec.palette;
    final top = MediaQuery.paddingOf(context).top;
    final barHeight = customBarHeight(
      system: 28,
      sticker: prefs.size,
      rider: prefs.showRider,
    );
    final current = pack;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.bgTop, palette.bgBottom],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: barHeight,
              child: current == null
                  ? const SizedBox.shrink()
                  : CustomStatusBar(
                      pack: current,
                      prefs: prefs,
                      onScreen: false,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: _ink),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.tune_rounded, color: _ink),
                    tooltip: context.t('statusBar.style.title'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const _BarStylePage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t('statusBar.title'),
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: _ink.withValues(alpha: 0.72),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One pack as a whole bar: background, clock, battery and stickers.
class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.theme,
    required this.pack,
    required this.prefs,
    required this.worn,
    required this.locked,
    required this.onTap,
  });

  final EffectiveTheme theme;
  final StickerPack pack;
  final StickerPrefs prefs;
  final bool worn;
  final bool locked;
  final VoidCallback onTap;

  /// The width a card's bar is laid out at before it is scaled to fit.
  static const _cardBarWidth = 240.0;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    final name = pack.name(Localizations.localeOf(context).languageCode);
    // Cards show each pack as it ships, so they can be compared fairly.
    const look = StickerPrefs(size: 26, notifications: false);
    final barHeight = customBarHeight(
      system: 28,
      sticker: look.size,
      rider: true,
    );
    return Semantics(
      button: true,
      selected: worn,
      label: name,
      child: Material(
        color: c.surfaceAlt,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: worn ? c.accent : c.line,
            width: worn ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ColoredBox(
                  color: theme.spec.palette.bgBottom,
                  // Drawn at a phone's width and scaled down to the card,
                  // so a wide battery skin shrinks with the bar instead of
                  // overflowing a half-width card.
                  child: FittedBox(
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: _cardBarWidth,
                      height: barHeight + 8,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          height: barHeight,
                          child: IgnorePointer(
                            child: CustomStatusBar(
                              pack: pack,
                              prefs: look,
                              onScreen: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: FitLabel.line(
                        name,
                        style: TextStyle(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _Tag(
                      label: context.t(
                        pack.free ? 'statusBar.free' : 'statusBar.studio',
                      ),
                      strong: !pack.free,
                      locked: locked,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.strong, required this.locked});

  final String label;
  final bool strong;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    final fg = strong ? c.onAccent : c.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: strong ? c.accent : c.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (locked) ...[
            Icon(Icons.lock_outline, size: 10, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.text : c.surfaceAlt,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? c.bg : c.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of mutually exclusive choices in one pill.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.locked = const {},
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  /// Options that need Studio: drawn with a small lock.
  final Set<T> locked;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      // Every segment takes the tallest one's height.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in options.entries)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: e.key == value,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        vertical: 9,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: e.key == value ? c.accent : null,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      // One line that shrinks to fit: a long translation
                      // gets smaller rather than broken mid-word.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              if (locked.contains(e.key))
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 3),
                                    child: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 12,
                                      color: e.key == value
                                          ? c.onAccent
                                          : c.textMuted,
                                    ),
                                  ),
                                ),
                              TextSpan(text: e.value),
                            ],
                          ),
                          maxLines: 1,
                          style: TextStyle(
                            height: 1.15,
                            color: e.key == value ? c.onAccent : c.text,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One pack: its live bar with the person's choices, four tabs, and Wear.
class PackSheet extends ConsumerStatefulWidget {
  const PackSheet({super.key, required this.pack, required this.locked});

  final StickerPack pack;
  final bool locked;

  @override
  ConsumerState<PackSheet> createState() => _PackSheetState();
}

class _PackSheetState extends ConsumerState<PackSheet> {
  static const _tabs = ['stickers', 'battery', 'icons', 'alerts'];
  String _tab = _tabs.first;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) return const SizedBox.shrink();
    final c = ChromeScope.of(context).colors;
    final prefs = ref.watch(stickerPrefsProvider).value ?? const StickerPrefs();
    final pack = widget.pack;
    final name = pack.name(Localizations.localeOf(context).languageCode);
    // Worn by choice or by default (the distro's pack, else the first free
    // one), so the same rule as the desktop decides it.
    final worn = wornPack(
      ref.watch(stickerCatalogueProvider).value ?? StickerCatalogue.empty,
      prefs,
      themeId: theme.spec.id,
      studio: ref.watch(studioUnlockedProvider),
    );
    final wearing =
        barModeOf(theme, prefs) == BarMode.stickers && worn?.id == pack.id;

    void put(StickerPrefs next) {
      HapticFeedback.selectionClick();
      unawaited(ref.read(stickerPrefsProvider.notifier).set(next));
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              style: TextStyle(
                color: c.text,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: theme.spec.palette.bgBottom,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: SizedBox(
                    height: customBarHeight(
                      system: 28,
                      sticker: prefs.size,
                      rider: prefs.showRider,
                    ),
                    child: CustomStatusBar(
                      pack: pack,
                      prefs: prefs,
                      onScreen: false,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Segmented<String>(
              value: _tab,
              options: {
                for (final t in _tabs) t: context.t('statusBar.tab.$t'),
              },
              onChanged: (t) => setState(() => _tab = t),
            ),
            const SizedBox(height: 8),
            ...switch (_tab) {
              'battery' => [
                  if (prefs.overAppsMode == OverAppsMode.stickers) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        context.t('statusBar.riderNudge'),
                        style: TextStyle(color: c.textMuted, fontSize: 12.5),
                      ),
                    ),
                    ThemedSlider(
                      value: prefs.riderNudge,
                      min: -StickerPrefs.riderNudgeRange,
                      max: StickerPrefs.riderNudgeRange,
                      divisions: (StickerPrefs.riderNudgeRange * 2).round(),
                      onChanged: (v) => put(prefs.copyWith(riderNudge: v)),
                    ),
                  ],
                  _Choice<String>(
                    label: context.t('statusBar.percent'),
                    value: prefs.percent ?? 'pack',
                    options: {
                      'pack': context.t('statusBar.asPack'),
                      'inside': context.t('statusBar.percent.inside'),
                      'beside': context.t('statusBar.percent.beside'),
                      'none': context.t('statusBar.percent.none'),
                    },
                    onChanged: (v) => put(
                      v == 'pack'
                          ? prefs.copyWith(clearPercent: true)
                          : prefs.copyWith(percent: v),
                    ),
                  ),
                ],
              'icons' => [
                  _Choice<bool>(
                    label: context.t('statusBar.ink'),
                    value: prefs.whiteIcons,
                    options: {
                      false: context.t('statusBar.asPack'),
                      true: context.t('statusBar.ink.white'),
                    },
                    onChanged: (v) => put(prefs.copyWith(whiteIcons: v)),
                  ),
                ],
              'alerts' => [
                  _Choice<String>(
                    label: context.t('statusBar.notifications'),
                    value:
                        prefs.notifications ? prefs.noteStyle : NoteStyle.none,
                    options: {
                      for (final k in NoteStyle.all)
                        k: context.t('statusBar.noteStyle.$k'),
                    },
                    onChanged: (v) {
                      final on = v != NoteStyle.none;
                      put(prefs.copyWith(notifications: on, noteStyle: v));
                      // The desktop asks for icons when it builds, and it may
                      // not rebuild while this page covers it.
                      ref.read(statusIconsProvider.notifier).want(on);
                    },
                  ),
                  // Access granted but not connected by Android: say so, since
                  // the bar would otherwise just show no icons.
                  if (prefs.notifications &&
                      !ref.watch(statusIconsProvider).bound)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        context.t('statusBar.notConnected'),
                        style: TextStyle(color: c.textMuted, fontSize: 12.5),
                      ),
                    ),
                  if (prefs.notifications &&
                      prefs.noteStyle == NoteStyle.icons) ...[
                    _Choice<bool>(
                      label: context.t('statusBar.look'),
                      value: prefs.appColours,
                      options: {
                        false: context.t('statusBar.look.android'),
                        true: context.t('statusBar.look.app'),
                      },
                      onChanged: (v) => put(prefs.copyWith(appColours: v)),
                    ),
                    _Choice<int>(
                      label: context.t('statusBar.showUpTo'),
                      value: prefs.maxIcons,
                      options: {
                        for (final n in StickerPrefs.iconLimits) n: '$n'
                      },
                      onChanged: (v) => put(prefs.copyWith(maxIcons: v)),
                    ),
                  ],
                ],
              _ => [
                  _Choice<String>(
                    label: context.t('statusStickers.characters'),
                    value: prefs.characters,
                    options: {
                      for (final k in StickerCharacters.all)
                        k: context.t('statusStickers.$k'),
                    },
                    onChanged: (v) => put(prefs.copyWith(characters: v)),
                  ),
                  _Choice<String>(
                    label: context.t('statusStickers.size'),
                    value: prefs.sizeName,
                    options: {
                      for (final k in StickerPrefs.sizes.keys)
                        k: context.t('statusBar.size.$k'),
                    },
                    onChanged: (v) =>
                        put(prefs.copyWith(size: StickerPrefs.sizes[v])),
                  ),
                  _SwitchLine(
                    label: context.t('statusBar.motion'),
                    value: prefs.motion,
                    onChanged: (v) => put(prefs.copyWith(motion: v)),
                  ),
                  if (prefs.motion)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        context.t('statusBar.motionSub'),
                        style: TextStyle(color: c.textMuted, fontSize: 12.5),
                      ),
                    ),
                ],
            },
            const SizedBox(height: 16),
            ThemedButton(
              expand: true,
              icon: widget.locked ? Icons.lock_outline : null,
              label: wearing
                  ? context.t('statusBar.wearingNow')
                  : context.t('statusBar.wear', {'name': name}),
              onPressed: wearing ? null : () => _wear(theme, prefs),
            ),
          ],
        ),
      ),
    );
  }

  void _wear(EffectiveTheme theme, StickerPrefs prefs) {
    if (widget.locked) {
      context.showMessage(context.t('statusStickers.studioOnly'));
      return;
    }
    HapticFeedback.mediumImpact();
    final next = prefs.copyWith(packId: widget.pack.id, enabled: true);
    unawaited(ref.read(stickerPrefsProvider.notifier).set(next));
    if (!theme.statusBar) {
      unawaited(
        ref
            .read(prefsProvider(theme.spec.id).notifier)
            .edit((p) => p.copyWith(statusBar: true)),
      );
    }
    Navigator.of(context).maybePop();
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.locked = const {},
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final Set<T> locked;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: c.textMuted, fontSize: 12.5)),
          const SizedBox(height: 6),
          Segmented<T>(
            value: value,
            options: options,
            onChanged: onChanged,
            locked: locked,
          ),
        ],
      ),
    );
  }
}

class _SwitchLine extends StatelessWidget {
  const _SwitchLine({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: c.text, fontWeight: FontWeight.w600),
            ),
          ),
          ThemedToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Settings › Status bar › In other apps.
///
/// Off, Stickers (Android's own bar with the pack's buddy and rider on it),
/// or the advanced Full bar. Both draw through the gesture accessibility
/// service, so choosing either with the service off shows the same
/// disclosure the gestures use, and takes effect the moment it is on.
class _OverAppsRow extends ConsumerWidget {
  const _OverAppsRow({required this.prefs});

  final StickerPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final serviceOn = ref.watch(gestureServiceEnabledProvider).value ?? false;

    Future<void> set(String mode) async {
      HapticFeedback.selectionClick();
      await ref
          .read(stickerPrefsProvider.notifier)
          .set(prefs.copyWith(overAppsMode: mode));
      if (mode != OverAppsMode.off && !serviceOn && context.mounted) {
        await requestGestureService(context, ref);
      }
    }

    // Said only when something needs doing.
    final needsService = prefs.overApps && !serviceOn;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t('statusBar.overApps'),
            style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
          ),
          if (needsService) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.pause_circle_outline_rounded,
                  size: 20,
                  color: c.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.t('gestures.inOtherAppsPaused'),
                    style: TextStyle(
                      color: c.text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ThemedButton(
                  label: context.t('gestures.turnOn'),
                  onPressed: () =>
                      unawaited(requestGestureService(context, ref)),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Segmented<String>(
            value: prefs.overAppsMode,
            options: {
              for (final m in OverAppsMode.all)
                m: context.t('statusBar.overApps.$m'),
            },
            onChanged: (m) => unawaited(set(m)),
          ),
        ],
      ),
    );
  }
}

class _BarStylePage extends ConsumerWidget {
  const _BarStylePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(stickerPrefsProvider).value ?? const StickerPrefs();
    final c = ChromeScope.of(context).colors;
    final catalogue =
        ref.watch(stickerCatalogueProvider).value ?? StickerCatalogue.empty;
    final unlocked = ref.watch(studioUnlockedProvider);
    final lockedSets = unlocked ? const <String>{} : catalogue.studioIconSets;
    final lockedShapes =
        unlocked ? const <String>{} : catalogue.studioBatteryShapes;

    void put(StickerPrefs next) {
      HapticFeedback.selectionClick();
      unawaited(ref.read(stickerPrefsProvider.notifier).set(next));
    }

    /// A Studio choice opens Google Play's purchase instead of applying.
    bool gate(Set<String> locked, String v) {
      if (!locked.contains(v)) return true;
      unawaited(ref.read(buyProvider)(kIconsStudioSku));
      return false;
    }

    Widget label(String key) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
          child: Text(
            context.t(key).toUpperCase(),
            style:
                TextStyle(color: c.textMuted, fontSize: 11, letterSpacing: 0.8),
          ),
        );

    Widget card(List<Widget> children) => Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          decoration: BoxDecoration(
            color: c.surfaceAlt,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );

    return ThemedScaffold(
      title: context.t('statusBar.style.title'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          // ── Background ──
          label('statusBar.background'),
          card([
            if (kBarOverApps)
              _Choice<String>(
                label: context.t('statusBar.style.inApps'),
                value: prefs.background,
                options: {
                  for (final k in BarColourChoice.all)
                    k: context.t('statusBar.background.$k'),
                },
                onChanged: (v) => put(prefs.copyWith(background: v)),
              ),
            Padding(
              padding: const EdgeInsets.only(top: kBarOverApps ? 16 : 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t('statusBar.transparency'),
                      style: TextStyle(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (prefs.barOpacity != null)
                    GestureDetector(
                      onTap: () => put(prefs.copyWith(clearBarOpacity: true)),
                      child: Text(
                        context.t('statusBar.transparency.reset'),
                        style: TextStyle(color: c.accent, fontSize: 12.5),
                      ),
                    )
                  else
                    Text(
                      context.t('statusBar.transparency.pack'),
                      style: TextStyle(color: c.textMuted, fontSize: 12.5),
                    ),
                ],
              ),
            ),
            // Shown as transparency: left is solid, right is see-through.
            ThemedSlider(
              value: 1 - (prefs.barOpacity ?? 1),
              divisions: 10,
              onChanged: (v) => unawaited(
                ref
                    .read(stickerPrefsProvider.notifier)
                    .set(prefs.copyWith(barOpacity: 1 - v)),
              ),
            ),
          ]),

          // ── Icons ──
          label('statusBar.style.icons'),
          card([
            _Choice<String>(
              label: context.t('statusBar.iconSet'),
              value: prefs.iconSet,
              options: {
                for (final k in IconSet.all)
                  k: context.t('statusBar.iconSet.$k'),
              },
              locked: lockedSets,
              onChanged: (v) {
                if (gate(lockedSets, v)) put(prefs.copyWith(iconSet: v));
              },
            ),
            _Choice<String>(
              label: context.t('statusBar.batteryLook'),
              value: prefs.batteryShape,
              options: {
                BatteryShape.pack: context.t('statusBar.asPack'),
                BatteryShape.phone: context.t('statusBar.matchPhone'),
                BatteryShape.ios: context.t('statusBar.iconSet.ios'),
                BatteryShape.ring: context.t('statusBar.battery.ring'),
              },
              locked: lockedShapes,
              onChanged: (v) {
                if (gate(lockedShapes, v)) put(prefs.copyWith(batteryShape: v));
              },
            ),
          ]),

          // ── Clock ──
          label('statusBar.clock'),
          card([
            _Choice<String>(
              label: context.t('statusBar.clock.font'),
              value: prefs.clockFont,
              options: {
                for (final k in ClockFont.all)
                  k: context.t('statusBar.clock.font.$k'),
              },
              onChanged: (v) => put(prefs.copyWith(clockFont: v)),
            ),
            _Choice<String>(
              label: context.t('statusBar.clock.weight'),
              value: prefs.clockWeight,
              options: {
                for (final k in ClockWeight.all)
                  k: context.t('statusBar.clock.weight.$k'),
              },
              onChanged: (v) => put(prefs.copyWith(clockWeight: v)),
            ),
          ]),

          // ── Notifications ──
          label('statusBar.notifications'),
          card([
            _Choice<String>(
              label: context.t('statusBar.style.afterClock'),
              value: prefs.notifications ? prefs.noteStyle : NoteStyle.none,
              options: {
                for (final k in NoteStyle.all)
                  k: context.t('statusBar.noteStyle.$k'),
              },
              onChanged: (v) {
                final on = v != NoteStyle.none;
                put(prefs.copyWith(notifications: on, noteStyle: v));
                ref.read(statusIconsProvider.notifier).want(on);
              },
            ),
          ]),

          // ── Show in the bar ──
          label('statusBar.showInBar'),
          card([
            _SwitchLine(
              label: context.t('statusBar.show.wifi'),
              value: prefs.showWifi,
              onChanged: (v) => put(prefs.copyWith(showWifi: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.signal'),
              value: prefs.showSignal,
              onChanged: (v) => put(prefs.copyWith(showSignal: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.networkType'),
              value: prefs.showNetworkType,
              onChanged: (v) async {
                put(prefs.copyWith(showNetworkType: v));
                if (v && !await StatusBarMode.phoneStateGranted()) {
                  await StatusBarMode.requestPhoneState();
                }
              },
            ),
            _SwitchLine(
              label: context.t('statusBar.show.sound'),
              value: prefs.showSound,
              onChanged: (v) => put(prefs.copyWith(showSound: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.bluetooth'),
              value: prefs.showBluetooth,
              onChanged: (v) => put(prefs.copyWith(showBluetooth: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.dnd'),
              value: prefs.showDnd,
              onChanged: (v) => put(prefs.copyWith(showDnd: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.alarm'),
              value: prefs.showAlarm,
              onChanged: (v) => put(prefs.copyWith(showAlarm: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.vpn'),
              value: prefs.showVpn,
              onChanged: (v) => put(prefs.copyWith(showVpn: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.airplane'),
              value: prefs.showAirplane,
              onChanged: (v) => put(prefs.copyWith(showAirplane: v)),
            ),
            _SwitchLine(
              label: context.t('statusBar.show.hotspot'),
              value: prefs.showHotspot,
              onChanged: (v) => put(prefs.copyWith(showHotspot: v)),
            ),
          ]),
        ],
      ),
    );
  }
}
