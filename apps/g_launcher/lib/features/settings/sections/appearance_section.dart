/// Appearance: how the desktop looks.
///
/// One of five section builders, each in its own file. They return a list of
/// widgets rather than a page, because the landing mounts them ALL FLAT when a
/// search query is typed and `SettingsGroup` filters them in place. That is
/// what keeps a row three taps deep findable by typing, and it is the reason a
/// section is a function and not a screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../../data/prefs/launcher_prefs.dart' show kNoIconPack;
import '../../../data/prefs/layout_preset.dart';
import '../../../data/prefs/prefs_repository.dart';
import '../../../data/repositories/app_repository.dart';
import '../../../design/device_preview.dart';
import '../../../design/setting_previews.dart';
import '../../../engine/capabilities.dart';
import '../../../engine/effective_theme.dart';
import '../../../system/wallpaper_accent.dart';
import '../../../engine/font_catalogue.dart';
import '../../../engine/theme_spec.dart';
import '../../boot/grub_prefs.dart';
import '../../boot/grub_screen.dart';
import '../../icons/icon_theme_screen.dart';
import '../../icons/studio_styles.dart' show studioLookLabelProvider;
import '../../rice/rice_screen.dart';
import '../settings_rows.dart';
import '../settings_sheets.dart';
import '../wallpaper_screen.dart';

String _iconsLong(EffectiveTheme theme) {
  if (theme.prefs.systemIconPack != null) {
    return tr('settings.anInstalledPackOver');
  }
  final hero = theme.prefs.iconPackId;
  // The sentinel is "no pack at all", never a name to show.
  if (hero == kNoIconPack) return tr('icons.original');
  if (hero != null) return tr('settings.iconThemeNamed', {'name': hero});
  return tr('settings.theDistrosOwnIcons');
}

String _iconsShort(EffectiveTheme theme, String? studioLook) {
  if (theme.prefs.systemIconPack != null) return tr('settings.custom');
  if (studioLook != null) return studioLook;
  final hero = theme.prefs.iconPackId;
  if (hero == kNoIconPack) return tr('icons.original');
  return hero ?? tr('settings.distro');
}

/// The trailing label on a font row.
///
/// Reads the STORED value, not the resolved family, and that is deliberate: the
/// row should say what the user chose rather than what it resolved to. "Distro"
/// is more useful than "Ubuntu" here, because the next distro will say Distro
/// too and that is the fact worth showing.
String _fontShort(String? choice) {
  if (choice == null) return tr('settings.distro');
  if (choice == systemChoice || choice == systemMonoChoice) {
    return tr('settings.system');
  }
  return choice;
}

