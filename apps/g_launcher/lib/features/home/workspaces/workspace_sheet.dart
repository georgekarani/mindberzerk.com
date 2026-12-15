import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../../core/single_flight_picker.dart';
import '../../../data/prefs/wallpaper_collections.dart';
import '../../../design/branded_message.dart';
import '../../../design/components/components.dart';
import '../../../engine/effective_theme.dart';
import '../../desklets/desklet_picker.dart';
import '../../desklets/layout_lock.dart';
import '../../settings/wallpaper_screen.dart' show wallpaperImageFor;
import 'workspace_controller.dart';
import 'workspace_looks.dart';

/// Opens the sheet that customizes one workspace: its name, its own
/// wallpaper, its widgets, and removing it.
///
/// Reached by holding a card in the overview, the overview card's tune
/// button, and the desktop menu's Wallpaper › This workspace and Name
/// workspace. One sheet for all of them, so the four doors never disagree.
Future<void> showWorkspaceSheet(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
  int page, {
  bool focusName = false,
}) {
  // Built from the theme: the overview and the desktop menu that open this do
  // not all sit under a ChromeScope.
  final chrome = ChromeData.fromPalette(
    theme.palette,
    typography: theme.typography,
    textScale: theme.textScale,
    family: theme.chromeFamily,
    opacity: theme.surfaceOpacity,
    panelBlur: theme.panelBlur,
    panelTint: theme.panelTint,
    panelRadius: theme.panelRadius,
  );

  return ThemedSheet.show<void>(
    context,
    isScrollControlled: true,
    chrome: chrome,
    builder: (_) => _WorkspaceSheet(
      fallback: theme,
      page: page,
      focusName: focusName,
    ),
  );
}

class _WorkspaceSheet extends ConsumerStatefulWidget {
  const _WorkspaceSheet({
    required this.fallback,
    required this.page,
    required this.focusName,
  });

  /// The theme at the moment the sheet opened, used until the live one loads.
  final EffectiveTheme fallback;
  final int page;
  final bool focusName;

  @override
  ConsumerState<_WorkspaceSheet> createState() => _WorkspaceSheetState();
}

class _WorkspaceSheetState extends ConsumerState<_WorkspaceSheet> {
  late final TextEditingController _name;
  final _focus = FocusNode();

  /// Two-step remove for a workspace with something on it, as the overview
  /// card's trash button does.
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: workspaceNameFor(widget.fallback, widget.page) ?? '',
    );
    if (widget.focusName) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  EffectiveTheme get _theme =>
      ref.read(effectiveThemeProvider).value ?? widget.fallback;

  Future<void> _saveName() async {
    final next = _name.text.trim();
    if (next == (workspaceNameFor(_theme, widget.page) ?? '')) return;
    await setWorkspaceName(ref, _theme, widget.page, next);
  }

  Future<void> _pick(String? source) async {
    HapticFeedback.selectionClick();
    await setWorkspaceWallpaper(ref, _theme, widget.page, source);
  }

  Future<void> _addPhoto() async {
    final picked = await SingleFlightPicker.pickImage();
    if (picked == null) return;
    // Copied into the launcher's own folder, as the wallpaper screen does: the
    // picker's path lives in a cache the system clears.
    final copy = await copyWallpaperInto(await ownWallpapersDir(), picked.path);
    if (!mounted) return;
    if (copy == null) {
      context.showMessage(context.t('settings.couldNotAddThat'));
      return;
    }
    await _pick(copy);
  }

  /// Opens the widget picker over the sheet; closing it lands back here
  /// with the count updated.
  Future<void> _widgets() async {
    await _saveName();
    if (!mounted) return;
    await showDeskletPicker(context, ref, _theme, page: widget.page);
  }

  Future<void> _remove() async {
    if (layoutLockRefuses(context)) return;
    final workspaces = ref.read(workspaceCountProvider.notifier);
    if (!workspaces.isEmpty(widget.page) && !_armed) {
      HapticFeedback.selectionClick();
      setState(() => _armed = true);
      return;
    }
    HapticFeedback.mediumImpact();
    final navigator = Navigator.of(context);
    await workspaces.removePage(widget.page);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(effectiveThemeProvider).value ?? widget.fallback;
    final d = ChromeScope.of(context);
    final c = d.colors;
    final count = ref.watch(workspaceCountProvider);
    final own = workspaceWallpaperFor(theme, widget.page);
    final widgets =
        theme.prefs.desklets.where((x) => x.page == widget.page).length;
    final canRemove = widget.page != 0 && count > WorkspaceCount.min;

    return PopScope(
      // Typing a name and then dismissing the sheet still keeps the name.
      onPopInvokedWithResult: (_, __) => _saveName(),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: 20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${widget.page + 1}',
                    style: d.text.title.copyWith(color: c.onAccent),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TextField(
                    controller: _name,
                    focusNode: _focus,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 24,
                    style: TextStyle(color: c.text, fontSize: 19),
                    cursorColor: c.accent,
                    onSubmitted: (_) => _saveName(),
                    onTapOutside: (_) {
                      _focus.unfocus();
                      _saveName();
                    },
                    decoration: InputDecoration(
                      counterText: '',
                      labelText: context.t('home.workspaceName'),
                      labelStyle: TextStyle(color: c.textMuted),
                      hintText: context.t(
                        'home.workspaceN',
                        {'n': '${widget.page + 1}'},
                      ),
                      hintStyle: TextStyle(color: c.textFaint),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: c.line),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: c.accent),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              context.t('home.workspaceWallpaper'),
              style: d.text.label.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 10),
            _WallpaperStrip(
              theme: theme,
              selected: own,
              onPick: _pick,
              onAddPhoto: _addPhoto,
            ),
            const SizedBox(height: 14),
            ThemedListRow(
              icon: Icons.widgets_outlined,
              title: context.t('home.widgets'),
              trailing: widgets == 0
                  ? null
                  : Text(
                      '$widgets',
                      style: d.text.body.copyWith(color: c.textMuted),
                    ),
              onTap: _widgets,
            ),
            if (canRemove)
              ThemedListRow(
                icon: Icons.delete_outline,
                title: _armed
                    ? context.t('home.deleteWorkspaceConfirm')
                    : context.t('home.deleteWorkspace'),
                danger: true,
                onTap: _remove,
              ),
          ],
        ),
      ),
    );
  }
}

