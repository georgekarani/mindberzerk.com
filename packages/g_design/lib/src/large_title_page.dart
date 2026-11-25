import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'effects.dart';
import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
import 'theme.dart';
import 'title_flight.dart';
import 'tokens.dart';

/// Every screen's frame: a large title that collapses into a material bar.
///
/// Tab roots open on the title row itself. Pushed pages add a navigation row
/// above it with a back chevron and the previous screen's title. An optional
/// [pinned] strip (a category bar, a segmented control) sticks under the bar
/// once the title has scrolled away. Content runs edge to edge beneath.
class LargeTitlePage extends StatefulWidget {
  const LargeTitlePage({
    required this.title,
    required this.slivers,
    super.key,
    this.onBack,
    this.backLabel,
    this.actions = const <Widget>[],
    this.pinned,
    this.pinnedExtent = 0,
    this.compactTitle,
    this.grouped = false,
    this.controller,
    this.onRefresh,
    this.bottom,
    this.bottomExtent = 0,
  });

  final String title;
  final List<Widget> slivers;

  /// Shows the back chevron when set. Tab roots leave it null.
  final VoidCallback? onBack;

  /// The previous screen's title, shown beside the chevron. Null shows the
  /// chevron alone.
  final String? backLabel;

  /// Usually [NavAction]s. Kept to two so the compact title has room.
  final List<Widget> actions;

  /// Sticks under the bar once the large title is gone.
  final Widget? pinned;
  final double pinnedExtent;

  /// Whether the small centred title appears once collapsed. Defaults to
  /// true, except on a root with a [pinned] strip, where the strip is the
  /// chrome (Airbnb's category bar).
  final bool? compactTitle;

  /// Grey ground for grouped lists, so their white sections read as cards.
  final bool grouped;

  final ScrollController? controller;

  /// Pull to refresh, drawn as the kit's accent ring above the content.
  final Future<void> Function()? onRefresh;

  /// Overlay pinned to the bottom edge, such as an [ActionBar].
  final Widget? bottom;

  /// Height [bottom] covers, so the last content can scroll clear of it.
  final double bottomExtent;

  @override
  State<LargeTitlePage> createState() => _LargeTitlePageState();
}

class _LargeTitlePageState extends State<LargeTitlePage> {
  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final bool hasBack = widget.onBack != null;
    final bool compact =
        widget.compactTitle ?? (hasBack || widget.pinned == null);

    final _ChromeDelegate chrome = _ChromeDelegate(
      top: media.padding.top,
      title: widget.title,
      onBack: widget.onBack,
      backLabel: widget.backLabel,
      actions: widget.actions,
      pinned: widget.pinned,
      pinnedExtent: widget.pinnedExtent,
      compact: compact,
      ground: widget.grouped ? g.grouped : g.ground,
    );

    return Material(
      color: widget.grouped ? g.grouped : g.ground,
      child: Stack(
        children: <Widget>[
          CustomScrollView(
            controller: widget.controller,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: <Widget>[
              SliverPersistentHeader(pinned: true, delegate: chrome),
              if (widget.onRefresh != null)
                GRefreshControl(onRefresh: widget.onRefresh!),
              ...widget.slivers,
              SliverToBoxAdapter(
                child: SizedBox(
                  height:
                      media.padding.bottom +
                      widget.bottomExtent +
                      GDesign.space24,
                ),
              ),
            ],
          ),
          if (widget.bottom != null)
            Positioned(left: 0, right: 0, bottom: 0, child: widget.bottom!),
        ],
      ),
    );
  }
}

class _ChromeDelegate extends SliverPersistentHeaderDelegate {
  _ChromeDelegate({
    required this.top,
    required this.title,
    required this.onBack,
    required this.backLabel,
    required this.actions,
    required this.pinned,
    required this.pinnedExtent,
    required this.compact,
    required this.ground,
  });

  final double top;
  final String title;
  final VoidCallback? onBack;
  final String? backLabel;
  final List<Widget> actions;
  final Widget? pinned;
  final double pinnedExtent;
  final bool compact;
  final Color ground;

  bool get _hasBack => onBack != null;

  double get _navRow => _hasBack ? GDesign.navBarHeight : 0;

  @override
  double get maxExtent =>
      top + _navRow + GDesign.largeTitleHeight + pinnedExtent;

  @override
  double get minExtent =>
      top + (compact ? GDesign.navBarHeight : 0) + pinnedExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final GDesignTheme g = GDesignTheme.of(context);
    final bool lite = GEffects.liteOf(context);
    final double range = maxExtent - minExtent;
    final double shrink = shrinkOffset.clamp(0.0, range);
    final double height = maxExtent - shrink;
    final bool collapsed = range == 0 || shrinkOffset >= range - 0.5;