/// Appearance: the distro, its artwork, and how text reads.
///
/// Sliced VERBATIM out of the old single build method. The rows, their
/// `FilterRow` keywords and their order are byte-identical to what shipped;
/// only where they are mounted changed. That was the whole risk in this
/// refactor: a row that loses its keywords stops being findable by search and
/// nothing fails, so nothing here was retyped.
List<Widget> appearanceSection(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
  int workspaces,
  String q,
) {
  // Derived here rather than passed, so the signature never has to name the
  // Pigeon host API type, which this file does not import.
  final notifier = ref.read(prefsProvider(theme.spec.id).notifier);
  ref.read(launcherHostApiProvider);

  // Watched, not awaited: a section builder returns widgets synchronously. The
  // rows render immediately with an empty list and pick the families up on the
  // rebuild the moment the asset is parsed, which is one frame on any device.
  final catalogue = ref.watch(fontCatalogueProvider).asData?.value;
  final fonts = catalogue?.families ?? const <FontEntry>[];
  final monoFonts = catalogue?.monospace ?? const <FontEntry>[];

  final mode = theme.prefs.themeMode ?? 'system';
  // The wallpaper's swatch first, then the distro's. PHASE 6.
  final accents = theme.offeredAccents;
  final layouts = theme.spec.layouts;
  // The stored id, else whichever card the distro marked default, else the
  // first. Never null once a distro ships presets, so the picker always has a
  // ring on something: an unselected chooser reads as broken, and there is
  // always a true answer here because `layoutFor` falls back to `layout` and
  // the default preset paints the same thing.
  final preset = theme.prefs.layoutPreset ??
      (layouts.isEmpty
          ? ''
          : layouts
              .firstWhere((l) => l.isDefault, orElse: () => layouts.first)
              .id);
  // THROUGH THE CAPABILITY, not a second `paletteLight != null`. Identical
  // today, and the point of `capabilities.dart` is that one file answers this
  // for every row rather than each computing its own.
  final hasLight = theme.hasLightMode.available;

  final groups = <Widget>[
    // ── WHAT THE PAGE IS ABOUT, AT THE TOP OF IT ───────────────────
    //
    // Icon shape, corner roundness and label length are the three settings on
    // this page whose effect you cannot picture from a value. "Squircle",
    // "22%" and "Two lines" are each accurate and each unreadable until you
    // have applied them and backed out to look, which is the loop this
    // replaces.
    //
    // The FOLDER mode rather than the drawer: it is the one that honours
    // tileRadiusFraction, which is the whole reason this picture is here.
    if (q.isEmpty)
      SettingPreview(
        key: const ValueKey('app.preview'),
        query: q,
        caption: context.t('settings.iconsAndLabelsLive'),
        child: SinglePreview(
          child: DevicePreview(
            palette: theme.palette,
            mode: DevicePreviewMode.folder,
            // The folder defaults, spelled out: EffectiveTheme resolves the
            // grid and the drawer but not these, so the two callers that
            // need them carry the same 4 and 3 LauncherPrefs documents.
            cols: theme.prefs.folderCols ?? 4,
            rows: theme.prefs.folderRows ?? 3,
            // The shape row and the roundness slider are two ways of setting
            // one thing, so the preview resolves them the same way the icon
            // pipeline does rather than reading the slider alone: a circle is
            // not a rounded square with a large radius, it is a different
            // answer, and a preview that showed one while the grid drew the
            // other would be worse than no preview.
            tileRadiusFraction: switch (theme.icons.treatment.name) {
              'circle' => 0.5,
              'square' => 0.0,
              'squircle' => 0.32,
              _ => theme.icons.cornerRadius,
            },
          ),
        ),
      ),

    // ── Personalize ────────────────────────────────────────────────
    SettingsGroup(
      key: const ValueKey('app.personalize'),
      label: context.t('settings.personalize'),
      query: q,
      rows: [
        FilterRow(
          // 'icon pack' kept as a search term even though the row is now called
          // Icons: it is what Play, Nova and Icon Pack Studio all call the
          // thing, so it is what someone will type.
          const [
            'icons',
            'icon pack',
            'icon theme',
            'adaptive',
            'yaru',
            'nova',
          ],
          SettingsRow(
            icon: Icons.grid_view_outlined,
            // "Icons", because in Linux an icon set is an icon THEME and the
            // distro is the other thing on this screen. The old title said
            // "Icon pack", which is what an APK from Play is — one of the two
            // sources the page now shows, not the whole subject.
            title: context.t('settings.icons'),
            // ─── THIS ROW WAS TAP-INERT AND SAID SO ────────────────────────
            //
            // It read "Adaptive — every app covered" with no onTap, and its
            // comment said it would grow a picker "when downloadable hero packs
            // ship". They ship now, and `IconPackPage` — a picker for the
            // third-party half — had been sitting in the tree the whole time
            // with nothing importing it.
            //
            // Both halves now live in `IconThemeScreen`, because they are not
            // alternatives: a Nova pack covers what it has art for and the
            // distro's icon theme fills the rest. See the file's header.
            subtitle: _iconsLong(theme),
            trailing: ValueLabel(
                _iconsShort(theme, ref.watch(studioLookLabelProvider))),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const IconThemeScreen()),
            ),
          ),
        ),
        // ─── ABSENT UNDER THE TERMINAL, NOT DISABLED ────────────────────
        //
        // The tui shell paints its own background over the system wallpaper,
        // so this page would let someone pick, frame and apply an image that
        // is then covered. A greyed row still answers "can I?" with "yes, but
        // not now", which is the wrong answer: the honest one is that this
        // desktop has no wallpaper at all.
        //
        // Same shape the workspaces and light-mode rows already use.
        if (theme.hasWallpaper.available)
          FilterRow(
            const ['wallpaper', 'background', 'photo', 'rotation'],
            SettingsRow(
              icon: Icons.image_outlined,
              title: context.t('settings.wallpaper'),
              trailing: const Chevron(),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WallpaperScreen(theme: theme),
                ),
              ),
            ),
          ),
      ],
    ),

    // ── Boot ───────────────────────────────────────────────────────
    //
    // Its own group: Verbose boot and GRUB are startup theatre, not the
    // look of the desktop, and they sat at the bottom of Personalize.
    SettingsGroup(
      key: const ValueKey('app.boot'),
      label: context.t('settings.boot'),
      query: q,
      rows: [
        FilterRow(
          const [
            'verbose boot',
            'boot',
            'boot log',
            'startup',
            'systemd',
            'terminal',
          ],
          SettingsToggleRow(
            icon: Icons.terminal,
            title: context.t('settings.verboseBoot'),
            // Off = the quick splash. On = the full [  OK  ] scroll every
            // time the shell opens, themed to this distro.
            // null = off; the toggle reads and writes an explicit bool.
            value: theme.prefs.verboseBoot ?? false,
            onChanged: (v) => notifier.edit((p) => p.copyWith(verboseBoot: v)),
          ),
        ),
        // ── GRUB ──────────────────────────────────────────────────────
        //
        // Beside Verbose boot because it is the same kind of choice: more
        // theatre at startup, for the people who want it. Off by default.
        ..._grubRows(context, ref, theme),
      ],
    ),

    // A LIVE PREVIEW, not another list row.
    //
    // Dock side, the app-grid button and the drawer width are spatial
    // settings, and a row that says "Dock position — Left" makes you
    // apply it and back out to find out what changed. Setup shows the
    // same picture from the same widget; Settings should not be the
    // poorer of the two just because it came first.
    //
    // Hidden while searching: a preview is not a search result, and it
    // would sit above a filtered list looking like one.
    // ── Labels ─────────────────────────────────────────────────────

    // ─── NOTIFICATION BADGES ───────────────────────────────────────────
    //
    // Its own group rather than a row under Icons, because the first thing in
    // it is a PERMISSION and permissions deserve to be asked for somewhere the
    // user can read a sentence about what they are granting. Android's own
    // dialog is going to tell them this app can read every notification on the
    // phone, which is true of the API and not true of what we do with it, and
    // the only place to say so is here.
    // ─── PERMISSIONS, ON THEIR OWN ─────────────────────────────────────
    //
    // Split out from the badge settings below, because a permission is a
    // different kind of row from a preference and belongs somewhere a person
    // can go looking for it. "Where do I turn notification access back on" has
    // an answer now that is not "scroll until you find the badges".
    //
    // The gesture service is the other permission this launcher asks for, and
    // it keeps its card at the top of the Gestures section rather than moving
    // here. Deliberately: that card carries an explanation the service
    // genuinely needs, and moving it would make Gestures the one section that
    // cannot say why half of it is inert.
    SettingsGroup(
      key: const ValueKey('app.lightDark'),
      label: context.t('settings.lightAndDark'),
      query: q,
      rows: [
        // ── THE PICTURE IS THE CONTROL ─────────────────────────────
        //
        // Three radio ROWS, which is what this was, describe three appearances
        // in words and show none of them. And the words were the weak part:
        // "Always light" is unambiguous, but what a distro's light palette
        // actually looks like is a per-distro fact this launcher exists to
        // make visible, and every one of them is different.
        //
        // The tiles paint from `spec.paletteLight` and `spec.palette`, so this
        // is the real answer for the distro on screen rather than a generic
        // pale rectangle and a generic dark one.
        // ─── ONLY WHEN THE DISTRO SHIPS A SET ───────────────────────────
        //
        // An empty `accents` is not "no opinion", it is "this distro has one
        // accent", and rendering a one-swatch picker would be a control whose
        // only possible use is to reselect what is already selected. Every
        // theme shipping today is in that case, so this row simply does not
        // exist for them.
        // ─── ONLY WHEN THE DISTRO SHIPS MORE THAN ONE ───────────────────
        //
        // One preset is not a choice, and a chooser with a single card is a
        // control whose only use is to reselect what is already selected. The
        // same rule the accent row below follows.
        if (layouts.length > 1)
          FilterRow(
            const [
              'layout',
              'desktop layout',
              'appearance',
              'preset',
              'windows',
              'macos',
              'touch',
            ],
            PreviewChoice<String>(
              title: context.t('settings.layout'),
              value: preset,
              onSelect: (v) => notifier.edit((p) => applyLayoutPreset(p, v)),
              options: [
                for (final l in layouts)
                  PreviewOption(
                    value: l.id,
                    label: l.name,
                    child: DevicePreview(
                      palette: theme.palette,
                      mode: DevicePreviewMode.desktop,
                      // EACH CARD PAINTS ITS OWN LAYOUT, which is the entire
                      // point: four cards showing the current dock would be
                      // four identical pictures with different captions, and
                      // the captions are the part nobody reads.
                      dock: l.layout.dock,
                      framed: false,
                    ),
                  ),
              ],
            ),
          ),
        if (accents.isNotEmpty)
          FilterRow(const [
            'accent',
            'colour',
            'color',
            'highlight',
            'tint',
          ], _AccentRow(theme: theme, accents: accents)),
        FilterRow(
          const ['light', 'dark', 'theme mode', 'appearance', 'night'],
          PreviewChoice<String>(
            // ── THE NOTE EXPLAINED IT AND THE CONTROL STILL LIED ────────
            //
            // A dark-only distro already got the info row below saying so, and
            // the chooser above it stayed live: you could pick Light, the ring
            // moved, and nothing changed, because both tiles paint from
            // `paletteLight ?? palette` and there is no light palette. An
            // explanation under a control that still accepts the choice is
            // worse than no explanation, because the control is the thing
            // people believe.
            enabled: hasLight,
            value: mode,
            onSelect: (v) => notifier.edit((p) => p.copyWith(themeMode: v)),
            options: [
              PreviewOption(
                value: 'light',
                label: context.t('settings.light'),
                child: DevicePreview(
                  palette: theme.spec.paletteLight ?? theme.spec.palette,
                  mode: DevicePreviewMode.desktop,
                  dock: theme.dock,
                  framed: false,
                ),
              ),
              PreviewOption(
                value: 'dark',
                label: context.t('settings.dark'),
                child: DevicePreview(
                  palette: theme.spec.palette,
                  mode: DevicePreviewMode.desktop,
                  dock: theme.dock,
                  framed: false,
                ),
              ),
              PreviewOption(
                value: 'system',
                label: context.t('settings.system'),
                child: SplitTile(
                  left: DevicePreview(
                    palette: theme.spec.paletteLight ?? theme.spec.palette,
                    mode: DevicePreviewMode.desktop,
                    dock: theme.dock,
                    framed: false,
                  ),
                  right: DevicePreview(
                    palette: theme.spec.palette,
                    mode: DevicePreviewMode.desktop,
                    dock: theme.dock,
                    framed: false,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!hasLight)
          FilterRow(
            const ['light', 'dark'],
            SettingsRow(
              icon: Icons.info_outline,
              title: context.t('settings.distroDarkOnly', {
                'name': theme.spec.name,
              }),
              subtitle: context.t('settings.appliesToBoth'),
              trailing: const SizedBox.shrink(),
            ),
          ),
      ],
    ),

    SettingsGroup(
      key: const ValueKey('app.labels'),
      label: context.t('settings.labels'),
      query: q,
      rows: [
        FilterRow(
          const ['wrap', 'app names', 'labels', 'truncate'],
          SettingsToggleRow(
            icon: Icons.wrap_text,
            title: context.t('settings.wrapLongAppNames'),
            // Reversed default. One line is now the default, because two
            // costs a whole ROW of grid height on every page to
            // accommodate the one app in twenty whose name wraps: on a
            // 412dp phone a paged drawer fits six rows at one line and
            // five at two. The setting stays for the people who would
            // rather read "Secure Folder" than "Secure Fold…".
            value: theme.labelLines > 1,
            onChanged: (v) =>
                notifier.edit((p) => p.copyWith(labelLines: v ? 2 : 1)),
          ),
        ),
        // ─── IN THIS GROUP BECAUSE IT IS LITERALLY ABOUT LABELS ────────
        //
        // The alternative was a Menus group of its own, which would have held
        // exactly one row. This group is already "the words on things", and
        // the row directly above it decides whether app names wrap.
        FilterRow(
          const [
            'menu',
            'menu labels',
            'icons only',
            'compact menu',
            'quick actions',
            'labels',
          ],
          SettingsToggleRow(
            icon: Icons.short_text,
            title: context.t('settings.menuActionLabels'),
            // Off is the denser panel, not a different set of actions: the
            // strip holds three either way. See LauncherPrefs.menuActionLabels
            // for why the count does not move with the words.
            value: theme.menuActionLabels,
            onChanged: (v) =>
                notifier.edit((p) => p.copyWith(menuActionLabels: v)),
          ),
        ),
        FilterRow(
          const ['text size', 'font size', 'labels'],
          SettingsRow(
            icon: Icons.format_size,
            title: context.t('settings.textSize'),
            trailing: ValueLabel('${(theme.textScale * 100).round()}%'),
            onTap: () => showSliderSheet(
              context,
              title: context.t('settings.textSize'),
              value: theme.textScale,
              min: 0.8,
              max: 1.4,
              format: (v) => '${(v * 100).round()}%',
              onCommit: (v) => notifier.edit((p) => p.copyWith(textScale: v)),
            ),
          ),
        ),

        // ── THE TWO FONT ROWS ──────────────────────────────────────────
        //
        // In this group because it is already scoped 'All distros', which is
        // exactly what these are: the family lives in the global bucket, so
        // choosing one holds across every distro the user tries. Putting them
        // under Appearance beside the wallpaper would have implied the
        // opposite.
        //
        // The catalogue is read through a provider rather than awaited here,
        // because a section builder returns widgets synchronously and cannot
        // await anything. While it loads, the trailing label still reads
        // correctly (it comes from prefs, not the catalogue) and the sheet
        // opens with the two platform choices and no list, which is a thin
        // sheet for one frame rather than a blocked tap.
        FilterRow(
          const ['font', 'typeface', 'display font', 'family'],
          SettingsRow(
            icon: Icons.text_fields,
            title: context.t('settings.displayFont'),
            trailing: ValueLabel(_fontShort(theme.prefs.displayFont)),
            onTap: () => showFontSheet(
              context,
              notifier,
              title: context.t('settings.displayFont'),
              mono: false,
              current: theme.prefs.displayFont,
              catalogue: fonts,
            ),
          ),
        ),
        FilterRow(
          const ['font', 'monospace', 'mono', 'terminal', 'typeface'],
          SettingsRow(
            icon: Icons.terminal,
            title: context.t('settings.monospaceFont'),
            trailing: ValueLabel(_fontShort(theme.prefs.monoFont)),
            onTap: () => showFontSheet(
              context,
              notifier,
              title: context.t('settings.monospaceFont'),
              mono: true,
              // Only fixed-advance families. The terminal derives its PTY
              // column count by measuring this face, so a proportional one
              // sends the remote host a width the screen does not have.
              current: theme.prefs.monoFont,
              catalogue: monoFonts,
            ),
          ),
        ),
      ],
    ),

    // ── Light and dark ─────────────────────────────────────────────
    //
    // First in the section because it is the coarsest appearance decision
    // there is, and because it is the one setting here that applies to EVERY
    // distro rather than the one on screen. It writes the same global value
    // the setup wizard's Appearance step does; see GlobalPrefs.themeMode.
    // ─── SURFACES ──────────────────────────────────────────────────
    //
    // The main slider governs EVERYTHING, and the three below it split out one
    // section each from that number.
    //
    // The old reasoning here was that a per-page version would mean a settings
    // page and a sheet over it disagreeing about how solid they are, which
    // reads as a rendering fault. That still holds, and it is why the split
    // stops where it does: only the three PERMANENT chrome surfaces get their
    // own control. Sheets, dialogs and menus are transient and stay on this
    // slider, so nothing that stacks over something else can disagree with it.
    //
    // ─── AND THE THREE LIVE WITH THEIR SECTIONS, NOT HERE ──────────────
    //
    // Dock opacity sits under Layout beside the dock's position, drawer
    // opacity under App drawer, bar opacity under Icons and bar beside the
    // top-bar switch. Someone adjusting the dock is already on the dock's
    // rows; making them come here instead means the one screen that knows
    // what a dock is has nothing to say about how solid it looks. This slider
    // remains the one that governs everything, and each section follows it
    // until moved.
    SettingsGroup(
      key: const ValueKey('app.surfaces'),
      label: context.t('settings.surfaces'),
      query: q,
      rows: [
        FilterRow(
          const ['opacity', 'transparency', 'surface', 'glass', 'wallpaper'],
          OpacityRow(
            value: theme.surfaceOpacity,
            // ─── THE MAIN SLIDER FOLLOWS THE DISTRO ───────────────────
            //
            // Every other Follow on this screen means "rejoin the main
            // slider". This one is the bottom of the chain, so it means
            // "back to what this distro ships", and it is the only row
            // where that sentence is available.
            //
            // Without it, splitting the main slider once pinned an opacity
            // across every distro forever: Garuda's glass and Zorin's solid
            // drawer would both be overwritten by one drag on Ubuntu. That is
            // the same failure `dockSide` documents two files away, and it
            // has the same fix.
            following: theme.prefs.surfaceOpacity == null,
            onChanged: (v) =>
                notifier.edit((p) => p.copyWith(surfaceOpacity: v)),
            onFollow: () =>
                notifier.edit((p) => p.clearing(surfaceOpacity: true)),
          ),
        ),
      ],
    ),

    // ─── PANELS ────────────────────────────────────────────────────────
    //
    // Directly under the main opacity slider, because the first row here is
    // the same material question one level down: that slider governs pages,
    // these govern the things that float over them.
    //
    // The PREVIEW is the reason this group is worth having rather than four
    // loose rows. Blur, tint and corner radius are the three settings in the
    // app whose effect is impossible to describe in a subtitle and obvious the
    // instant you see it, and the surface they change is one that only appears
    // when you are no longer looking at this screen.
    SettingsGroup(
      key: const ValueKey('app.panels'),
      label: context.t('settings.panels'),
      query: q,
      rows: [
        FilterRow(const [
          'panel',
          'sheet',
          'dialog',
          'menu',
          'preview',
          'glass',
        ], PanelPreview(theme: theme)),
        FilterRow(
          const ['panel', 'sheet', 'opacity', 'transparency', 'glass'],
          OpacityRow(
            label: context.t('settings.panels.opacity'),
            value: theme.panelOpacity,
            following: theme.prefs.panelOpacity == null,
            onChanged: (v) => notifier.edit((p) => p.copyWith(panelOpacity: v)),
            onFollow: () =>
                notifier.edit((p) => p.clearing(panelOpacity: true)),
          ),
        ),
        FilterRow(
          const ['blur', 'panel', 'glass', 'frosted', 'performance', 'lag'],
          PanelSlider(
            icon: Icons.blur_on,
            label: context.t('settings.panels.blur'),
            // The honest reason this is exposed, said plainly. Someone whose
            // launcher stutters is not going to guess that the frosted glass
            // is what costs them the frames.
            value: theme.panelBlur,
            min: 0,
            max: 24,
            divisions: 12,
            format: (v) => v <= 0
                ? context.t('settings.panels.blurOff')
                : v.round().toString(),
            following: theme.prefs.panelBlur == null,
            onChanged: (v) => notifier.edit((p) => p.copyWith(panelBlur: v)),
            onFollow: () => notifier.edit((p) => p.clearing(panelBlur: true)),
          ),
        ),
        FilterRow(
          const ['tint', 'colour', 'color', 'panel', 'distro'],
          PanelSlider(
            icon: Icons.palette_outlined,
            label: context.t('settings.panels.tint'),
            value: theme.panelTint,
            min: 0,
            max: 1,
            divisions: 10,
            format: (v) => '${(v * 100).round()}%',
            following: theme.prefs.panelTint == null,
            onChanged: (v) => notifier.edit((p) => p.copyWith(panelTint: v)),
            onFollow: () => notifier.edit((p) => p.clearing(panelTint: true)),
          ),
        ),
        FilterRow(
          const ['corner', 'radius', 'rounded', 'panel', 'shape'],
          PanelSlider(
            icon: Icons.rounded_corner_outlined,
            label: context.t('settings.panels.corners'),
            value: theme.panelRadius,
            min: 0,
            max: 28,
            divisions: 14,
            format: (v) => '${v.round()}',
            following: theme.prefs.panelRadius == null,
            onChanged: (v) => notifier.edit((p) => p.copyWith(panelRadius: v)),
            onFollow: () => notifier.edit((p) => p.clearing(panelRadius: true)),
          ),
        ),
      ],
    ),

    // ── Share your rice ────────────────────────────────────────────
    SettingsGroup(
      key: const ValueKey('app.rice'),
      label: '',
      query: q,
      rows: [
        FilterRow(
          const [
            'rice',
            'share',
            'export',
            'import',
            'setup',
            'unixporn',
            'code',
          ],
          SettingsRow(
            icon: Icons.ios_share,
            title: context.t('rice.title'),
            trailing: const Chevron(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => RiceScreen(theme: theme)),
            ),
          ),
        ),
      ],
    ),
  ];

  // A section page shows Text and Surfaces as one row each; the groups
  // they stand for open one level down. Search and the legacy page keep
  // every group in place.
  final look = SettingsLookScope.of(context);
  if (look == null || q.isNotEmpty) return groups;

  Widget drill({
    required String title,
    required String? value,
    required IconData icon,
    required List<String> terms,
    required Set<String> keys,
  }) =>
      SettingsGroup(
        key: ValueKey('app.drill.${keys.first}'),
        label: '',
        rows: [
          FilterRow(
            terms,
            SettingsRow(
              icon: icon,
              title: title,
              subtitle: value,
              keepSubtitle: true,
              trailing: const Chevron(),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsSubPage(
                    title: title,
                    look: look,
                    builder: (context, ref, theme) => [
                      for (final w in appearanceSection(
                        context,
                        ref,
                        theme,
                        workspaces,
                        '',
                      ))
                        if (w.key is ValueKey<String> &&
                            keys.contains((w.key! as ValueKey<String>).value))
                          w,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  String? keyOf(Widget w) =>
      w.key is ValueKey<String> ? (w.key! as ValueKey<String>).value : null;

  // GNOME's order: style first, then what fills the desktop, then the
  // finer controls, then startup. Anything not listed goes last.
  const order = [
    'app.preview',
    'app.lightDark',
    'app.personalize',
    'app.labels',
    'app.surfaces',
    'app.panels',
    'app.boot',
    'app.rice',
  ];
  int rank(Widget w) {
    final i = order.indexOf(keyOf(w) ?? '');
    return i < 0 ? order.length : i;
  }

  final ordered = [...groups]..sort((a, b) => rank(a).compareTo(rank(b)));

  return [
    for (final w in ordered)
      switch (keyOf(w)) {
        'app.labels' => drill(
            title: context.t('settings.text'),
            value: '${_fontShort(theme.prefs.displayFont)}, '
                '${(theme.textScale * 100).round()}%',
            icon: Icons.text_fields,
            terms: const ['text', 'font', 'labels', 'size'],
            keys: const {'app.labels'},
          ),
        'app.surfaces' => drill(
            title: context.t('settings.surfaces'),
            value: '${(theme.surfaceOpacity * 100).round()}%',
            icon: Icons.opacity,
            terms: const ['surfaces', 'panels', 'opacity', 'blur'],
            keys: const {'app.surfaces', 'app.panels'},
          ),
        'app.panels' => const SizedBox.shrink(),
        _ => w,
      },
  ];
}

/// The accent swatches, as one settings row.
///
/// ─── A ROW OF SWATCHES, NOT A SHEET ─────────────────────────────────────────
///
/// Six colours fit across a phone at 44dp with room to spare, and the whole
/// value of an accent picker is seeing the answers next to each other against
/// this distro's own background. A row that says "Blue" with a chevron, opening
/// a screen that shows six circles, is two taps and a page transition to reach
/// something that fits on the row it replaced.
///
/// ─── AND THE SELECTED ONE IS RINGED, NOT TICKED ─────────────────────────────
///
/// A checkmark inside a swatch has to be drawn in something, and whatever that
/// something is will be invisible against at least one of the six. A ring
/// outside the circle is always legible because it sits on the row's own
/// surface rather than on the colour being chosen.
class _AccentRow extends ConsumerWidget {
  const _AccentRow({required this.theme, required this.accents});

  final EffectiveTheme theme;
  final List<ThemeAccent> accents;

  /// Clears the 44dp minimum touch target. Six fit on one line at 360dp;
  /// more wrap.
  static const _swatch = 44.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(prefsProvider(theme.spec.id).notifier);
    final chosen = theme.accentChoice;
    final onDark = theme.palette.onDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t('settings.accent'),
            style: TextStyle(
              fontFamily: theme.typography.display,
              fontSize: 15 * theme.textScale,
              color: onDark,
            ),
          ),
          const SizedBox(height: 12),
          // Wrap, not Row: a distro may author more accents than fit across a
          // 360dp phone, and they flow onto a second line instead of
          // overflowing off the edge.
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final a in accents) ...[
                Semantics(
                  button: true,
                  selected: a.id == chosen,
                  label: a.name,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      // Tapping the SELECTED one clears back to the distro's
                      // own accent. Otherwise a user who tries the six and
                      // wants the original back has no way to say so short of
                      // resetting the whole theme, and one of the six only
                      // happens to be the default on some distros.
                      notifier.edit(
                        (p) => a.id == chosen
                            ? p.clearing(accentId: true)
                            : p.copyWith(accentId: a.id),
                      );
                    },
                    child: Container(
                      width: _swatch,
                      height: _swatch,
                      decoration: BoxDecoration(
                        color: a.value,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: a.id == chosen
                              ? onDark
                              : onDark.withValues(alpha: 0.18),
                          width: a.id == chosen ? 2.5 : 0.5,
                        ),
                      ),
                      child: a.id == wallpaperAccentId
                          ? WallpaperAccentMark(colour: a.value)
                          : null,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The GRUB boot menu switch, its timeout, a way to see it now, and Share
/// your rice. FilterRows, not Widgets: the group filters them by search terms.
List<FilterRow> _grubRows(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
) {
  final grub = ref.watch(grubPrefsProvider).asData?.value ?? const GrubPrefs();
  final notifier = ref.read(grubPrefsProvider.notifier);
  const terms = ['grub', 'boot menu', 'dual boot', 'distro picker', 'startup'];

  String label(int s) => s == 0
      ? context.t('grub.waitForTap')
      : context.t('grub.seconds', {'n': '$s'});

  return [
    FilterRow(
      terms,
      SettingsToggleRow(
        icon: Icons.list_alt_outlined,
        title: context.t('grub.settingTitle'),
        value: grub.enabled,
        onChanged: (v) => notifier.set(grub.copyWith(enabled: v)),
      ),
    ),
    if (grub.enabled)
      FilterRow(
        terms,
        SettingsRow(
          icon: Icons.timer_outlined,
          title: context.t('grub.timeout'),
          trailing: Text(
            label(grub.timeoutSec),
            style: TextStyle(color: SettingsSkin.of(context).mut),
          ),
          // Cycles 3, 5, 10, wait: four values do not earn a sheet.
          onTap: () {
            const t = GrubPrefs.timeouts;
            final next = t[(t.indexOf(grub.timeoutSec) + 1) % t.length];
            notifier.set(grub.copyWith(timeoutSec: next));
          },
        ),
      ),
    FilterRow(
      terms,
      SettingsRow(
        icon: Icons.restart_alt,
        title: context.t('grub.openNow'),
        trailing: const Chevron(),
        onTap: () async {
          final choice = await showGrubMenu(
            context,
            currentId: theme.spec.id,
            currentName: theme.spec.name,
          );
          // Nothing chosen from Settings means stay here, not reboot.
          if (choice == null || !context.mounted) return;
          await applyGrubChoice(context, ref, theme, choice);
        },
      ),
    ),
  ];
}
