/// The Studio styles page: every style drawn with this phone's own apps, one
/// tap to try, one to wear.
///
/// Trying is free for every style; wearing a paid one needs `icons_studio`
/// or the All distros bundle. The strip at the top is the try-on: the
/// person's own apps in whichever style is selected.
library;


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../design/branded_message.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import 'studio_styles.dart';

class IconStylesPage extends ConsumerStatefulWidget {
  const IconStylesPage({super.key});

  @override
  ConsumerState<IconStylesPage> createState() => _IconStylesPageState();
}

class _IconStylesPageState extends ConsumerState<IconStylesPage> {
  /// The style being looked at. Null until a tile is tapped, which shows the
  /// one being worn, else the first.
  String? _picked;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) return const ThemedScaffold(body: SizedBox.shrink());

    final d = ChromeScope.of(context);
    final c = d.colors;
    final worn = theme.prefs.iconStudioStyle;
    final selected = studioStyleById(_picked ?? worn) ?? studioStyles.first;
    final unlocked = ref.watch(studioUnlockedProvider);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return ThemedScaffold(
      body: Column(
        children: [
          // Pinned: the try-on stays in view whichever tile is tapped, so
          // every style can be judged on the person's own apps.
          SizedBox(height: MediaQuery.viewPaddingOf(context).top),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_back, color: c.text),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.t('icons.studio.title'),
                style: d.text.display,
              ),
            ),
          ),
          _TryOn(styleId: selected.id, dpr: dpr),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  sliver: SliverGrid.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.8,
                    children: [
                      for (final s in studioStyles)
                        _Tile(
                          style: s,
                          dpr: dpr,
                          selected: s.id == selected.id,
                          worn: s.id == worn,
                          locked: !s.free && !unlocked,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _picked = s.id);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _ActionBar(
            busy: _busy,
            worn: selected.id == worn,
            canWear: selected.free || unlocked,
            price: ref.watch(studioPriceProvider),
            onApply: () => _run(() async {
              await StudioActions(ref, theme).apply(selected);
            }),
            onRemove: () => _run(() => StudioActions(ref, theme).remove()),
            onBuy: () => _run(() async {
              final actions = StudioActions(ref, theme);
              if (await actions.buy()) {
                // Play has said yes; the entitlement stream may land a frame
                // later, so the paid check is skipped by applying directly.
                await actions.applyOwned(selected);
              }
            }),
          ),
        ],
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) context.showMessage(context.t('icons.studio.failed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Five of this phone's apps in the selected style, large: the try-on.
class _TryOn extends ConsumerWidget {
  const _TryOn({required this.styleId, required this.dpr});

  final String styleId;
  final double dpr;

  static const _size = 54.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final icons = ref
            .watch(studioPreviewProvider(
                (styleId: styleId, sizePx: (_size * dpr).round(), count: 5)))
            .value ??
        const <Uint8List?>[];
    return Container(
      height: 128,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.accent, Color.lerp(c.accent, Colors.black, 0.65)!],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < 5; i++)
            SizedBox.square(
              dimension: _size,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: i < icons.length && icons[i] != null
                    ? Image.memory(
                        icons[i]!,
                        key: ValueKey('$styleId$i'),
                        gaplessPlayback: true,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends ConsumerWidget {
  const _Tile({
    required this.style,
    required this.dpr,
    required this.selected,
    required this.worn,
    required this.locked,
    required this.onTap,
  });

  final StudioStyle style;
  final double dpr;
  final bool selected;
  final bool worn;
  final bool locked;
  final VoidCallback onTap;

  /// Three icons per tile, so a style is judged across apps, not on one.
  static const _size = 30.0;
  static const _count = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final icons = ref
            .watch(studioPreviewProvider(
                (styleId: style.id, sizePx: (_size * dpr).round(), count: _count)))
            .value ??
        const <Uint8List?>[];

    return Semantics(
      button: true,
      selected: selected,
      label: context.t(style.nameKey),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? c.accent : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
            child: Column(
              children: [
                // Sized from the tile's width, so three icons fit a narrow
                // phone's tile without overflowing, capped at [_size].
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      const gap = 4.0;
                      // Bounded by height too: a style name that wraps to
                      // three lines in a long language takes room from here.
                      final side = ((box.maxWidth - gap * (_count - 1)) / _count)
                          .clamp(0.0, _size)
                          .clamp(0.0, box.maxHeight);
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _count; i++) ...[
                            if (i > 0) const SizedBox(width: gap),
                            SizedBox.square(
                              dimension: side,
                              child: i < icons.length && icons[i] != null
                                  ? Image.memory(
                                      icons[i]!,
                                      gaplessPlayback: true,
                                    )
                                  : null,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.t(style.nameKey),
                  textAlign: TextAlign.center,
                  // No line cap and no ellipsis: long languages wrap, and the
                  // icons above give up the height they need.
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 3),
                if (worn)
                  Icon(Icons.check_circle, size: 14, color: c.accent)
                else if (locked)
                  Icon(Icons.lock_outline, size: 14, color: c.textMuted)
                else
                  Text(
                    context.t('icons.studio.free'),
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The one action for the selected style: wear it, buy it, or take it off.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.busy,
    required this.worn,
    required this.canWear,
    required this.price,
    required this.onApply,
    required this.onRemove,
    required this.onBuy,
  });

  final bool busy;
  final bool worn;
  final bool canWear;
  final String? price;
  final VoidCallback onApply;
  final VoidCallback onRemove;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final label = worn
        ? context.t('icons.studio.remove')
        : canWear
            ? context.t('themes.apply')
            : price == null
                ? context.t('icons.studio.unlock')
                : context.t('icons.studio.unlockFor', {'price': price!});
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: ThemedButton(
        label: label,
        expand: true,
        kind: worn ? ThemedButtonKind.secondary : ThemedButtonKind.primary,
        onPressed: busy
            ? null
            : worn
                ? onRemove
                : canWear
                    ? onApply
                    : onBuy,
      ),
    );
  }
}