    // Compact pages swap titles over the last 12 dp of travel; roots without
    // a compact title fade the large one as it leaves.
    final double swapWindow = math.min(12.0, range);
    final double swap = range == 0
        ? 1
        : ((shrink - (range - swapWindow)) / swapWindow).clamp(0.0, 1.0);
    final double largeOpacity = compact
        ? 1 - swap
        : (range == 0 ? 0 : 1 - shrink / range);

    final Duration fade = GDesign.motion(context, GDesign.fast);
    final double chromeBottom = height - pinnedExtent;

    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Solid at rest; material once content runs underneath.
            Positioned.fill(child: ColoredBox(color: ground)),
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: collapsed ? 1 : 0,
                duration: fade,
                child: lite
                    ? ColoredBox(color: g.card)
                    : GlassSurface(
                        borderRadius: BorderRadius.zero,
                        border: false,
                        child: const SizedBox.expand(),
                      ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                opacity: collapsed ? 1 : 0,
                duration: fade,
                child: Container(height: 0.5, color: g.hairline),
              ),
            ),
            // Large title, clipped below the status bar and navigation row.
            Positioned(
              left: 0,
              right: 0,
              top: top + (compact ? _navRow : 0),
              height: math.max(
                0.0,
                chromeBottom - top - (compact ? _navRow : 0),
              ),
              child: ClipRect(
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      left: GDesign.gutter,
                      right:
                          GDesign.gutter +
                          (_hasBack ? 0 : actions.length * GDesign.touch),
                      bottom: 5,
                      child: Opacity(
                        opacity: largeOpacity.clamp(0.0, 1.0),
                        child: Semantics(
                          header: true,
                          child: TitleHero(
                            text: title,
                            enabled: !collapsed,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                title,
                                maxLines: 1,
                                softWrap: false,
                                style: g.largeTitle(),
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
            // Navigation row: back, compact title, actions.
            Positioned(
              left: 0,
              right: 0,
              top: top,
              height: _hasBack
                  ? GDesign.navBarHeight
                  : math.max(GDesign.navBarHeight, chromeBottom - top),
              child: _NavRow(
                // Once collapsed, the small title is the one that flies.
                titleHero: collapsed && compact,
                title: title,
                titleOpacity: compact ? swap : 0,
                onBack: onBack,
                backLabel: backLabel,
                actions: actions,
              ),
            ),
            if (pinned != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: pinnedExtent,
                child: pinned!,
              ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_ChromeDelegate old) =>
      old.top != top ||
      old.title != title ||
      old.onBack != onBack ||
      old.backLabel != backLabel ||
      old.actions != actions ||
      old.pinned != pinned ||
      old.pinnedExtent != pinnedExtent ||
      old.compact != compact ||
      old.ground != ground;
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.titleHero,
    required this.title,
    required this.titleOpacity,
    required this.onBack,
    required this.backLabel,
    required this.actions,
  });

  final bool titleHero;
  final String title;
  final double titleOpacity;
  final VoidCallback? onBack;
  final String? backLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final String backName =
        backLabel ?? MaterialLocalizations.of(context).backButtonTooltip;

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        // Centred title, kept clear of both sides.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 96),
          child: IgnorePointer(
            child: Opacity(
              opacity: titleOpacity,
              child: TitleHero(
                text: title,
                enabled: titleHero,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: g.headline(),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: <Widget>[
            if (onBack != null)
              Pressable(
                onTap: onBack,
                semanticLabel: backName,
                child: SizedBox(
                  height: GDesign.touch,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(GIcons.back, size: 26, color: g.text),
                        if (backLabel != null)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 110),
                            // Where the previous page's title lands.
                            child: TitleHero(
                              text: backLabel!,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  backLabel!,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: g.body(),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const Spacer(),
            ...actions,
            const SizedBox(width: GDesign.space8),
          ],
        ),
      ],
    );
  }
}

/// A navigation bar action: an icon, or a word such as Done or Select.
class NavAction extends StatelessWidget {
  const NavAction.icon({
    required IconData this.icon,
    required String this.semanticLabel,
    required this.onTap,
    super.key,
  }) : label = null;

  const NavAction.text({
    required String this.label,
    required this.onTap,
    super.key,
  }) : icon = null,
       semanticLabel = null;

  final IconData? icon;
  final String? label;
  final String? semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Color tone = onTap == null ? g.faint : g.text;
    if (icon != null) {
      return Pressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        scale: 0.9,
        child: SizedBox.square(
          dimension: GDesign.touch,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(color: g.fill, shape: BoxShape.circle),
              child: SizedBox.square(
                dimension: 40,
                child: Icon(icon, size: 20, color: tone),
              ),
            ),
          ),
        ),
      );
    }
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        height: GDesign.touch,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GDesign.space8),
          child: Center(
            widthFactor: 1,
            child: Text(
              label!,
              maxLines: 1,
              softWrap: false,
              style: g.headline(color: tone),
            ),
          ),
        ),
      ),
    );
  }
}
