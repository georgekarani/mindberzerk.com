/// Apps: the drawer, folders, and what a tile shows.
///
/// A section builder. See `appearance_section.dart` for why these are functions
/// returning widget lists rather than pages.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../../data/prefs/home_layout.dart';
import '../../../data/prefs/prefs_repository.dart';
import '../../../data/repositories/app_repository.dart';
import '../../../data/repositories/shell_apps.dart';
import '../../../design/branded_message.dart';
import '../../../design/components/components.dart';
import '../../../design/device_preview.dart';
import '../../../design/drawer_transition.dart';
import '../../../design/setting_previews.dart';
import '../../drawer/app_icon.dart' show BadgeMark;
import '../../drawer/az_rail.dart';
import '../../../engine/capabilities.dart';
import '../../../engine/effective_theme.dart';
import '../../../system/contacts_search.dart';
import '../../../system/notification_badges.dart';
import '../../command/search_settings.dart';
import '../folders_screen.dart';
import '../held_app_settings.dart';
import '../notification_history_screen.dart';
import '../search_settings_screen.dart';
import 'desktop_section.dart' show launchAnimationRow;
import '../settings_rows.dart';
import '../settings_sheets.dart';
import '../../statusbar/status_bar_page.dart' show openStatusBarPage;

/// Applications: the app drawer and its folders.
///
/// Sliced VERBATIM out of the old Layout group. Every `FilterRow`, its
/// keywords and its order are untouched; only which group they sit in
/// changed. A row that loses its keywords stops being findable by search
/// and nothing fails, so nothing here was retyped.
List<Widget> applicationsSection(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
  int workspaces,
  String q,
) {
  final notifier = ref.read(prefsProvider(theme.spec.id).notifier);
  // Read for symmetry with the other sections; the drawer rows write prefs
  // rather than calling native. Kept so the four builders have one shape.
  // ignore: unused_local_variable
  final api = ref.read(launcherHostApiProvider);

  // ─── THE PRECONDITION LOCALS ARE GONE ───────────────────────────────────
  //
  // `railIsUsable` and `rowsAreUsable` each folded a capability together with a
  // precondition on another setting, and both rows then refused on either. That
  // was one rule doing two jobs, and the second job is now the rows' own: a
  // setting in the way gets set, not reported.
  //
  // What is left is the capability, read inline at each row, which is the only
  // half a user cannot act on.

  final groups = <Widget>[
    // The columns stepper, the scroll style and the grouping all describe this
    // one picture, and none of them is legible as a number. The stepper's own
    // ChipValue already shows a thumbnail while you drag it; this is the same
    // grid at rest, so the page opens on the thing it is about.
    SettingPreview(
      query: q,
      caption: context.t('settings.drawerLive'),
      child: SinglePreview(
        child: DevicePreview(
          palette: theme.palette,
          mode: DevicePreviewMode.drawer,
          cols: theme.drawerCols,
        ),
      ),
    ),

    SettingsGroup(
      key: const ValueKey('apps.drawer'),
      label: context.t('settings.appDrawer_2'),
      query: q,
      rows: [
        // The sticker bar sits over the drawer too, so its page is one tap
        // from here as well as from Desktop and dock › Top bar.
        FilterRow(
          const ['status bar', 'stickers', 'battery', 'notifications'],
          SettingsRow(
            icon: Icons.emoji_emotions_outlined,
            accent: true,
            title: context.t('statusBar.title'),
            subtitle: context.t('statusBar.rowSub'),
            trailing: const Chevron(),
            onTap: () => openStatusBarPage(context),
          ),
        ),
        FilterRow(
          const ['opacity', 'drawer', 'transparency', 'apps'],
          OpacityRow(
            label: context.t('settings.drawerOpacity'),
            value: theme.drawerOpacity,
            following: theme.prefs.drawerOpacity == null,
            onChanged: (v) =>
                notifier.edit((p) => p.copyWith(drawerOpacity: v)),
            onFollow: () =>
                notifier.edit((p) => p.clearing(drawerOpacity: true)),
          ),
        ),
        FilterRow(
          const ['drawer columns', 'app drawer', 'columns'],
          SettingsRow(
            icon: Icons.view_column_outlined,
            accent: true,
            title: context.t('settings.drawerColumns'),
            // ── THE ONE ROW THAT DISAGREES WITH ITS GROUP ──────────────
            //
            // The group says "All distros" and means it for scrolling,
            // grouping, sorting and the search bar, all of which are promoted.
            // Column count is not: how wide the grid is belongs to the distro
            // the same way its home grid does, and a Plasma Kickoff list and a
            // GNOME page grid do not want the same number.
            //
            // Marked on the row rather than by splitting the group, because a
            // group of one exists to carry a heading nobody needed. Three or
            // four rows in the whole app need this and none of them is worth a
            // heading of its own.
            // ── AND THE OTHER REASON IT CAN BE INERT ───────────────────
            //
            // Library was the only cause this row knew about, because it was
            // the only one anything computed. A Kickoff list, a dmenu line and
            // the tool menu all have exactly one column too, and on those the
            // row was live and did nothing. See [ThemeCapabilities].
            subtitle: !theme.canChooseDrawerColumns.available
                ? context.t(theme.canChooseDrawerColumns.why!)
                : theme.drawerGrouping == 'library'
                    ? tr('settings.theLibraryIsTwo')
                    : tr('settings.thisDistro'),
            subtitleTint: (!theme.canChooseDrawerColumns.available ||
                    theme.drawerGrouping == 'library')
                ? SettingsSkin.of(context).warn
                : null,
            trailing: ChipValue(
              label: '${theme.drawerCols}',
              preview: DevicePreview(
                palette: theme.palette,
                mode: DevicePreviewMode.drawer,
                cols: theme.drawerCols,
              ),
            ),
            // ── INERT UNDER LIBRARY ────────────────────────────────
            //
            // The library is two columns and its tile is drawn for two: three
            // large icons plus a cluster does not survive being squeezed to a
            // fifth of the screen. So the number is not a preference there, it
            // is a property of the layout.
            //
            // A null `onTap` is how `SettingsRow` says inert; it has no
            // `enabled` flag. The tinted subtitle carries the reason, the same
            // way `_GestureRow` tints its workspace-scrolling warning.
            onTap: (theme.drawerGrouping == 'library' ||
                    !theme.canChooseDrawerColumns.available)
                ? null
                : () => showStepperSheet(
                      context,
                      title: context.t('settings.drawerColumns'),
                      value: theme.drawerCols,
                      min: 3,
                      max: 8,
                      onChanged: (v) =>
                          notifier.edit((p) => p.copyWith(drawerCols: v)),
                    ),
          ),
        ),
        // ── THE PICTURE IS THE CONTROL ─────────────────────────────
        //
        // The old segmented control's own comment made the case for this and
        // stopped one step short: it said these are three options worth trying
        // against each other and that a sheet is the friction stopping anyone
        // finding the cube. Both true, and "List / Pages / Cube" still names
        // three things rather than showing them.
        //
        // See [ScrollStyleTile] for why these are hand-drawn rather than
        // DevicePreview modes: the difference is motion, so each tile shows
        // the artefact that gives the style away instead.
        FilterRow(
          const [
            'drawer',
            'scroll',
            'pages',
            'cube',
            'cylinder',
            'sphere',
            'depth',
            'stack',
            'list',
            'vertical',
          ],
          // ── A TAP PLAYS THE STYLE IT PICKS ────────────────────────────
          //
          // The tiles rest frozen a third of the way through their turn, which
          // is where the six look least alike, and a tap runs the tapped one
          // through. One controller for the whole row rather than one per tile:
          // six tickers is six wakeups a frame for a page that is meant to sit
          // still while it is read. See [ScrollStylePlayer].
          ScrollStylePlayer(
            // The current style demonstrates itself once when the page opens,
            // so "what is my drawer doing" is answered without a tap.
            initial: theme.drawerScrollStyle,
            builder: (context, phase, playing, play) => PreviewChoice<String>(
              title: context.t('settings.drawerScrolls'),
              // ── DIMMED UNDER LIBRARY ───────────────────────────────
              //
              // The library is one vertical run of tiles. Pages and Cube are
              // motions for a grid of app icons and there is no sensible way to
              // page a two-column folder list, so the choice has one answer
              // there and the row says so rather than offering three.
              subtitle: !theme.canChooseDrawerMotion.available
                  ? context.t(theme.canChooseDrawerMotion.why!)
                  : theme.drawerGrouping == 'library'
                      ? tr('settings.theLibraryIsAlways')
                      : context.t('settings.oneLongListOr'),
              enabled: theme.drawerGrouping != 'library' &&
                  theme.canChooseDrawerMotion.available,
              // Shown as List regardless of what the pref holds, because that is
              // what the drawer is actually doing. Leaving the stored value
              // selected would put the ring on Cube while the screen renders a
              // list.
              value: theme.drawerGrouping == 'library'
                  ? 'vertical'
                  : theme.drawerScrollStyle,
              onSelect: (v) {
                // ─── LIST MEANS LIST, SO IT BREAKS CUSTOM ──────────────
                //
                // `drawerSortMode` defaults to 'custom', and Custom is paged
                // before `AppDrawer` ever reads the scroll style: it renders
                // from the sparse slot arrangement through `DrawerPager`, and
                // the vertical branch is not on that path at all. So picking
                // List on a fresh install saved a pref, changed the ring, and
                // changed nothing on screen.
                //
                // ─── ONLY 'custom', NOT EVERY MODE ────────────────────────
                //
                // 'mostUsed' and 'recent' are orders, and an order is perfectly
                // coherent as one long scroll: most-used first, down the page.
                // Only Custom is a LAYOUT, and a hand-placed grid of pages and
                // gaps has no meaning poured into a single column. Resetting
                // the other two would be taking away a choice that still works.
                //
                // ─── AND THE ARRANGEMENT SURVIVES ─────────────────────────
                //
                // `drawerSlots` is a separate field and is not touched here.
                // Switching back to Custom finds every app where it was left,
                // which is what makes this safe to do without asking: it is a
                // mode change, not a deletion.
                //
                // One `edit`, not two. Two writes means two rebuilds and a
                // frame where the drawer is vertical AND still custom, which is
                // the state the pager has no branch for.
                //
                // CLEARED, not set to 'az'. Alphabetical is `null` here, as
                // `drawer_items` says at its sort block: 'az' is the NAME of
                // the default, not a value anything writes. Writing the string
                // would land on the unknown-value arm, which degrades to
                // alphabetical and so would have looked correct while quietly
                // putting a value in prefs that no reader matches on.
                notifier.edit(
                  (p) => v == 'vertical' &&
                          (p.drawerSortMode ?? 'custom') == 'custom'
                      ? p
                          .copyWith(drawerScrollStyle: v)
                          .clearing(drawerSortMode: true)
                      : p.copyWith(drawerScrollStyle: v),
                );
                // PLAYED ON EVERY TAP, including a tap on the style already
                // selected. Driving this off the selected VALUE instead would
                // make that tap do nothing, which reads as the control having
                // stopped working.
                play(v);
              },
              // The third of the three drawer rows, and `PreviewChoice` has
              // carried this pair since `dockSide` needed it. Mint authors a
              // list; one tap on Pages ended that everywhere.
              following: theme.prefs.drawerScrollStyle == null,
              onFollow: () =>
                  notifier.edit((p) => p.clearing(drawerScrollStyle: true)),
              // ── LIST FIRST, THEN THE CATALOGUE ────────────────────────
              //
              // `vertical` is prepended rather than living in
              // [DrawerTransition.catalogue], because it is not a transition:
              // it selects a different widget and `app_drawer` branches on it
              // long before the pager is reached. The catalogue is the six
              // things that ARE transitions, in the order they should read.
              //
              // Six names and six blurbs live on the enum, not here. Setup lists
              // the same six, and two hand-written lists is how one of them ends
              // up a style short.
              options: [
                PreviewOption(
                  value: 'vertical',
                  label: context.t('settings.list'),
                  child: ScrollStyleTile(
                    style: 'vertical',
                    palette: theme.palette,
                  ),
                ),
                for (final t in DrawerTransition.catalogue)
                  PreviewOption(
                    value: t.value,
                    label: t.copy.$1,
                    child: ScrollStyleTile(
                      style: t.value,
                      palette: theme.palette,
                      // Only the tile being demonstrated moves. The rest hold
                      // their frozen pose, which is what makes the moving one
                      // legible.
                      phase: playing == t.value
                          ? phase
                          : ScrollStyleTile.restPhase,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),

    SettingsGroup(
      key: const ValueKey('apps.list'),
      label: context.t('settings.list'),
      query: q,
      rows: [
        // ── GROUPING, AND WHY IT IS A SEPARATE ROW ──────────────────
        //
        // A-to-Z needs letter headings, and letter headings need a
        // continuous scroll to sit in: there is nowhere to put "M" on a
        // page that turns. As a fourth value of the row above, choosing
        // it would have had to silently also mean "stop being paged",
        // and two options in one control would have disabled each other.
        //
        // SHOWN DISABLED rather than hidden when the layout is paged.
        // Hiding it means someone who read about the feature concludes
        // it does not exist; disabling it with the reason attached
        // teaches the rule in one glance.
        // ── THREE VALUES, SO NOT A SWITCH ANY MORE ────────────────────
        //
        // This was a toggle reading `drawerGrouping == 'az'`, which was exact
        // while the field held two values. It holds three now, and a switch
        // cannot express the third: turning it off from Library would have to
        // pick between 'none' and 'az' on the user's behalf, and there is no
        // right answer to that.
        //
        // `Seg` is the same control the search-bar row directly below uses for
        // its own three positions, so this is the house pattern rather than a
        // new one.
        //
        // ENABLED ON EVERY LAYOUT, unlike before. A to Z headings genuinely
        // only make sense down a list, but FOLDERS work in a paged grid as
        // well as a scroll, so gating the whole row on `vertical` would have
        // hidden Library from the layouts that can use it. The subtitle
        // carries the caveat instead.
        FilterRow(
          const [
            'a to z',
            'az',
            'alphabet',
            'grouping',
            'sections',
            'library',
            'folders',
            'categories',
          ],
          SettingsRow(
            icon: Icons.sort_by_alpha,
            title: context.t('settings.groupAToZ'),
            subtitle: !theme.canChooseDrawerGrouping.available &&
                    theme.drawerGrouping != 'library'
                ? context.t(theme.canChooseDrawerGrouping.why!)
                : switch (theme.drawerGrouping) {
                    'library' => tr('settings.appsFiledIntoCategory'),
                    // No longer "headings need the list layout". Picking A to Z
                    // now GIVES them the list layout, by the same rule the two
                    // rows below follow. A subtitle explaining a prerequisite is
                    // the launcher knowing the answer and asking the user to go
                    // and type it in.
                    'az' => tr('settings.letterHeadingsDownThe'),
                    _ => tr('settings.oneFlatRunOf'),
                  },
            trailing: Seg(
              enabled: theme.canChooseDrawerGrouping.available ||
                  theme.drawerGrouping == 'library',
              value: theme.drawerGrouping,
              // elementary authors `library` and Zorin authors it too. One tap
              // here buried both, on every distro, with nothing saying so.
              following: theme.prefs.drawerGrouping == null,
              onFollow: () =>
                  notifier.edit((p) => p.clearing(drawerGrouping: true)),
              // NOT `const`. The Library entry below is conditional on a
              // capability read at build time, and a conditional element makes
              // the whole literal non-constant. Every other options map on this
              // page stays const; this one cannot, which is the small price of
              // the option existing on some distros and not others.
              options: {
                'none': tr('settings.backup.off'),
                'az': tr('settings.aToZ'),
                // ─── LIBRARY ONLY WHERE THE DISTRO CLAIMS IT ────────────
                //
                // Dropped from the OPTIONS rather than greying the row,
                // because the row itself still works: Off and A to Z are live
                // on every distro that gets this far. Greying all three to
                // refuse one would take away two settings to remove a third.
                //
                // The one case the rule has to survive is a user already ON
                // Library on a distro that never authored it, from before this
                // gate existed. `canUseLibrary` reads the authored value, so
                // they keep the option visible until they leave it, and the
                // `value` below has something to match. Dropping it out from
                // under them would render a Seg with no selection.
                if (theme.canUseLibrary.available ||
                    theme.drawerGrouping == 'library')
                  'library': tr('settings.library'),
              },
              onChanged: (v) => notifier.edit((p) {
                // Only 'az' implies anything. 'off' is a flat run, which every
                // layout can render, and 'library' is category bubbles, which
                // reach a different widget entirely and would be actively wrong
                // to drag the scroll style along with.
                if (v != 'az') return p.copyWith(drawerGrouping: v);
                var next = p.copyWith(
                  drawerGrouping: v,
                  drawerScrollStyle: 'vertical',
                );
                if ((p.drawerSortMode ?? 'custom') == 'custom') {
                  next = next.clearing(drawerSortMode: true);
                }
                return next;
              }),
            ),
          ),
        ),

        // ── THE SHAPE OF THE LIST ──────────────────────────────────────
        //
        // Sits ABOVE the index because it is the bigger of the two decisions
        // and the index reads as a detail of it. A rail is a way to move
        // through a list; rows are what the list IS.
        FilterRow(
          const [
            'rows',
            'list style',
            'label',
            'names',
            'compact',
            'one column',
          ],
          SettingsRow(
            icon: Icons.view_agenda_outlined,
            title: context.t('settings.listShape'),
            // ─── GREY FOR THE DISTRO, RECONFIGURE FOR A SETTING ────────
            //
            // The rule, stated once here and followed by the two rows below.
            //
            // A DISTRO limit greys, because the user cannot do anything about
            // it: Kickoff is a list, the terminal has no grid, elementary draws
            // its own menu. Naming the reason teaches them something true about
            // the distro they chose.
            //
            // Another SETTING in the way reconfigures, because they CAN do
            // something about it and making them go and do it is just a puzzle.
            // Picking Rows plainly means "I want a list of names"; refusing
            // until they have also set the layout above is the launcher knowing
            // the answer and withholding it.
            //
            // Never hide. A control that vanishes teaches nothing and reads as
            // a bug the next time somebody remembers it existing.
            subtitle: theme.canChooseListStyle.available
                ? tr('settings.cellsInAGrid')
                : context.t(theme.canChooseListStyle.why!),
            subtitleTint: theme.canChooseListStyle.available
                ? null
                : SettingsSkin.of(context).warn,
            trailing: Seg(
              // The CAPABILITY only. `rowsAreUsable` folded the layout
              // precondition in here, which is now the thing this row fixes
              // rather than a reason to refuse.
              enabled: theme.canChooseListStyle.available,
              value: theme.drawerListStyle,
              options: {
                'grid': tr('drawer.viewGrid'),
                'rows': tr('settings.rows'),
              },
              onChanged: (v) => notifier.edit((p) {
                if (v != 'rows') return p.copyWith(drawerListStyle: v);
                // Rows imply the list. Both preconditions in one write, so
                // there is no frame where the drawer is rows-and-paged.
                var next = p.copyWith(
                  drawerListStyle: v,
                  drawerScrollStyle: 'vertical',
                );
                if ((p.drawerSortMode ?? 'custom') == 'custom') {
                  next = next.clearing(drawerSortMode: true);
                }
                return next;
              }),
            ),
          ),
        ),

        // ── ROWS THAT OPEN ─────────────────────────────────────────────
        //
        // Under List shape, because it is a property of a row and means
        // nothing without one. Follows the same rule as the two rows around
        // it: the capability greys, another setting in the way gets set.
        FilterRow(
          const [
            'expand',
            'shortcuts',
            'long press',
            'row',
            'actions',
            'app shortcuts',
          ],
          SettingsRow(
            icon: Icons.unfold_more,
            title: context.t('settings.expandingRows'),
            subtitle: theme.canExpandRows.available
                ? tr('settings.holdANameFor')
                : context.t(theme.canExpandRows.why!),
            subtitleTint: theme.canExpandRows.available
                ? null
                : SettingsSkin.of(context).warn,
            trailing: Seg(
              enabled: theme.canExpandRows.available,
              value: theme.drawerRowExpand,
              options: {
                'off': tr('settings.backup.off'),
                'on': tr('settings.on'),
              },
              onChanged: (v) => notifier.edit((p) {
                if (v != 'on') return p.copyWith(drawerRowExpand: v);
                // On implies the whole surface: the list, in rows, not
                // Custom. Three preconditions in one write, so there is no
                // frame in which a paged grid is asked to expand a row.
                var next = p.copyWith(
                  drawerRowExpand: v,
                  drawerScrollStyle: 'vertical',
                  drawerListStyle: 'rows',
                );
                if ((p.drawerSortMode ?? 'custom') == 'custom') {
                  next = next.clearing(drawerSortMode: true);
                }
                return next;
              }),
            ),
          ),
        ),

        // ── THE INDEX, AND WHY IT IS GREYED RATHER THAN HIDDEN ─────────
        //
        // It needs the list layout AND A to Z headings, because an index
        // points at sections and neither a page nor a flat run has any. That
        // is two preconditions, both set by the two rows directly above, and
        // both nameable in a sentence.
        //
        // The grouping row above stays live on every layout and carries its
        // caveat in the subtitle, because Library genuinely works on a paged
        // grid. This one does not work at all outside `vertical` + `az`, so it
        // greys, which is the rule `capabilities.dart` argues for: a control
        // that is live and inert teaches its own user that settings are
        // unreliable.
        //
        // ── LITERALS, NOT context.t ────────────────────────────────────
        //
        // Same call `DrawerTransition.copy` makes and for the same reason: the
        // i18n sweep has not reached these rows, and `t` against a key that
        // does not exist renders the key, which is worse on screen than
        // English is. These four strings go in with P1.
        FilterRow(
          const [
            'index',
            'rail',
            'alphabet',
            'fast scroll',
            'scrubber',
            'jump to letter',
            'a to z',
          ],
          SettingsRow(
            icon: Icons.format_list_numbered,
            title: context.t('settings.indexRail'),
            // Same rule as List shape above. The index has TWO preconditions,
            // the layout and the headings, and needing two is the strongest
            // argument for setting them rather than explaining them: a subtitle
            // that says "and also turn on headings" is a worse instruction than
            // just turning them on.
            subtitle: theme.canChooseIndexRail.available
                ? tr('settings.jumpToALetter')
                : context.t(theme.canChooseIndexRail.why!),
            subtitleTint: theme.canChooseIndexRail.available
                ? null
                : SettingsSkin.of(context).warn,
            trailing: Seg(
              enabled: theme.canChooseIndexRail.available,
              value: theme.drawerIndexRail,
              // No `following` pair, unlike every Seg around it. There is no
              // distro arm to follow: see `LauncherPrefs.drawerIndexRail` for
              // why this field stops at the user. A link back to a default
              // that does not exist would be a control for nothing.
              options: {
                for (final r in IndexRail.catalogue) r.value: r.copy.$1,
              },
              onChanged: (v) => notifier.edit((p) {
                if (v == 'off') return p.copyWith(drawerIndexRail: v);
                var next = p.copyWith(
                  drawerIndexRail: v,
                  drawerScrollStyle: 'vertical',
                  drawerGrouping: 'az',
                );
                if ((p.drawerSortMode ?? 'custom') == 'custom') {
                  next = next.clearing(drawerSortMode: true);
                }
                return next;
              }),
            ),
          ),
        ),
      ],
    ),

    SettingsGroup(
      key: const ValueKey('apps.search'),
      label: context.t('searchSettings.title'),
      query: q,
      rows: [
        // Three positions, not two. 'off' hides the bar for people who
        // reach search by gesture or by the desktop search desklet; the
        // drawer keeps its empty first row either way, because that gap
        // clears the status bar rather than the search field.
        FilterRow(
          const ['search', 'search bar', 'search position'],
          SettingsRow(
            icon: Icons.search,
            accent: true,
            title: context.t('settings.searchBar'),
            subtitle: theme.canMoveSearchBar.available
                ? context.t('settings.whereDrawerSearch')
                : context.t(theme.canMoveSearchBar.why!),
            trailing: Seg(
              enabled: theme.canMoveSearchBar.available,
              // ─── THE RESOLVED VALUE, LIKE EVERY ROW AROUND IT ─────────
              //
              // This read `theme.prefs.drawerSearchPosition ?? 'bottom'`: the
              // raw pref, with the engine default written out as a literal.
              // The grouping row directly above reads `theme.drawerGrouping`
              // and the layout row reads `theme.drawerScrollStyle`, both
              // resolved, and this was the one that did not.
              //
              // It could not report a distro's answer, so Deepin authoring
              // `drawerSearchPosition: "top"` left this segment insisting on
              // Bottom. The same expression was in `AppDrawer`, which is how
              // the bar and the row managed to agree while both were wrong.
              value: theme.drawerSearchPosition,
              // ─── AND THE WAY BACK TO THE DISTRO ───────────────────────
              //
              // Deepin authors `top`. Without this pair, one tap on Bottom
              // buries that on this device forever, and every distro the user
              // tries afterwards wears the choice they made on Deepin. Same
              // pair and same argument as `dockSide` in `desktop_section`.
              following: theme.prefs.drawerSearchPosition == null,
              onFollow: () =>
                  notifier.edit((p) => p.clearing(drawerSearchPosition: true)),
              options: {
                'top': tr('settings.top'),
                'bottom': tr('settings.bottom'),
                'off': tr('settings.backup.off'),
              },
              onChanged: (v) =>
                  notifier.edit((p) => p.copyWith(drawerSearchPosition: v)),
            ),
          ),
        ),
        // The web engine and the person's own bangs, launcher-wide. Its own
        // page, because the bang list is a list someone edits.
        FilterRow(
          const [
            'search engine',
            'search settings',
            'web search',
            'bang',
            'bangs',
            'google',
            'duckduckgo',
            'brave',
            'bing',
            'startpage',
            'ecosia',
          ],
          Builder(
            builder: (context) {
              final search = ref.watch(searchSettingsProvider).asData?.value ??
                  const SearchSettings();
              return SettingsRow(
                icon: Icons.travel_explore,
                accent: true,
                title: context.t('searchSettings.title'),
                keepSubtitle: true,
                subtitle: search.bangs.isEmpty
                    ? search.engine.label
                    : context.t('settings.searchEngineAndBangs', {
                        'engine': search.engine.label,
                        'count': '${search.bangs.length}',
                      }),
                trailing: const Chevron(),
                onTap: () => openSearchSettings(context),
              );
            },
          ),
        ),
        // PHASE 9. Off by default; on asks for contacts access.
        FilterRow(const [
          'contacts',
          'people',
          'phone',
          'search contacts',
        ], _ContactsRow(theme: theme)),
      ],
    ),

    SettingsGroup(
      key: const ValueKey('apps.folders'),
      label: context.t('setup.step.folders'),
      query: q,
      rows: [
        FilterRow(
          const [
            'folders',
            'folder',
            // The hidden-apps section lives on the Folders page, so the words
            // people actually search for have to surface THIS row. Without
            // them, typing "hidden" in Settings finds nothing and the feature
            // looks absent.
            'hide',
            'hidden',
            'hidden apps',
            'hide app',
            'social',
            'grouping',
            'group apps',
            'suggestions',
            'games folder',
          ],
          SettingsRow(
            icon: Icons.folder_outlined,
            accent: true,
            title: context.t('settings.appsAndFolders'),
            trailing: ChipValue(
              preview: DevicePreview(
                palette: theme.palette,
                mode: DevicePreviewMode.folder,
                cols: theme.prefs.folderCols ?? 4,
                rows: theme.prefs.folderRows ?? 3,
              ),
              chevron: true,
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FoldersScreen(theme: theme),
              ),
            ),
          ),
        ),
      ],
    ),
    // ── THE WAY BACK ───────────────────────────────────────────────
    //
    // An app removed from the dock is otherwise gone with nothing on screen
    // saying so, which is the same shape as a hidden wallpaper and gets the
    // same treatment: a count, and a tap to put one back. Absent entirely when
    // nothing has been removed, rather than a row reading zero.
    if (theme.prefs.dockExcluded.isNotEmpty)
      SettingsGroup(
        key: const ValueKey('apps.dock'),
        // Raw, because there is no key for it yet and filing a DOCK row under
        // the App drawer heading is exactly the misplacement the regroup just
        // undid. It joins the i18n sweep with the scope labels.
        label: context.t('setup.step.dock'),
        query: q,
        rows: [
          FilterRow(
            const ['dock', 'removed', 'hidden', 'restore', 'put back'],
            SettingsRow(
              icon: Icons.remove_circle_outline,
              title: context.t('settings.removedFromTheDock'),
              subtitle: theme.prefs.dockExcluded.length == 1
                  ? '1 app will not be filled in'
                  : tr('settings.appsWillNotBeFilled', {
                      'n': '${theme.prefs.dockExcluded.length}',
                    }),
              trailing: const Chevron(),
              onTap: () => _showRemovedFromDock(context, ref, theme),
            ),
          ),
        ],
      ),

    // ── Badges ─────────────────────────────────────────────────────
    //
    // ─── MOTION: WHAT APPS DO WHEN YOU TOUCH THEM ─────────────────────────
    //
    // How an app opens and how it moves while you hold it are both about the
    // app, not the desktop, so they live here together rather than one under
    // Desktop and one nowhere obvious.
    SettingsGroup(
      key: const ValueKey('apps.motion'),
      label: context.t('settings.motion'),
      query: q,
      rows: [
        launchAnimationRow(context, ref, theme),
        heldAppRow(context, ref, theme),
      ],
    ),

    // MOVED FROM APPEARANCE. A badge is not a look, it is a behaviour: it
    // says an app has something waiting. It belongs beside the drawer whose
    // tiles carry it, and the permission that makes it possible belongs
    // beside the setting it enables rather than in a Permissions group of
    // one, three pages away from anything it affects.
    SettingsGroup(
      key: const ValueKey('apps.badges'),
      label: context.t('settings.badges'),
      query: q,
      rows: [
        FilterRow(
          const ['badge', 'notification', 'dot', 'count', 'unread', 'style'],
          _BadgeStyleRow(
            theme: theme,
            onPick: (v) => v == null
                ? notifier.edit((p) => p.clearing(badgeStyle: true))
                : notifier.edit((p) => p.copyWith(badgeStyle: v)),
            onColor: (v) => v == null
                ? notifier.edit((p) => p.clearing(badgeColor: true))
                : notifier.edit((p) => p.copyWith(badgeColor: v)),
            onOpacity: (v) => notifier.edit((p) => p.copyWith(badgeOpacity: v)),
          ),
        ),
        // PHASE 9. Off by default, kept on the phone, deleted when off.
        FilterRow(const [
          'notification',
          'history',
          'notification history',
          'missed',
        ], _HistoryToggleRow(theme: theme)),
        if (theme.prefs.notificationHistory == true)
          FilterRow(
            const ['notification', 'history', 'notification history'],
            SettingsRow(
              icon: Icons.history,
              accent: true,
              title: context.t('notifHistory.open'),
              trailing: const Chevron(),
              onTap: () => openNotificationHistory(context),
            ),
          ),
      ],
    ),

    SettingsGroup(
      key: const ValueKey('apps.permissions'),
      label: context.t('settings.permissions'),
      query: q,
      rows: const [
        FilterRow([
          'permission',
          'notification',
          'access',
          'badge',
          'allow',
          'grant',
        ], _BadgeAccessRow()),
      ],
    ),
  ];

  // A section page shows the drawer's list options as one row; they only
  // apply to list drawers, and most distros hide all four.
  final look = SettingsLookScope.of(context);
  if (look == null || q.isNotEmpty) return groups;

  return [
    for (final w in groups)
      if (w is SettingsGroup && w.key == const ValueKey('apps.list'))
        if (w.rows.any((r) => !isInertSettingsRow(r.child)))
          SettingsGroup(
            key: const ValueKey('apps.list.drill'),
            label: '',
            rows: [
              FilterRow(
                const ['list', 'group', 'index', 'rows', 'shape'],
                SettingsRow(
                  icon: Icons.view_list_outlined,
                  title: context.t('settings.list'),
                  trailing: const Chevron(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsSubPage(
                        title: context.t('settings.list'),
                        look: look,
                        builder: (context, ref, theme) => [
                          for (final g in applicationsSection(
                            context,
                            ref,
                            theme,
                            workspaces,
                            '',
                          ))
                            if (g.key == const ValueKey('apps.list')) g,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          const SizedBox.shrink()
      else
        w,
  ];
}

/// Gestures, plus the accessibility opt-in card they need.
///
/// Sliced VERBATIM out of the old single build method. The rows, their
/// `FilterRow` keywords and their order are byte-identical to what shipped;
/// only where they are mounted changed. That was the whole risk in this
/// refactor: a row that loses its keywords stops being findable by search and
/// nothing fails, so nothing here was retyped.

/// Contacts in search: on only when the person chose it AND Android granted it.
///
/// ─── THE SWITCH SHOWS WHAT SEARCH WILL DO ──────────────────────────────────
///
/// On in prefs with the permission refused would show a switch that is on and
/// a search with no contacts in it. So the switch reads both, and turning it on
/// while refused asks again. The answer arrives as the activity resumes, which
/// is when the grant is read again.
class _ContactsRow extends ConsumerStatefulWidget {
  const _ContactsRow({required this.theme});

  final EffectiveTheme theme;

  @override
  ConsumerState<_ContactsRow> createState() => _ContactsRowState();
}

class _ContactsRowState extends ConsumerState<_ContactsRow> {
  late final AppLifecycleListener _life = AppLifecycleListener(
    onResume: () => ref.invalidate(contactsGrantedProvider),
  );

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final granted = ref.watch(contactsGrantedProvider).asData?.value ?? false;
    final chosen = widget.theme.prefs.contactsSearch == true;
    final notifier = ref.read(prefsProvider(widget.theme.spec.id).notifier);

    return SettingsToggleRow(
      icon: Icons.contacts_outlined,
      title: context.t('settings.contactsSearch'),
      value: chosen && granted,
      onChanged: (v) async {
        if (!v) {
          await notifier.edit((p) => p.clearing(contactsSearch: true));
          return;
        }
        await notifier.edit((p) => p.copyWith(contactsSearch: true));
        if (!granted) await requestContactsAccess();
        ref.invalidate(contactsGrantedProvider);
      },
    );
  }
}

/// Notification history: the person's opt-in, which also needs the same
/// notification access the badges use. Turning it on without that access goes
/// to Android's page for it, because nothing can be kept until it is granted.
class _HistoryToggleRow extends ConsumerWidget {
  const _HistoryToggleRow({required this.theme});

  final EffectiveTheme theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(prefsProvider(theme.spec.id).notifier);
    return SettingsToggleRow(
      icon: Icons.notifications_outlined,
      title: context.t('settings.notificationHistory'),
      value: theme.prefs.notificationHistory == true,
      onChanged: (v) async {
        if (!v) {
          await notifier.edit((p) => p.clearing(notificationHistory: true));
          return;
        }
        await notifier.edit((p) => p.copyWith(notificationHistory: true));
        final access = await ref.read(notificationAccessProvider.future);
        if (!access) {
          await openNotificationAccessSettings();
          ref.invalidate(notificationAccessProvider);
        }
      },
    );
  }
}

/// Notification access: the state, and the way to change it.
class _BadgeAccessRow extends ConsumerWidget {
  const _BadgeAccessRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final granted = ref.watch(notificationAccessProvider);
    final on = granted.asData?.value ?? false;

    return SettingsRow(
      icon: on
          ? Icons.notifications_active_outlined
          : Icons.notifications_off_outlined,
      accent: true,
      title: context.t(
        on ? 'settings.badges.accessOn' : 'settings.badges.accessOff',
      ),
      subtitle: context.t(
        on ? 'settings.badges.accessOnSub' : 'settings.badges.accessOffSub',
      ),
      // ALWAYS a widget: SettingsRow.trailing is required and non-nullable. An empty
      // box when access is granted, because there is nothing left to tap
      // through to and a chevron would promise a screen that is not there.
      trailing: on ? const SizedBox.shrink() : const Chevron(),
      onTap: () async {
        await openNotificationAccessSettings();

        // NOTHING TELLS US A GRANT HAPPENED. There is no result to await and
        // no broadcast to listen for, so the state is re-asked when the user
        // comes back. Invalidating alone is not enough: the counts themselves
        // were cached by the bridge while the service was unbound, so they are
        // pulled too or the row would say granted over an empty drawer.
        ref.invalidate(notificationAccessProvider);
        await ref.read(badgeCountsProvider.notifier).refresh();
      },
    );
  }
}

/// Dot, count, or off, with the distro's own answer as the default.
///
/// Written here rather than reaching for the shape sheet, the same call
/// `_Choices` in desklet_settings makes: four mutually exclusive options is a
/// segmented row, and a sheet for it is a route push to answer a question that
/// fits on one line.
///
/// The first option is AUTO and it clears the stored value rather than writing
/// today's resolved answer. A user on auto who switches from Ubuntu to Plasma
/// should get Plasma's numbers, not the dot they were silently frozen into.
class _BadgeStyleRow extends StatelessWidget {
  const _BadgeStyleRow({
    required this.theme,
    required this.onPick,
    required this.onColor,
    required this.onOpacity,
  });

  final EffectiveTheme theme;

  /// Null means auto, which clears the preference; `off` hides badges.
  final ValueChanged<String?> onPick;

  /// Null means the distro's accent, which clears the preference.
  final ValueChanged<String?> onColor;

  final ValueChanged<double> onOpacity;

  /// Styles that carry the number, then the quiet ones. KEYS, not sentences:
  /// a `const` list cannot call `context.t`.
  static const _numbered = <({BadgeStyle style, String labelKey})>[
    (style: BadgeStyle.count, labelKey: 'settings.badges.count'),
    (style: BadgeStyle.pill, labelKey: 'settings.badges.pill'),
    (style: BadgeStyle.ring, labelKey: 'settings.badges.ring'),
    (style: BadgeStyle.corner, labelKey: 'settings.badges.corner'),
  ];
  static const _quiet = <({BadgeStyle style, String labelKey})>[
    (style: BadgeStyle.dot, labelKey: 'settings.badges.dot'),
    (style: BadgeStyle.glow, labelKey: 'settings.badges.glow'),
    (style: BadgeStyle.underline, labelKey: 'settings.badges.underline'),
  ];
  static const _colors = <({String? value, String labelKey})>[
    (value: null, labelKey: 'settings.badges.colorAccent'),
    (value: 'red', labelKey: 'settings.badges.colorRed'),
    (value: 'white', labelKey: 'settings.badges.colorWhite'),
  ];

  /// Sample counts for the preview: a few, a lot, one, none.
  static const _sampleCounts = [3, 12, 1, 0];
  /// Stand-in app colours, deliberately not the accent, so a badge in the
  /// theme's own colour still reads against them as it would on real icons.
  static const _sampleTints = [
    Color(0xFF25A35A), // theme-exempt: a stand-in chat app
    Color(0xFF3B7CF0), // theme-exempt: a stand-in mail app
    Color(0xFF8E5BD8), // theme-exempt: a stand-in camera app
    Color(0xFF2F3A4A), // theme-exempt: a stand-in music app
  ];
  static const _sampleGlyphs = [
    Icons.chat_bubble_outline_rounded,
    Icons.mail_outline_rounded,
    Icons.photo_camera_outlined,
    Icons.music_note_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final p = theme.palette;

    final stored = theme.prefs.badgeStyle;
    final mode = switch (stored) {
      null => 'auto',
      'off' => 'off',
      _ => 'custom',
    };
    final style = badgeStyleFor(theme);
    final fill = badgeFill(badgeColorFor(theme), p.accent);
    final opacity = badgeOpacityFor(theme);
    final rim = p.bgBottom.withValues(alpha: 0.85);

    final caption = switch (mode) {
      'off' => context.t('settings.badges.offSub'),
      'custom' => context.t('settings.badges.everyDistro'),
      _ => context.t(switch (shellBadgeStyle(theme)) {
          BadgeStyle.dot || BadgeStyle.glow || BadgeStyle.underline =>
            'settings.badges.showsDot',
          BadgeStyle.none => 'settings.badges.showsNone',
          _ => 'settings.badges.showsCount',
        }),
    };

    Widget label(String key) => Padding(
          padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
          child: Text(
            context.t(key).toUpperCase(),
            style: d.text.caption.copyWith(
              color: c.textMuted,
              letterSpacing: 0.8,
              fontSize: 11,
            ),
          ),
        );

    Widget tile(({BadgeStyle style, String labelKey}) o) {
      final on = mode == 'custom' && style == o.style;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onPick(o.style.name),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.only(top: 14, bottom: 10),
            decoration: BoxDecoration(
              color: on ? c.accent.withValues(alpha: 0.12) : c.surfaceAlt,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: on ? c.accent : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: 30,
                  height: 30,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.lineStrong,
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                      BadgeMark.positioned(
                        style: o.style,
                        iconSize: 30,
                        count: 3,
                        fill: fill,
                        rim: rim,
                        opacity: opacity,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.t(o.labelKey),
                  maxLines: 1,
                  style: d.text.caption.copyWith(
                    color: on ? c.text : c.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Row grid(List<({BadgeStyle style, String labelKey})> items) => Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              if (i < items.length) tile(items[i]) else const Spacer(),
            ],
          ],
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Preview: what the drawer will show, with sample counts ──
          Container(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 28),
            decoration: BoxDecoration(
              color: p.bgBottom,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < _sampleCounts.length; i++)
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _sampleTints[i],
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              _sampleGlyphs[i],
                              size: 22,
                              color: const Color(0xFFFFFFFF), // theme-exempt: glyph on a stand-in app colour
                            ),
                          ),
                        ),
                        if (style != BadgeStyle.none && _sampleCounts[i] > 0)
                          BadgeMark.positioned(
                            style: style,
                            iconSize: 46,
                            count: _sampleCounts[i],
                            fill: fill,
                            rim: rim,
                            opacity: opacity,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ── Show: the first decision ──
          label('settings.badges.show'),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                for (final m in const ['auto', 'custom', 'off'])
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (m == 'auto') return onPick(null);
                        if (m == 'off') return onPick('off');
                        // Custom starts from what is on screen now, or a
                        // count when the distro shows nothing.
                        if (mode != 'custom') {
                          onPick(
                            style == BadgeStyle.none
                                ? BadgeStyle.count.name
                                : style.name,
                          );
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: mode == m ? c.accent : null,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          context.t('settings.badges.mode.$m'),
                          textAlign: TextAlign.center,
                          style: d.text.caption.copyWith(
                            color: mode == m ? c.onAccent : c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ── Style, colour and strength: only while badges show ──
          if (mode != 'off') ...[
            label('settings.badges.numbered'),
            grid(_numbered),
            label('settings.badges.quiet'),
            grid(_quiet),
            label('settings.badges.color'),
            Row(
              children: [
                for (final o in _colors) ...[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onColor(o.value),
                    child: Column(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: badgeFill(o.value ?? 'accent', p.accent),
                            shape: BoxShape.circle,
                            border: Border.all(color: c.line),
                            boxShadow: o.value == theme.prefs.badgeColor
                                ? [
                                    BoxShadow(color: c.bg, spreadRadius: 2),
                                    BoxShadow(color: c.text, spreadRadius: 4),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.t(o.labelKey),
                          style: d.text.caption.copyWith(
                            color: o.value == theme.prefs.badgeColor
                                ? c.text
                                : c.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 22),
                ],
              ],
            ),
            label('settings.badges.strength'),
            // Shown as transparency: left is solid, right is see-through.
            ThemedSlider(
              value: 1 - opacity,
              max: 0.7,
              divisions: 7,
              onChanged: (v) => onOpacity(1 - v),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 2),
            child: Text(
              caption,
              style: d.text.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every app taken out of the auto-filled dock, with a tap to put one back.
///
/// ─── LABELS, NOT COMPONENT KEYS ─────────────────────────────────────────────
///
/// The excluded set stores component keys, which are the right thing to store
/// and the wrong thing to show: `com.whatsapp/com.whatsapp.Main` is not what
/// anyone calls WhatsApp. So the live app list resolves them, and a key with no
/// installed app falls back to the key itself rather than vanishing from the
/// list. It should not normally happen, since `HomeLayout.prune` drops dead
/// keys, but a row nobody can see is a setting nobody can undo.
void _showRemovedFromDock(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
) {
  final notifier = ref.read(prefsProvider(theme.spec.id).notifier);
  final apps = ref.read(shellAppsProvider(theme));
  final labels = {for (final a in apps) a.componentKey: a.label};
  final removed = theme.prefs.dockExcluded.toList()
    ..sort((a, b) => (labels[a] ?? a).compareTo(labels[b] ?? b));

  ThemedSheet.show<void>(
    context,
    title: context.t('settings.removedFromTheDock'),
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final key in removed)
          ThemedListRow(
            icon: Icons.add_circle_outline,
            title: labels[key] ?? key,
            // Says what putting it back actually does. The dock fills from
            // frequency, so this restores eligibility rather than a slot, and
            // promising the app returns would be a promise the filler does not
            // keep for something the user rarely opens.
            subtitle: context.t('settings.canBeFilledIn'),
            onTap: () {
              Navigator.pop(sheet);
              notifier.edit((p) => HomeLayout.restoreToDock(p, key));
              context.showMessage(
                context.t('settings.canReturnToDock', {
                  'name': labels[key] ?? key,
                }),
              );
            },
          ),
        if (removed.length > 1)
          ThemedListRow(
            icon: Icons.restart_alt,
            title: context.t('settings.putThemAllBack'),
            onTap: () {
              Navigator.pop(sheet);
              notifier.edit(HomeLayout.restoreToDock);
              context.showMessage(context.t('settings.theDockCanFill'));
            },
          ),
        const SizedBox(height: 8),
      ],
    ),
  );
}