/// The wallpaper choices: Same as the others, this distro's set, the person's
/// own wallpapers for this distro, and a tile to add a photo.
///
/// A horizontal strip rather than a grid: a distro with many presets scrolls
/// instead of growing the sheet past the screen.
class _WallpaperStrip extends StatelessWidget {
  const _WallpaperStrip({
    required this.theme,
    required this.selected,
    required this.onPick,
    required this.onAddPhoto,
  });

  final EffectiveTheme theme;
  final String? selected;
  final ValueChanged<String?> onPick;
  final VoidCallback onAddPhoto;

  static const _tileWidth = 72.0;
  static const _tileHeight = 128.0;

  /// The sources offered, in the order the wallpaper screen shows them. Remote
  /// sources are skipped: a tile that cannot draw would be an empty box.
  List<String> _sources() {
    final spec = theme.spec;
    final presets = !theme.dark && spec.wallpapersLight.isNotEmpty
        ? spec.wallpapersLight
        : spec.wallpapers;
    final seen = <String>{};
    return [
      for (final w in [...presets, ...theme.prefs.wallpapers])
        if (!theme.prefs.wallpapersHidden.contains(w) &&
            wallpaperImageFor(theme, w) != null &&
            seen.add(w))
          w,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final offered = _sources();
    // A photo added from this sheet is not in the distro's list; keep it
    // visible, and ringed, while it is the workspace's wallpaper.
    final current = selected;
    final sources = [
      if (current != null &&
          !offered.contains(current) &&
          wallpaperImageFor(theme, current) != null)
        current,
      ...offered,
    ];

    Widget frame({
      required bool on,
      required String label,
      required VoidCallback onTap,
      required Widget child,
    }) {
      return Semantics(
        button: true,
        selected: on,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: _tileWidth,
            height: _tileHeight,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: on ? c.accent : c.line,
                width: on ? 3 : 1,
              ),
            ),
            child: child,
          ),
        ),
      );
    }

    Widget glyphTile(IconData icon, String label) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: c.textMuted),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: d.text.caption.copyWith(color: c.textMuted),
              ),
            ),
          ],
        );

    return SizedBox(
      height: _tileHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          frame(
            on: selected == null,
            label: context.t('home.wallpaperSame'),
            onTap: () => onPick(null),
            child: glyphTile(
              Icons.filter_none_rounded,
              context.t('home.wallpaperSame'),
            ),
          ),
          for (final source in sources) ...[
            const SizedBox(width: 8),
            frame(
              on: selected == source,
              label: context.t('settings.wallpaper'),
              onTap: () => onPick(source),
              child: Image(
                image: ResizeImage.resizeIfNeeded(
                  (_tileWidth * dpr).round(),
                  null,
                  wallpaperImageFor(theme, source)!,
                ),
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            ),
          ],
          const SizedBox(width: 8),
          frame(
            on: false,
            label: context.t('home.wallpaperPhotos'),
            onTap: onAddPhoto,
            child: glyphTile(
              Icons.add_photo_alternate_outlined,
              context.t('home.wallpaperPhotos'),
            ),
          ),
        ],
      ),
    );
  }
}
