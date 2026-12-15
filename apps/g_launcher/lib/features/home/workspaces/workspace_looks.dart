import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs/launcher_prefs.dart';
import '../../../data/prefs/prefs_repository.dart';
import '../../../engine/effective_theme.dart';
import '../../../shells/safe_page.dart';
import '../../settings/wallpaper_screen.dart' show wallpaperImageFor;
import 'workspace_controller.dart';

/// Each workspace's own name and wallpaper: reading, writing and drawing.
///
/// Stored per distro in `LauncherPrefs.workspaceLooks`, beside the desklets
/// and home items that already belong to a page, and remapped with them by
/// [WorkspaceCount] when pages move.

/// The look stored for [page], or null when the workspace has none.
WorkspaceLook? workspaceLookFor(EffectiveTheme theme, int page) {
  for (final l in theme.prefs.workspaceLooks) {
    if (l.page == page) return l;
  }
  return null;
}

/// The name the person gave [page], or null to show its number.
String? workspaceNameFor(EffectiveTheme theme, int page) {
  final name = workspaceLookFor(theme, page)?.name?.trim();
  return name == null || name.isEmpty ? null : name;
}

/// The wallpaper source chosen for [page] alone, or null when it shares
/// Android's wallpaper with the other workspaces.
String? workspaceWallpaperFor(EffectiveTheme theme, int page) {
  final source = workspaceLookFor(theme, page)?.wallpaper;
  return source == null || source.isEmpty ? null : source;
}

/// The same, as something drawable. Null for a shared wallpaper, and for an
/// own one whose file is gone, so a swept pack falls back to Android's
/// wallpaper rather than painting a hole.
ImageProvider? workspaceWallpaperImage(EffectiveTheme theme, int page) =>
    wallpaperImageFor(theme, workspaceWallpaperFor(theme, page));

/// Whether any workspace has a wallpaper of its own.
bool anyWorkspaceWallpaper(EffectiveTheme theme) =>
    theme.prefs.workspaceLooks.any((l) => (l.wallpaper ?? '').isNotEmpty);

/// Returns [looks] with [page]'s entry replaced by [next]. An empty look is
/// dropped, so the list only ever holds workspaces someone actually changed.
List<WorkspaceLook> _put(
  List<WorkspaceLook> looks,
  int page,
  WorkspaceLook next,
) =>
    [
      for (final l in looks)
        if (l.page != page) l,
      if (!next.isEmpty) next,
    ]..sort((a, b) => a.page.compareTo(b.page));

/// Names [page]. Blank or null clears the name.
Future<void> setWorkspaceName(
  WidgetRef ref,
  EffectiveTheme theme,
  int page,
  String? name,
) {
  final trimmed = name?.trim();
  return ref.read(prefsProvider(theme.spec.id).notifier).edit((p) {
    final old = _lookIn(p, page);
    return p.copyWith(
      workspaceLooks: _put(
        p.workspaceLooks,
        page,
        WorkspaceLook(
          page: page,
          name: trimmed == null || trimmed.isEmpty ? null : trimmed,
          wallpaper: old?.wallpaper,
        ),
      ),
    );
  });
}

/// Gives [page] its own wallpaper. Null returns it to the shared one.
Future<void> setWorkspaceWallpaper(
  WidgetRef ref,
  EffectiveTheme theme,
  int page,
  String? source,
) {
  return ref.read(prefsProvider(theme.spec.id).notifier).edit((p) {
    final old = _lookIn(p, page);
    return p.copyWith(
      workspaceLooks: _put(
        p.workspaceLooks,
        page,
        WorkspaceLook(page: page, name: old?.name, wallpaper: source),
      ),
    );
  });
}

/// Returns every workspace to the shared wallpaper, keeping their names.
///
/// Called after the person picks a wallpaper for "All workspaces", which
/// would otherwise change nothing visible on a workspace with its own.
///
/// Takes the prefs notifier rather than a ref: the caller is the desktop menu,
/// whose own widget is gone by the time the wallpaper screen closes.
Future<void> clearWorkspaceWallpapers(PrefsNotifier prefs) {
  return prefs.edit(
        (p) => p.copyWith(
          workspaceLooks: [
            for (final l in p.workspaceLooks)
              if ((l.name ?? '').trim().isNotEmpty)
                WorkspaceLook(page: l.page, name: l.name),
          ],
        ),
      );
}

