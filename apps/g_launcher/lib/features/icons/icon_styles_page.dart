/// The Studio styles page: every style drawn with this phone's own apps, one
/// tap to try, one to wear.
///
/// Trying is free for every style; wearing a paid one needs `icons_studio`
/// or the All distros bundle. The strip at the top is the try-on: the
/// person's own apps in whichever style is selected.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../design/branded_message.dart';
import '../../design/components/components.dart';
import '../../data/billing/trials.dart';
import '../../engine/effective_theme.dart';
import '../../platform/pack_api.g.dart' show PackInfo;
import '../themes/theme_catalog.dart' show CardStatus;
import 'icon_family_page.dart';
import 'icon_pack_actions.dart';
import 'icon_store_model.dart';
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

  /// The style to put on once Play confirms the purchase. Set when the buy
  /// sheet opens; applied only when ownership actually arrives, so closing
  /// the sheet or a failed payment never wears a paid style.
  String? _afterPurchase;

  @override
  void initState() {
    super.initState();
    // The server's latest word on this phone's trial, every time the page
    // opens: the switch in the panel may have changed since the last visit.
    unawaited(ref.read(trialProvider.notifier).refresh());
    unawaited(ref.read(studioDropsProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) return const ThemedScaffold(body: SizedBox.shrink());

    final d = ChromeScope.of(context);
    final c = d.colors;
    final worn = theme.prefs.iconStudioStyle;
    final styles = ref.watch(studioStylesProvider);
    final selected = studioStyleIn(styles, _picked ?? worn) ?? styles.first;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final unlocked = ref.watch(studioUnlockedProvider);
    final trial = ref.watch(trialProvider);
    ref.listen<bool>(studioUnlockedProvider, (was, now) {
      final id = _afterPurchase;
      if (now && was != true && id != null) {
        _afterPurchase = null;
        final style = studioStyleIn(ref.read(studioStylesProvider), id);
        if (style != null) unawaited(StudioActions(ref, theme).apply(style));
      }
    });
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
          _PackChips(theme: theme),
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
                      for (final s in styles)
                        _Tile(
                          style: s,
                          dpr: dpr,
                          isNew: s.isNewOn(today),
                          selected: s.id == selected.id,
                          worn: s.id == worn,
                          locked: !s.free && !unlocked && !trial.wearing(s.id),
                          onTrial: !s.free && !unlocked && trial.wearing(s.id),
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
            canWear: selected.free || unlocked || trial.wearing(selected.id),
            onTrial: !selected.free && !unlocked && trial.wearing(selected.id),
            trial: selected.free || unlocked ? null : trial,
            trialItem: studioTrialItem(selected.id),
            price: ref.watch(studioPriceProvider),
            onTry: () => _run(() async {
              final error = await ref
                  .read(trialProvider.notifier)
                  .startStudio(selected.id);
              if (error == null) {
                await StudioActions(ref, theme).applyOwned(selected);
              } else if (mounted) {
                // `this.context`: the build's `context` parameter shadows the
                // State's, and only the State's is covered by `mounted`.
                this.context.showMessage(
                    this.context.t('icons.trial.error.${error.name}'));
              }
            }),
            onApply: () => _run(() async {
              final actions = StudioActions(ref, theme);
              // `apply` refuses a paid style the phone does not own, and a
              // style on trial is not owned. The trial is the permission here,
              // so re-wearing it after switching away goes through.
              if (trial.wearing(selected.id)) {
                await actions.applyOwned(selected);
              } else {
                await actions.apply(selected);
              }
            }),
            onRemove: () => _run(() => StudioActions(ref, theme).remove()),
            onBuy: () => _run(() async {
              // `buy` is true when Play's sheet OPENS, not when it is paid,
              // so the style waits for ownership in the listener above.
              _afterPurchase = selected.id;
              final opened = await StudioActions(ref, theme).buy();
              if (!opened) _afterPurchase = null;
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

/// What a style draws with, one chip each, exactly one always active:
/// Original (the apps' own art), then each line family in the colour that
/// would be worn (the one in use, else the distro's own).
///
/// Tapping one swaps the drawings under the style and keeps the style, so the
/// try-on and every tile redraw with them. That is how a person finds
/// "Glass · Bold" without being told it exists. A family that must be bought
/// opens its page instead: a chip is a try, never a checkout.
class _PackChips extends ConsumerStatefulWidget {
  const _PackChips({required this.theme});

  final EffectiveTheme theme;

  @override
  ConsumerState<_PackChips> createState() => _PackChipsState();
}

/// One chip: Original when [pack] is null, else a line family.
typedef _Chip = ({
  String id,
  String label,
  PackInfo? pack,
  String? familyId,
  double weight
});

class _PackChipsState extends ConsumerState<_PackChips> {
  /// The chip whose change is in flight, so a slow download shows on it.
  String? _busy;

  static const _originalId = 'original';

  /// Stroke weight of each family's sample glyph, matching how it draws.
  static const _weights = {kLineFamilyId: 1.5, kBoldFamilyId: 2.6};

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    final actions = IconPackActions(context, ref, widget.theme);
    final applied = actions.appliedLine;

    final chips = <_Chip>[
      (
        id: _originalId,
        label: context.t('icons.original'),
        pack: null,
        familyId: null,
        weight: 0
      ),
      for (final f in ref.watch(iconFamiliesProvider))
        if (f.kind == IconSetKind.line && f.variants.isNotEmpty)
          (
            id: f.id,
            label: f.title,
            pack: f.variants.firstWhere(
              (v) => v.packId == applied,
              orElse: () => f.variants.first,
            ),
            familyId: f.id,
            weight: _weights[f.id] ?? 1.5,
          ),
    ];

    // Exactly one is active: the family whose colour is in use, else Original.
    final active = chips
            .where((ch) => ch.pack != null && ch.pack!.packId == applied)
            .map((ch) => ch.id)
            .firstOrNull ??
        _originalId;

    Future<void> pick(_Chip chip) async {
      final pack = chip.pack;
      if (pack != null) {
        final status = actions.statusOf(pack);
        if (status == CardStatus.locked ||
            status == CardStatus.requiresAppUpdate) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
                builder: (_) => IconFamilyPage(familyId: chip.familyId!)),
          );
          return;
        }
      }
      HapticFeedback.selectionClick();
      setState(() => _busy = chip.id);
      try {
        if (pack == null) {
          await actions.useOriginalUnderStyle();
        } else {
          await actions.chooseUnderStyle(pack);
        }
      } finally {
        if (mounted) setState(() => _busy = null);
      }
    }

    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final chip = chips[i];
          final on = chip.id == active;
          final pack = chip.pack;
          final locked =
              pack != null && actions.statusOf(pack) == CardStatus.locked;
          return Semantics(
            selected: on,
            button: true,
            child: Material(
              color: on ? c.accent.withValues(alpha: 0.22) : Colors.transparent,
              shape: StadiumBorder(
                  side: BorderSide(color: on ? c.accent : c.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: on || _busy != null ? null : () => unawaited(pick(chip)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: _busy == chip.id
                            ? CircularProgressIndicator(
                                strokeWidth: 2, color: c.accent)
                            : CustomPaint(
                                painter: _SampleGlyph(
                                  color: on ? c.text : c.textMuted,
                                  // Original draws the app's own art: a solid
                                  // shape, not a line.
                                  weight: chip.weight,
                                  filled: pack == null,
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        chip.label,
                        style: TextStyle(
                            fontSize: 13, color: on ? c.text : c.textMuted),
                      ),
                      if (locked) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.lock_outline, size: 14, color: c.textMuted),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A speech bubble in a family's stroke weight, the same glyph on every chip
/// so only the weight differs; filled for Original.
class _SampleGlyph extends CustomPainter {
  const _SampleGlyph(
      {required this.color, required this.weight, this.filled = false});

  final Color color;
  final double weight;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = weight * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final rect =
        Rect.fromCircle(center: Offset(12 * k, 11.5 * k), radius: 8 * k);
    final path = Path()
      ..addArc(rect, 2.2, 5.6)
      ..lineTo(4.5 * k, 20 * k)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SampleGlyph old) =>
      old.color != color || old.weight != weight || old.filled != filled;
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
    this.isNew = false,
    this.onTrial = false,
  });

  final StudioStyle style;
  final double dpr;
  final bool selected;
  final bool worn;
  final bool locked;
  final VoidCallback onTap;

  /// A drop in its first month: a small tag in the tile's corner.
  final bool isNew;

  /// Wearable only through this phone's trial: labelled so, not "Free".
  final bool onTrial;

  /// Three icons per tile, so a style is judged across apps, not on one.
  static const _size = 30.0;
  static const _count = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final icons = ref
            .watch(studioPreviewProvider((
              styleId: style.id,
              sizePx: (_size * dpr).round(),
              count: _count
            )))
            .value ??
        const <Uint8List?>[];

    return Semantics(
      button: true,
      selected: selected,
      label: style.label(ref),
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
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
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
                          final side =
                              ((box.maxWidth - gap * (_count - 1)) / _count)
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
                      style.label(ref),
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
                        context.t(onTrial
                            ? 'icons.studio.onTrial'
                            : 'icons.studio.free'),
                        style: TextStyle(fontSize: 11, color: c.textMuted),
                      ),
                  ],
                ),
              ),
              if (isNew)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      context.t('icons.studio.new'),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: c.onAccent,
                      ),
                    ),
                  ),
                ),
            ],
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
    required this.onTrial,
    required this.trial,
    required this.trialItem,
    required this.price,
    required this.onApply,
    required this.onRemove,
    required this.onBuy,
    required this.onTry,
  });

  final bool busy;
  final bool worn;
  final bool canWear;

  /// The selected style is worn only because of the running trial.
  final bool onTrial;

  /// This phone's trial state, or null when the selected style needs none
  /// (free, or already owned).
  final TrialState? trial;

  /// The selected style's trial item id, to tell "your trial" from another.
  final String trialItem;
  final String? price;
  final VoidCallback onApply;
  final VoidCallback onRemove;
  final VoidCallback onBuy;
  final VoidCallback onTry;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    final unlockLabel = price == null
        ? context.t('icons.studio.unlock')
        : context.t('icons.studio.unlockFor', {'price': price!});
    final bottom = 12 + MediaQuery.viewPaddingOf(context).bottom;

    // ON TRIAL: buying is the main action, taking it off the second, and the
    // time left sits between so the deadline is never a surprise.
    if (onTrial) {
      final left = trial!.left(kStudioTrial);
      final time = left.inHours >= 1
          ? context.t('icons.trial.hours', {'n': '${left.inHours}'})
          : context.t(
              'icons.trial.minutes', {'n': '${left.inMinutes.clamp(1, 59)}'});
      return Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.t('icons.trial.left', {'time': time}),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: c.textMuted),
            ),
            const SizedBox(height: 8),
            ThemedButton(
                label: unlockLabel,
                expand: true,
                onPressed: busy ? null : onBuy),
            const SizedBox(height: 6),
            ThemedButton(
              label: worn
                  ? context.t('icons.studio.remove')
                  : context.t('themes.apply'),
              expand: true,
              kind: ThemedButtonKind.text,
              onPressed: busy ? null : (worn ? onRemove : onApply),
            ),
          ],
        ),
      );
    }

    final t = trial;
    final offer = !canWear && t != null && t.canStart(kStudioTrial);
    final ended = !canWear &&
        t?.trials[kStudioTrial]?.item == trialItem &&
        !t!.active(kStudioTrial);
    final label = worn
        ? context.t('icons.studio.remove')
        : canWear
            ? context.t('themes.apply')
            : unlockLabel;
    final main = ThemedButton(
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
    );
    if (!offer && !ended) {
      return Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottom), child: main);
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ended)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                context.t('icons.trial.ended'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: c.textMuted),
              ),
            ),
          main,
          if (offer) ...[
            const SizedBox(height: 6),
            ThemedButton(
              label: t.hours == 24
                  ? context.t('icons.trial.tryDay')
                  : context.t('icons.trial.tryHours', {'n': '${t.hours}'}),
              expand: true,
              kind: ThemedButtonKind.text,
              onPressed: busy ? null : onTry,
            ),
          ],
        ],
      ),
    );
  }
}
