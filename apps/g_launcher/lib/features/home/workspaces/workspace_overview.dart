/// The Spatial Desktop: every workspace at once, on a hold or a pinch.
///
/// ─── WHY THIS IS AN OVERLAY AND NOT A PAGE ──────────────────────────────────
///
/// The obvious build is another entry in the pager, the way the apps page is
/// one. It is wrong for the same reason `appsPageProvider` documents in
/// reverse: the apps page is a DESTINATION you swipe to and stay on, and an
/// overview is a MODE you enter, act in, and leave. Making it a page would mean
/// the overview has an index, that index competes with the apps page for "last
/// page", and `ActiveWorkspace.goTo` would clamp against a number that changes
/// depending on whether you happen to be zoomed out.
///
/// So it sits above the shell in `home_screen`, owns back through the one
/// PopScope there, and the pager underneath never learns it exists.
///
/// ─── AND WHY THE CARDS ARE THE REAL PAGES, SCALED ───────────────────────────
///
/// The cheap version paints coloured rectangles with the palette. That is what
/// `DevicePreview` does for the settings tiles and it is right there, because a
/// settings tile is describing a distro you have not installed. This is
/// describing YOUR workspace, and the entire question the user is asking is
/// "which one has my clock on it". A rectangle cannot answer that.
///
/// So each card mounts the same `HomeGrid` and `DeskletSurfaceView` the page
/// itself does, inside a `Transform.scale`. `PageView.builder` only keeps the
/// visible cards and their immediate neighbours alive, so this is three pages
/// mounted rather than five, which is what the desktop already costs while you
/// swipe.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../../data/prefs/home_layout.dart';
import '../../../data/prefs/chrome_icons.dart';
import '../../icons/chrome_icon.dart';
import '../../../data/repositories/app_repository.dart';
import '../../../data/repositories/shell_apps.dart';
import '../../../data/usage/usage_repository.dart';
import '../../../design/branded_message.dart';
import '../../../design/components/components.dart';
import '../../../engine/effective_theme.dart';
// WorkspaceAxis only. The overview asks the same field the canvas does.
import '../../../engine/theme_spec.dart' show WorkspaceAxis;
import '../../../platform/launcher_api.g.dart' show AppEntry;
import '../../desklets/desklet_edit.dart';
import '../../desklets/desklet_picker.dart';
import '../../desklets/desklet_surface.dart';
import '../../drawer/app_icon.dart';
import '../../settings/wallpaper_screen.dart'
    show previewWallpaperFor, wallpaperImageFor;
import '../gnome/desktop_menu.dart';
import '../home_grid.dart';
import 'workspace_controller.dart';
import 'workspace_dots.dart';
import 'workspace_looks.dart';
import 'workspace_sheet.dart';
import '../../gestures/vertical_swipe.dart';
import '../../desklets/layout_lock.dart';

/// ─── EVERY POSITION IS A FRACTION OF THE SCREEN ────────────────────────────
///
/// This surface was a Column: a home mark, then an Expanded pager, then the
/// control row, then the bar. That makes every vertical position a consequence
/// of everything above it, so the card's height was 92% of a band whose size
/// depended on the glyph, the row and the bar, and the only way to move one
/// thing was to guess at a number and look.
///
/// Measured off the reference, the card is 65% of the SCREEN's height and its
/// top edge is at 12.8% of it. Those are facts about the screen and they do not
/// change when the bar grows a second line of labels. So the layout is a Stack
/// of positioned children at literal fractions, each one checkable against the
/// measurement it came from.
///
/// The gap is the only one measured along the RUN rather than down the screen,
/// because it is what separates one card from the next, and the run is
/// sideways on a horizontally-paging distro.
const _cardWidth = 0.75;
const _cardGap = 0.05;
const _rowTop = 0.842;

/// How far the pager's band stops short of the control row.
///
/// Without it the band's edge and the row's top are the same line, and a card
/// scrolling past leaves a hairline of itself under the dots.
const _rowClearance = 0.006;
const _barTop = 0.891;

/// The card as a share of the screen, on each axis at once, so it keeps the
/// phone's own aspect. Down: a vertical distro, where neighbours peek above
/// and below. Across: a horizontal one, where they peek at the sides.
const _zoomDown = 0.79;
const _zoomAcross = 0.80;

/// Where the band of cards starts, as a share of the screen's height.
const _bandTopDown = 0.03;
const _bandTopAcross = 0.035;

/// The space between one card and the next, along the run.
const _gapDown = 0.006;
const _gapAcross = 0.03;

/// A phone's own screen corner, before the card's zoom is applied. Scaled by
/// the same factor as the card, so the outline matches the device's at any
/// size rather than being a fixed rounding.
const _deviceRadius = 44.0;

/// Is the overview open?
///
/// A [Notifier] rather than a `StateProvider` so the two verbs are named. Six
/// places will eventually want to close this and `state = false` at each of
/// them is how `openApps` ended up existing.
final workspaceOverviewProvider = NotifierProvider<WorkspaceOverviewOpen, bool>(
  WorkspaceOverviewOpen.new,
);