WorkspaceLook? _lookIn(LauncherPrefs p, int page) {
  for (final l in p.workspaceLooks) {
    if (l.page == page) return l;
  }
  return null;
}

/// Where the desktop pager is right now, as a fractional page.
///
/// Written by [WorkspacePageReporter] inside each shell, read by
/// [WorkspaceWallpaper] at the home screen. The two are split because the
/// pager lives inside the shell, below its top bar and side panels, while the
/// wallpaper has to cover the whole screen, panels and status row included.
/// Null until a pager has reported.
final workspacePagePosition = ValueNotifier<double?>(null);

/// Reports a shell's workspace pager position to [workspacePagePosition].
///
/// Paints nothing and claims no gesture. Mounted beside the PageView it
/// watches, in every shell that pages workspaces.
class WorkspacePageReporter extends StatefulWidget {
  const WorkspacePageReporter({super.key, required this.controller});

  final PageController controller;

  @override
  State<WorkspacePageReporter> createState() => _WorkspacePageReporterState();
}

class _WorkspacePageReporterState extends State<WorkspacePageReporter> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_report);
    // The first value arrives once the PageView has attached.
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  @override
  void didUpdateWidget(WorkspacePageReporter old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_report);
      widget.controller.addListener(_report);
      _report();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_report);
    super.dispose();
  }

  void _report() {
    if (!mounted) return;
    final page = widget.controller.pageOrNull;
    if (page != null) workspacePagePosition.value = page;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Draws each workspace's own wallpaper behind the whole home screen,
/// cross-faded with the pager.
///
/// ─── WHY FLUTTER DRAWS IT, NOT ANDROID ─────────────────────────────────────
///
/// Android's wallpaper is one global image, drawn by WindowManager beneath this
/// transparent window. Swapping it on every page turn would mean re-encoding
/// and writing the wallpaper file each swipe: slow, a visible flash, and work
/// the battery pays for. So a workspace's own wallpaper is painted here, over
/// Android's, and only on workspaces that have one. Workspaces without one
/// paint nothing and Android's wallpaper shows through as before.
///
/// Mounted once, under the shell in `home_screen`, so it reaches behind the
/// status row and every panel. Static images only, decoded once at screen
/// width, so an idle desktop costs no frames: it rebuilds only while the pager
/// moves.
class WorkspaceWallpaper extends ConsumerWidget {
  const WorkspaceWallpaper({super.key, required this.theme});

  final EffectiveTheme theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing to draw: build nothing, listen to nothing.
    if (!anyWorkspaceWallpaper(theme)) return const SizedBox.shrink();

    final active = ref.watch(activeWorkspaceProvider);
    // Desktop workspaces only: the apps page past them has no wallpaper.
    final count = ref.watch(workspaceCountProvider);
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeWidth = (size.width * dpr).round();

    ImageProvider? imageAt(int page) {
      if (page < 0 || page >= count) return null;
      final image = workspaceWallpaperImage(theme, page);
      if (image == null) return null;
      // Bounds memory to one screen-wide bitmap per workspace with its own.
      return ResizeImage.resizeIfNeeded(decodeWidth, null, image);
    }

    return IgnorePointer(
      child: ValueListenableBuilder<double?>(
        valueListenable: workspacePagePosition,
        builder: (context, reported, _) {
          final position = reported ?? active.toDouble();
          final from = position.floor();
          final t = position - from;
          final a = imageAt(from);
          final b = t > 0 ? imageAt(from + 1) : null;

          // Opacities that never dip to Android's wallpaper between two own
          // wallpapers: the outgoing one stays solid while the incoming one
          // fades in on top. Against a shared workspace, the own one simply
          // fades, revealing Android's wallpaper underneath.
          final aOpacity = b != null ? 1.0 : 1.0 - t;
          final bOpacity = t;

          return Stack(
            fit: StackFit.expand,
            children: [
              if (a != null && aOpacity > 0)
                _Layer(key: ValueKey(from), image: a, opacity: aOpacity),
              if (b != null && bOpacity > 0)
                _Layer(key: ValueKey(from + 1), image: b, opacity: bOpacity),
            ],
          );
        },
      ),
    );
  }
}

class _Layer extends StatelessWidget {
  const _Layer({super.key, required this.image, required this.opacity});

  final ImageProvider image;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final picture = Image(
      image: image,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    return opacity >= 1 ? picture : Opacity(opacity: opacity, child: picture);
  }
}