class WorkspaceOverviewOpen extends Notifier<bool> {
  @override
  bool build() => false;

  /// ─── REFUSED DURING EDIT MODE ───────────────────────────────────────────
  ///
  /// Desklet editing is a per-page arrangement with a drag in progress and an
  /// edit bar explaining itself. Zooming out mid-drag would leave the pointer
  /// holding a desklet that is now a sixth of its size on a page that is no
  /// longer under it. `workspace_canvas` already takes the pager's physics away
  /// for exactly this reason; this is the same refusal one layer up.
  void open() {
    if (ref.read(deskletEditProvider).active) return;
    if (!state) state = true;
  }

  void close() {
    if (state) state = false;
  }

  void toggle() => state ? close() : open();
}

/// The overview itself. Mounted above the shell, drawn only when open.
class WorkspaceOverview extends ConsumerStatefulWidget {
  const WorkspaceOverview({super.key, required this.theme});

  final EffectiveTheme theme;

  @override
  ConsumerState<WorkspaceOverview> createState() => _WorkspaceOverviewState();
}

class _WorkspaceOverviewState extends ConsumerState<WorkspaceOverview> {
  PageController? _pages;

  /// How much of the run one card takes.
  ///
  /// ─── ONE CARD, NOT THREE ────────────────────────────────────────────────
  ///
  /// This was 0.62, chosen so the current card sat whole between two visible
  /// neighbours and the set read as a strip. On the device it reads as three
  /// competing thumbnails, and the card you came to look at is small enough
  /// that the desktop inside it is a texture rather than a picture of anything.
  ///
  /// Sizing now lives in the constants at the head of this file.

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final open = ref.watch(workspaceOverviewProvider);
    if (!open) {
      // Disposed on close rather than kept, so reopening always lands on the
      // live workspace instead of wherever the user last scrolled to and then
      // backed out of.
      _pages?.dispose();
      _pages = null;
      return const SizedBox.shrink();
    }

    final count = ref.watch(workspaceCountProvider);
    final active = ref.watch(activeWorkspaceProvider);
    final theme = widget.theme;
    final palette = theme.palette;

    final screen = MediaQuery.sizeOf(context);
    final horizontal = theme.workspaceAxis == WorkspaceAxis.horizontal;

    if (theme.overviewGnome) {
      _pages ??= PageController(
        initialPage: active.clamp(0, count - 1),
        viewportFraction: horizontal ? _cardWidth + _cardGap * 2 : 0.86,
      );
      return _GnomeOverview(
        theme: theme,
        count: count,
        pages: _pages!,
        horizontal: horizontal,
      );
    }

    // ─── THE CARD IS THE PHONE, SMALLER ─────────────────────────────────
    //
    // The card was 75% of the width and whatever height the band allowed,
    // so on a vertical distro it came out taller and narrower than the phone
    // and read as a panel rather than as the screen seen from further away.
    // One UI's cards are the screen itself, scaled: the same aspect, the same
    // rounded outline. So both sides here take one factor of the screen, and
    // the miniature inside fits exactly with nothing cropped.
    //
    // The factor is smaller on a vertical distro because the neighbours peek
    // above and below, where the row and the bar already stand.
    final zoom = horizontal ? _zoomAcross : _zoomDown;
    final cardW = screen.width * zoom;
    final cardH = screen.height * zoom;
    final bandTop =
        screen.height * (horizontal ? _bandTopAcross : _bandTopDown);
    final bandBottom = screen.height * (_rowTop - _rowClearance);
    final bandHeight = horizontal ? cardH : bandBottom - bandTop;

    // Each page is the card plus one gap, so the neighbour shows by exactly
    // what is left of the band either side.
    _pages ??= PageController(
      initialPage: active.clamp(0, count - 1),
      viewportFraction: horizontal
          ? (cardW + screen.width * _gapAcross) / screen.width
          : (cardH + screen.height * _gapDown) / bandHeight,
    );

    return Material(
      // theme-exempt: the wash below paints the distro's own colour; Material
      // must not put an opaque slab under it.
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => ref.read(workspaceOverviewProvider.notifier).close(),
              child: const _Backdrop(),
            ),
          ),
          // ─── POSITIONED, NOT STACKED IN A COLUMN ────────────────────────
          //
          // See the constants at the head of this file. Each `top` below is the
          // measurement it is named after, so a position can be checked against
          // the reference without running the app.
          //
          // No SafeArea. These fractions are of the whole screen, which is what
          // was measured, and insetting them by the status bar would shift
          // every one of them by a different amount on every device.
          // The band is the card plus one gap either side. It is what CLIPS the
          // neighbours: they are full size and simply run out of it, which is
          // the shape the reference has and the reason nothing here is scaled
          // down to suggest depth.
          Positioned(
            top: bandTop,
            left: 0,
            right: 0,
            height: bandHeight,
            child: PageView.builder(
              controller: _pages,
              scrollDirection: horizontal ? Axis.horizontal : Axis.vertical,
              // ─── ONE MORE THAN THERE ARE, UNTIL THE CEILING ───────
              //
              // The extra index is the ADD card: swipe past the last
              // workspace and there is a place for the next one, with a
              // plus in it. Adding a page happens where the page will be
              // rather than at a button somewhere else, which is also why
              // the control row can stay as sparse as it is.
              //
              // It disappears at [WorkspaceCount.max], because a slot you
              // can reach and cannot use is worse than no slot.
              itemCount: count < WorkspaceCount.max ? count + 1 : count,
              // ─── SCROLLING RETARGETS, AND IT DID NOT ──────────────
              //
              // This had no `onPageChanged`, so the overview's own scroll
              // position and `activeWorkspaceProvider` were unrelated:
              // the dots stayed on the desktop's page and, worse, the
              // trash deleted whatever the DESKTOP was on rather than the
              // card in front of you. Swiping two cards along and tapping
              // delete took the wrong workspace.
              //
              // Guarded on the add card, which is not a workspace and has
              // no index to go to.
              onPageChanged: (page) {
                if (page >= count) return;
                ref.read(activeWorkspaceProvider.notifier).goTo(page);
              },
              itemBuilder: (context, page) => page >= count
                  ? _AddCard(
                      theme: theme,
                      height: cardH,
                      width: cardW,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref
                            .read(workspaceCountProvider.notifier)
                            .set(count + 1);
                      },
                    )
                  : _Card(
                      theme: theme,
                      page: page,
                      height: cardH,
                      width: cardW,
                      glass: true,
                      // Only a workspace's own wallpaper: the glass card
                      // otherwise lets Android's show through, as before.
                      wallpaper: workspaceWallpaperImage(theme, page),
                      onLongPress: () =>
                          showWorkspaceSheet(context, ref, theme, page),
                      onAddWidget: () {
                        // Picker first: it pushes before returning, and this
                        // context is gone once the overview closes.
                        ref.read(activeWorkspaceProvider.notifier).goTo(page);
                        showDeskletPicker(context, ref, theme, page: page);
                        ref.read(workspaceOverviewProvider.notifier).close();
                      },
                      head: _CardHead(
                        theme: theme,
                        page: page,
                        count: count,
                        onCustomize: () =>
                            showWorkspaceSheet(context, ref, theme, page),
                        onMadeHome: () => _pages?.animateToPage(
                          0,
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref.read(activeWorkspaceProvider.notifier).goTo(page);
                        ref.read(workspaceOverviewProvider.notifier).close();
                      },
                    ),
            ),
          ),
          Positioned(
            top: screen.height * _rowTop,
            left: 0,
            right: 0,
            child: _Pages(theme: theme, count: count),
          ),
          Positioned(
            top: screen.height * _barTop,
            left: 0,
            right: 0,
            child: ChromeScope(
              data: ChromeData.fromPalette(
                palette,
                typography: theme.typography,
                textScale: theme.textScale,
                family: theme.chromeFamily,
                opacity: theme.surfaceOpacity,
                panelBlur: theme.panelBlur,
                panelTint: theme.panelTint,
                panelRadius: theme.panelRadius,
              ),
              child: DesktopActionBar(
                theme: theme,
                // LABELS STAY. The glyph-only argument was made against a
                // six-column bar squeezed under a three-card strip; the
                // reference keeps its words, wraps them to two lines, and
                // fits five comfortably. Six is the case that will not, and
                // that is a per-distro answer rather than a global one.
                showLabels: true,
                plated: false,
                actions: desktopActions(
                  context: context,
                  ref: ref,
                  theme: theme,
                  navigator: Navigator.of(context),
                  // THE OVERVIEW IS NOT A ROUTE. There is nothing to pop:
                  // it is a Stack layer toggled by a provider, so going
                  // away means closing that. This is the one thing the two
                  // surfaces do differently and it is why `desktopActions`
                  // takes a callback at all.
                  dismiss: () =>
                      ref.read(workspaceOverviewProvider.notifier).close(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Where GNOME's overview puts things, as fractions of the screen.
///
/// Search sits where the Spatial Desktop's home mark does; the band below it
/// stops above the dash, which takes the control row's place.
const _gnomeSearchTop = 0.075;
const _gnomeBandTop = 0.14;
const _gnomeBandBottom = 0.80;
const _gnomeDashBottom = 0.04;

/// How many favourites the dash carries before the app grid button.
const _gnomeDashCount = 5;

/// GNOME's Activities overview: search, the workspaces as cards, and the dash.
///
/// ─── THE SAME PAGER, A DIFFERENT FRAME ──────────────────────────────────────
///
/// The cards, the add card and the retargeting are the Spatial Desktop's, and
/// they are shared rather than copied: [_Card] and [_AddCard] draw both. What
/// changes is everything around them. GNOME has no home mark and no action
/// bar; it has a search field on top and the dash at the foot, and typing
/// replaces the cards with results, which is how most GNOME users launch apps.
///
/// ─── THE CARDS SHOW THE WALLPAPER ───────────────────────────────────────────
///
/// The real wallpaper is drawn by Android beneath Flutter, so it cannot be
/// scaled into a card. The card draws the same picture itself, from the theme
/// pack or the user's file, through the resolver the wallpaper screen uses. A
/// remote source has no local copy and falls back to the quiet plate.
class _GnomeOverview extends ConsumerStatefulWidget {
  const _GnomeOverview({
    required this.theme,
    required this.count,
    required this.pages,
    required this.horizontal,
  });

  final EffectiveTheme theme;
  final int count;
  final PageController pages;
  final bool horizontal;

  @override
  ConsumerState<_GnomeOverview> createState() => _GnomeOverviewState();
}

class _GnomeOverviewState extends ConsumerState<_GnomeOverview> {
  /// Travel and speed of the overview's vertical drag.
  final _swipe = VerticalSwipe();

  final _search = TextEditingController();
  final _focus = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _close() => ref.read(workspaceOverviewProvider.notifier).close();

  /// The app grid, from the dash button or a second swipe up.
  void _openGrid() {
    _close();
    openApps(ref);
  }

  Future<void> _launch(AppEntry app) async {
    HapticFeedback.lightImpact();
    // Read before closing: closing unmounts this overview, and `ref` is unsafe
    // from then on (the "Using ref when a widget is unmounted" crash).
    final apps = ref.read(appListProvider.notifier);
    final usage = ref.read(usageProvider.notifier);
    _close();
    await apps.launch(app);
    await usage.record(app.componentKey);
  }

  /// Substring, in list order, for the reason the drawer's filter is: results
  /// that reorder under a thumb between press and release launch the wrong app.
  List<AppEntry> _results(List<AppEntry> apps) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return [
      for (final a in apps)
        if (a.label.toLowerCase().contains(q)) a,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final palette = theme.palette;
    final screen = MediaQuery.sizeOf(context);
    final apps = ref.watch(shellAppsProvider(theme));
    final results = _results(apps);

    final bandTop = screen.height * _gnomeBandTop;
    final bandHeight = screen.height * (_gnomeBandBottom - _gnomeBandTop);
    final cardHeight = bandHeight * 0.94;
    final wallpaper = wallpaperImageFor(theme, previewWallpaperFor(theme));

    return Material(
      // theme-exempt: the wash below paints the distro's own colour.
      color: Colors.transparent,
      child: GestureDetector(
        // GNOME's touch gestures: up again is the app grid, down is back to
        // the desktop. Horizontal drags belong to the pager.
        onVerticalDragStart: _swipe.start,
        onVerticalDragUpdate: _swipe.update,
        onVerticalDragEnd: (d) {
          switch (_swipe.end(d)) {
            case SwipeDirection.up:
              _openGrid();
            case SwipeDirection.down:
              _close();
            case SwipeDirection.none:
              break;
          }
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: ColoredBox(
                  color: palette.bgBottom.withValues(alpha: 0.98),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Positioned(
              top: screen.height * _gnomeSearchTop,
              left: 48,
              right: 48,
              child: _GnomeSearch(
                theme: theme,
                controller: _search,
                focus: _focus,
                onChanged: (v) => setState(() => _query = v),
                onSubmitted: (_) {
                  if (results.isNotEmpty) _launch(results.first);
                },
              ),
            ),
            Positioned(
              top: bandTop,
              left: 0,
              right: 0,
              height: bandHeight,
              child: _query.trim().isNotEmpty
                  ? _GnomeResults(
                      theme: theme,
                      apps: results,
                      onLaunch: _launch,
                    )
                  : PageView.builder(
                      controller: widget.pages,
                      scrollDirection:
                          widget.horizontal ? Axis.horizontal : Axis.vertical,
                      itemCount: widget.count < WorkspaceCount.max
                          ? widget.count + 1
                          : widget.count,
                      onPageChanged: (page) {
                        if (page >= widget.count) return;
                        ref.read(activeWorkspaceProvider.notifier).goTo(page);
                      },
                      itemBuilder: (context, page) => page >= widget.count
                          ? _AddCard(
                              theme: theme,
                              height: cardHeight,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(workspaceCountProvider.notifier)
                                    .set(widget.count + 1);
                              },
                            )
                          : _Card(
                              theme: theme,
                              page: page,
                              height: cardHeight,
                              // This workspace's own wallpaper, else the
                              // shared one.
                              wallpaper:
                                  workspaceWallpaperImage(theme, page) ??
                                      wallpaper,
                              onLongPress: () => showWorkspaceSheet(
                                context,
                                ref,
                                theme,
                                page,
                              ),
                              onAddWidget: () {
                                // Picker first: it pushes before returning,
                                // and the overview's context is gone once
                                // it closes.
                                ref
                                    .read(activeWorkspaceProvider.notifier)
                                    .goTo(page);
                                showDeskletPicker(
                                  context,
                                  ref,
                                  theme,
                                  page: page,
                                );
                                _close();
                              },
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(activeWorkspaceProvider.notifier)
                                    .goTo(page);
                                _close();
                              },
                            ),
                    ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: screen.height * _gnomeDashBottom +
                  MediaQuery.viewPaddingOf(context).bottom,
              child: Center(
                child: _GnomeDash(
                  theme: theme,
                  apps: apps,
                  onLaunch: _launch,
                  onGrid: _openGrid,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search field: a pill, as GNOME draws it.
///
/// Not focused on open. GNOME on a touchscreen leaves the keyboard down until
/// the field is touched, and a keyboard over the dash on every Activities tap
/// would hide the thing most people came for.
class _GnomeSearch extends StatelessWidget {
  const _GnomeSearch({
    required this.theme,
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onSubmitted,
  });

  final EffectiveTheme theme;
  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = theme.palette;
    final style = TextStyle(
      fontFamily: theme.typography.display,
      fontSize: 15 * theme.textScale,
      color: palette.onDark,
    );
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: palette.onDark.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            size: 18,
            color: palette.onDark.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.go,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: style,
              cursorColor: palette.accent,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: context.t('drawer.searchApps'),
                hintStyle: style.copyWith(
                  color: palette.onDark.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What typing shows in place of the cards: matching apps as large icons.
class _GnomeResults extends StatelessWidget {
  const _GnomeResults({
    required this.theme,
    required this.apps,
    required this.onLaunch,
  });

  final EffectiveTheme theme;
  final List<AppEntry> apps;
  final ValueChanged<AppEntry> onLaunch;

  @override
  Widget build(BuildContext context) {
    final palette = theme.palette;
    if (apps.isEmpty) {
      return Center(
        child: Text(
          context.t('drawer.noApps'),
          style: TextStyle(
            fontFamily: theme.typography.display,
            fontSize: 14 * theme.textScale,
            color: palette.onDark.withValues(alpha: 0.5),
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 96,
        mainAxisExtent: 104,
      ),
      itemCount: apps.length,
      itemBuilder: (context, i) {
        final a = apps[i];
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onLaunch(a),
          child: Column(
            children: [
              const SizedBox(height: 6),
              AppIcon(entry: a, size: 56),
              const SizedBox(height: 8),
              // Shrinks to fit, never cut mid-word or ended in an ellipsis.
              FitLabel(
                a.label,
                maxLines: 2,
                style: TextStyle(
                  fontFamily: theme.typography.display,
                  fontSize: 12 * theme.textScale,
                  height: 1.2,
                  color: palette.onDark,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The dash: favourites in a floating pill, the app grid button at the end.
///
/// Fed from [HomeLayout.dockKeys], the same pins and most-used fallback the
/// dock reads, so pinning an app on any surface puts it here too.
class _GnomeDash extends ConsumerWidget {
  const _GnomeDash({
    required this.theme,
    required this.apps,
    required this.onLaunch,
    required this.onGrid,
  });

  final EffectiveTheme theme;
  final List<AppEntry> apps;
  final ValueChanged<AppEntry> onLaunch;
  final VoidCallback onGrid;

  static const _icon = 44.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = theme.palette;
    final byKey = {for (final a in apps) a.componentKey: a};
    var keys = HomeLayout.dockKeys(
      theme.prefs,
      frequent: ref.watch(frequentAppsProvider),
      capacity: _gnomeDashCount,
      defaultLimit: _gnomeDashCount,
      fill: [for (final a in apps) a.componentKey],
    );
    if (keys.isEmpty) {
      keys = [for (final a in apps.take(_gnomeDashCount)) a.componentKey];
    }
    final shown = [
      for (final k in keys)
        if (byKey[k] != null) byKey[k]!,
    ];

    Widget slot(Widget child, VoidCallback onTap, String label) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: _icon + 8,
              height: _icon + 8,
              child: Center(child: child),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: palette.onDark.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final a in shown)
            slot(AppIcon(entry: a, size: _icon), () => onLaunch(a), a.label),
          slot(
            ChromeIcon(
              slot: ChromeIcons.appGrid,
              size: 30,
              color: palette.onDark,
              fallback: Icon(Icons.apps, size: 30, color: palette.onDark),
            ),
            onGrid,
            context.t('drawer.allApps'),
          ),
        ],
      ),
    );
  }
}

/// One workspace, at the measured size.
///
/// ─── NO TRANSFORM ANY MORE ──────────────────────────────────────────────────
///
/// This rotated and shrank by distance from centre, on the reasoning that a
/// strip of cards needs depth to read as a strip. Both settled at zero once the
/// reference was measured with content in it: its neighbours are full size and
/// simply run off the screen edge, and the depth is between the card and the
/// SCREEN rather than between the cards.
///
/// At zero the AnimatedBuilder was still rebuilding this subtree on every pixel
/// of every scroll to apply an identity matrix, so it is gone, and with it the
/// controller this widget no longer has any reason to hold.
class _Card extends StatelessWidget {
  const _Card({
    required this.theme,
    required this.page,
    required this.height,
    required this.onTap,
    this.onLongPress,
    this.onAddWidget,
    this.wallpaper,
    this.head,
    this.width,
    this.glass = false,
  });

  /// Opens this workspace's sheet (name, wallpaper, widgets).
  final VoidCallback? onLongPress;

  /// Adds a widget to this workspace. Shown as a plus only while it is empty.
  final VoidCallback? onAddWidget;

  /// The card's width. Null keeps the GNOME overview's share of the screen.
  final double? width;

  /// Draw the card as clear glass over the real wallpaper, in the phone's own
  /// outline. False keeps the GNOME overview's quiet plate.
  final bool glass;

  final EffectiveTheme theme;

  /// The page's own actions, drawn across the top of the card. Null on
  /// GNOME's overview, which has none.
  final Widget? head;

  /// The desktop's picture, drawn inside the card on GNOME's overview. Null
  /// keeps the quiet plate the Spatial Desktop uses.
  final ImageProvider? wallpaper;
  final int page;

  /// Resolved by the owner, because on a vertical pager it depends on where the
  /// control row is and this widget has no business knowing that.
  final double height;

  final VoidCallback onTap;

  /// Nothing on this workspace yet, so the card offers the plus.
  bool get _isEmpty =>
      !theme.prefs.desklets.any((d) => d.page == page) &&
      !(theme.desktopIcons &&
          theme.prefs.homeItems.any((i) => i.page == page));

  String? get _name => workspaceNameFor(theme, page);

  @override
  Widget build(BuildContext context) {
    final palette = theme.palette;
    final screen = MediaQuery.sizeOf(context);
    // The device's corner at the card's zoom, so the outline follows the phone.
    final radius = glass ? _deviceRadius * (width ?? 0) / screen.width : 18.0;

    return Center(
      // BOTH DIMENSIONS FROM THE SCREEN. Width was already measured this way;
      // height used to be whatever the pager handed down, which is what made it
      // depend on the size of the bar underneath it.
      child: SizedBox(
        width: width ?? screen.width * _cardWidth,
        height: height,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onLongPress!();
                },
          child: DecoratedBox(
            decoration: BoxDecoration(
              // Glass: the real wallpaper shows through, lifted by a thin
              // veil and a bright edge, which is what makes it read as a
              // screen seen from further away rather than a panel over one.
              color: glass
                  ? palette.onDark.withValues(alpha: 0.07)
                  : palette.bgTop.withValues(alpha: 0.30),
              image: wallpaper == null
                  ? null
                  : DecorationImage(image: wallpaper!, fit: BoxFit.cover),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: palette.onDark.withValues(alpha: glass ? 0.26 : 0.10),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              // The actions lie OVER the page's top edge, where its status bar
              // would be, so the miniature keeps the whole screen uncropped.
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _Miniature(theme: theme, page: page),
                  ),
                  if (head != null)
                    Positioned(top: 0, left: 0, right: 0, child: head!),
                  if (onAddWidget != null && _isEmpty)
                    Center(
                      child: Semantics(
                        button: true,
                        label: context.t('home.addWidgetHere'),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onAddWidget,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        palette.onDark.withValues(alpha: 0.7),
                                    width: 1.5,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.add,
                                    size: 20,
                                    color: palette.onDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_name != null)
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF000000).withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            child: Text(
                              _name!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: palette.onDark,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The slot after the last workspace: tap it to make one.
///
/// ─── SAME BOX AS A CARD, DELIBERATELY EMPTY ─────────────────────────────────
///
/// It takes the padding and the aspect of [_Card] so the strip does not jump
/// when you swipe onto it, and it is quieter in every other respect: a lower
/// fill and a lighter edge, because it is a place rather than a page.
///
/// NO DASHES. A dashed border needs a CustomPainter in Flutter, and a painter
/// for one hairline on one card would be the most code in this file for the
/// least of it. The weight difference carries the same meaning.
class _AddCard extends StatelessWidget {
  const _AddCard({
    required this.theme,
    required this.height,
    required this.onTap,
    this.width,
  });

  final EffectiveTheme theme;

  /// The same width the real cards get. Null keeps the GNOME overview's.
  final double? width;

  /// The same height the real cards get, so the strip does not change size when
  /// you swipe onto the end of it.
  final double height;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = theme.palette;

    return Padding(
      padding: EdgeInsets.zero,
      child: Center(
        child: SizedBox(
          width: width ?? MediaQuery.sizeOf(context).width * _cardWidth,
          height: height,
          child: Semantics(
            button: true,
            label: context.t('home.addWorkspace'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.bgTop.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: palette.onDark.withValues(alpha: 0.14),
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.add,
                    size: 34,
                    color: palette.onDark.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page's real contents, scaled to fit the card.
///
/// ─── LAID OUT AT SCREEN SIZE, THEN SHRUNK ───────────────────────────────────
///
/// Not laid out at card size. `HomeGrid` and `DeskletSurfaceView` compute cell
/// geometry from the constraints they are given, so building them inside a
/// 200dp box produces a genuinely different arrangement: a desklet spanning two
/// columns might wrap, and the card would then be an honest picture of a
/// desktop that does not exist.
///
/// `OverflowBox` hands them the full screen and `Transform.scale` shrinks the
/// result, so what you see is the page you will land on, smaller.
class _Miniature extends StatelessWidget {
  const _Miniature({required this.theme, required this.page});

  final EffectiveTheme theme;
  final int page;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        // ─── BY WIDTH, AND THE CARD'S WIDTH IS THE ZOOM ─────────────────
        //
        // Contain was tried and it belongs with an aspect-locked card, which
        // this no longer is. Against a box that is 75% wide and taller than
        // that in proportion, the smaller ratio is the width one anyway, so
        // this is the same number with none of the machinery.
        //
        // `alignment: topCenter` below is what makes the crop land on the
        // BOTTOM, which is the only place it can: the top of a desktop is where
        // its clock and its desklets are.
        final scale = constraints.maxWidth / screen.width;

        return IgnorePointer(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minWidth: 0,
            maxWidth: screen.width,
            minHeight: 0,
            maxHeight: screen.height,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: screen.width,
                height: screen.height,
                child: Stack(
                  children: [
                    if (theme.desktopIcons)
                      Positioned.fill(
                        child: HomeGrid(
                          theme: theme,
                          page: page,
                          reportsIconCells: false,
                        ),
                      ),
                    Positioned.fill(
                      child: DeskletSurfaceView(theme: theme, page: page),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The wash behind the cards: the real wallpaper, dimmed.
///
/// ─── THE DESKTOP IS HIDDEN, SO THE WASH CAN BE CLEAR ────────────────────────
///
/// This was the distro's colour at 0.98, and the last two percent still let the
/// live desktop through: the clock, the dock and Activities showed as ghosts
/// behind the card, and the wallpaper was gone. `home_screen` now takes the
/// shell off the screen while the overview is open, so nothing live is left
/// under this and it only has to dim. What shows through is Android's own
/// wallpaper, the one the user is arranging around, as One UI shows it.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    // theme-exempt: a neutral dim over a picture the palette did not choose,
    // so the cards and glyphs keep their contrast on any wallpaper.
    return ColoredBox(
      color: const Color(0xFF000000).withValues(alpha: 0.30),
      child: const SizedBox.expand(),
    );
  }
}

/// The card's own actions: make it home, and remove it.
///
/// ─── ON THE CARD, BECAUSE THEY ARE ABOUT THE CARD ───────────────────────────
///
/// The house was a mark floating above the stack, and on a vertical distro it
/// sat inside the previous card's edge, so it read as belonging to the page
/// above. The trash sat beside the dots, where a tap meant for a dot could land
/// on it. Both now live in a strip across the top of the page they act on,
/// which is the One UI arrangement and the only one with no ambiguity.
///
/// ─── HOME IS INDEX ZERO ─────────────────────────────────────────────────────
///
/// Cold start and the Home button both land on page one, so "home" is not a
/// flag on a page, it is a position. A filled house says this card is in it;
/// an outlined one moves this card there. Home cannot be removed: make another
/// page home first.
///
/// ─── EMPTY GOES ON ONE TAP, FULL KEEPS TWO ──────────────────────────────────
///
/// An empty page has nothing to lose, so it goes at once with an Undo. A page
/// with icons or widgets on it arms first and deletes on the second tap, and
/// disarms if the user swipes away, so the second tap can never land on a
/// different page than the first.
class _CardHead extends ConsumerStatefulWidget {
  const _CardHead({
    required this.theme,
    required this.page,
    required this.count,
    required this.onMadeHome,
    required this.onCustomize,
  });

  /// Opens this workspace's sheet.
  final VoidCallback onCustomize;

  final EffectiveTheme theme;
  final int page;
  final int count;

  /// Bring the pager to the front after this card moves there.
  final VoidCallback onMadeHome;

  @override
  ConsumerState<_CardHead> createState() => _CardHeadState();
}

class _CardHeadState extends ConsumerState<_CardHead> {
  bool _armed = false;

  bool get _isHome => widget.page == 0;

  Future<void> _makeHome() async {
    if (_isHome) return;
    if (layoutLockRefuses(context)) return;
    HapticFeedback.selectionClick();
    final workspaces = ref.read(workspaceCountProvider.notifier);
    final active = ref.read(activeWorkspaceProvider.notifier);
    await workspaces.makeHome(widget.page);
    active.goTo(0);
    widget.onMadeHome();
  }

  void _remove() {
    if (layoutLockRefuses(context)) return;
    final workspaces = ref.read(workspaceCountProvider.notifier);
    final page = widget.page;

    if (workspaces.isEmpty(page)) {
      HapticFeedback.mediumImpact();
      // Captured now: this card is gone by the time Undo is tapped, and
      // `ref` dies with it.
      final container = ProviderScope.containerOf(context, listen: false);
      workspaces.removePage(page);
      context.showMessage(
        context.t('home.pageRemoved'),
        actionLabel: context.t('common.undo'),
        onAction: () => container
            .read(workspaceCountProvider.notifier)
            .insertEmptyPage(page),
      );
      return;
    }

    if (!_armed) {
      HapticFeedback.selectionClick();
      setState(() => _armed = true);
      context.showMessage(context.t('home.deleteWorkspaceConfirm'));
      return;
    }
    HapticFeedback.mediumImpact();
    workspaces.removePage(page);
    setState(() => _armed = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.theme.palette;

    ref.listen<int>(activeWorkspaceProvider, (_, __) {
      if (_armed) setState(() => _armed = false);
    });

    final canRemove = !_isHome && widget.count > WorkspaceCount.min;
    final trashTint = !canRemove
        ? palette.onDark.withValues(alpha: 0.28)
        : _armed
            // theme-exempt: the palette carries no danger colour, and the
            // accent is the home pill's orange, so an armed delete would read
            // as a selection.
            ? const Color(0xFFE06C75)
            : palette.onDark.withValues(alpha: 0.85);

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: palette.onDark.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(
            button: !_isHome,
            selected: _isHome,
            label: _isHome
                ? context.t('home.homePage')
                : context.t('home.makeHome'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _isHome ? null : _makeHome,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: _isHome
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: palette.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.home_rounded,
                              size: 16,
                              color: palette.onDark,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.home_outlined,
                          size: 20,
                          color: palette.onDark.withValues(alpha: 0.85),
                        ),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: context.t('home.customizeWorkspace'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onCustomize();
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.tune_rounded,
                  size: 19,
                  color: palette.onDark.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            enabled: canRemove,
            label: _armed
                ? context.t('home.deleteWorkspaceConfirm')
                : context.t('home.deleteWorkspace'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canRemove ? _remove : null,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.delete_outline, size: 19, color: trashTint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The dot strip, and the two things you can do to the set.
///
/// ─── DOTS RATHER THAN A SENTENCE ────────────────────────────────────────────
///
/// This read "Workspace 2 of 4" above a pair of chips. The strip says the same
/// thing in the shape the desktop already uses for it, and it is tappable, so
/// the overview gains a way to jump pages that does not involve scrolling the
/// card you are looking for into the middle first.
///
/// [WorkspaceDots] is the right-edge indicator lying on its side. It takes an
/// axis for exactly this and is otherwise the same widget, so the mockup's
/// 6/18/7 numbers stay in one file.
class _Pages extends ConsumerWidget {
  const _Pages({required this.theme, required this.count});

  final EffectiveTheme theme;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = theme.palette;
    final active = ref.watch(activeWorkspaceProvider);
    final notifier = ref.read(workspaceCountProvider.notifier);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ─── THE TRASH MOVED TO THE CARD ─────────────────────────────────
        //
        // It sat here, beside the dots, where a tap meant for a dot could land
        // on it. It now lives on the card it removes (see [_CardHead]), and
        // page one draws as a house, so the row says which page is home.
        WorkspaceDots(
          firstIcon: Icons.home_rounded,
          onAccent: palette.onDark,
          axis: Axis.horizontal,
          count: count,
          active: active.clamp(0, count - 1),
          stripLabel: context.t('settings.workspaces'),
          stripValue: context.t('home.workspaceNOfTotal', {
            'n': '${active.clamp(0, count - 1) + 1}',
            'total': '$count',
          }),
          dotLabel: (i) => context.t('home.workspaceN', {'n': '${i + 1}'}),
          accent: palette.accent,
          idle: palette.onDark.withValues(alpha: 0.32),
          onSelect: (i) {
            HapticFeedback.selectionClick();
            ref.read(activeWorkspaceProvider.notifier).goTo(i);
          },
        ),
        const SizedBox(width: 14),
        // ─── A GLYPH IN THE ROW, NOT A BUTTON BESIDE IT ───────────────────
        //
        // This was a 44dp plated square sitting next to a row of 6dp dots,
        // which made the row read as "some dots, and also a button". The plus
        // belongs to the strip: it is one more position on it, the one that
        // does not exist yet.
        //
        // DISABLED, NOT HIDDEN, at the ceiling. A control that disappears at
        // the boundary makes the row jump width and leaves the user wondering
        // whether they imagined it.
        Semantics(
          button: true,
          label: context.t('home.addWorkspace'),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: count < WorkspaceCount.max
                ? () {
                    HapticFeedback.selectionClick();
                    notifier.set(count + 1);
                  }
                : null,
            // 44 square of touch around an 18dp glyph, the same trick
            // `WorkspaceDots` uses to make a 6dp dot hittable.
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.add,
                size: 18,
                color: count < WorkspaceCount.max
                    ? palette.onDark.withValues(alpha: 0.85)
                    : palette.onDark.withValues(alpha: 0.28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
