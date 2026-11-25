import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'glass.dart';
import 'icons.dart';
import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// A photo decoded at the size it is drawn, never larger.
///
/// Recovered photos are often full-resolution camera files; decoding them at
/// full size for a 118 dp tile is what makes grids stutter on budget phones.
class SizedPhoto extends StatelessWidget {
  const SizedPhoto({
    required this.image,
    super.key,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final ImageProvider image;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double side = box.biggest.longestSide;
        final int? cache = side.isFinite && side > 0
            ? (side * dpr).round()
            : null;
        return Image(
          image: ResizeImage.resizeIfNeeded(cache, null, image),
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          semanticLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          frameBuilder:
              (BuildContext context, Widget child, int? frame, bool sync) {
                if (sync) return child;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: GDesign.motion(context, GDesign.normal),
                  curve: GDesign.enter,
                  child: child,
                );
              },
          errorBuilder: (BuildContext context, Object error, StackTrace? _) =>
              ColoredBox(
                color: g.fill,
                child: Center(
                  child: Icon(GIcons.photos, size: 24, color: g.faint),
                ),
              ),
        );
      },
    );
  }
}

/// Shared-element zoom between a thumbnail and the viewer.
///
/// Both ends wrap the same photo in a PhotoHero with the same [tag]; the
/// corner radius morphs from the card's to the viewer's during the flight.
/// The viewer end must be sized to the photo's own aspect ratio so cover and
/// contain agree and the image never jumps on landing.
class PhotoHero extends StatelessWidget {
  const PhotoHero({
    required this.tag,
    required this.child,
    super.key,
    this.radius = 0,
  });

  final Object tag;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: _shuttle,
      child: _Rounded(radius: radius, child: child),
    );
  }

  static Widget _shuttle(
    BuildContext flight,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHero,
    BuildContext toHero,
  ) {
    final _Rounded from = (fromHero.widget as Hero).child as _Rounded;
    final _Rounded to = (toHero.widget as Hero).child as _Rounded;
    final bool push = direction == HeroFlightDirection.push;
    // Animation value 1 is always the top route (the viewer) at rest.
    final _Rounded grid = push ? from : to;
    final _Rounded viewer = push ? to : from;
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) => ClipRRect(
        borderRadius: BorderRadius.circular(
          lerpDouble(grid.radius, viewer.radius, animation.value) ?? 0,
        ),
        child: child,
      ),
      child: viewer.child,
    );
  }
}

class _Rounded extends StatelessWidget {
  const _Rounded({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => radius == 0
      ? child
      : ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
}

/// The lead card: a large photo on top, two lines of text under it.
///
/// Optional [chip] floats over the photo's top corner on material.
class PhotoCard extends StatelessWidget {
  const PhotoCard({
    required this.image,
    required this.title,
    super.key,
    this.detail,
    this.chip,
    this.heroTag,
    this.aspectRatio = 320 / 260,
    this.onTap,
    this.semanticLabel,
  });

  final ImageProvider image;
  final String title;
  final String? detail;
  final String? chip;
  final Object? heroTag;
  final double aspectRatio;
  final VoidCallback? onTap;

  /// Describes the photo for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    Widget photo = SizedPhoto(image: image, semanticLabel: semanticLabel);
    photo = heroTag == null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(GDesign.cardRadius),
            child: photo,
          )
        : PhotoHero(tag: heroTag!, radius: GDesign.cardRadius, child: photo);

    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                photo,
                if (chip != null)
                  PositionedDirectional(
                    start: GDesign.space12,
                    top: GDesign.space12,
                    child: PhotoChip(chip!),
                  ),
              ],
            ),
          ),
          const SizedBox(height: GDesign.space12),
          Text(title, style: g.headline()),
          if (detail != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(detail!, style: g.footnote()),
          ],
        ],
      ),
    );
  }
}

/// A small square card for horizontal rows ("Leaving soon").
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    required this.image,
    required this.label,
    super.key,
    this.size = 132,
    this.heroTag,
    this.onTap,
  });

  final ImageProvider image;
  final String label;
  final double size;
  final Object? heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Widget photo = SizedPhoto(image: image);
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              dimension: size,
              child: heroTag == null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(GDesign.tileRadius),
                      child: photo,
                    )
                  : PhotoHero(
                      tag: heroTag!,
                      radius: GDesign.tileRadius,
                      child: photo,
                    ),
            ),
            const SizedBox(height: GDesign.space8),
            Text(
              label,
              style: g.footnote(color: g.text, weight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// One cell of an edge-to-edge photo grid, with a selection mark while the
/// grid is selecting ([selected] non-null).
class PhotoGridTile extends StatelessWidget {
  const PhotoGridTile({
    required this.image,
    super.key,
    this.heroTag,
    this.selected,
    this.onTap,
    this.onLongPress,
    this.badge,
  });

  final ImageProvider image;
  final Object? heroTag;

  /// Null when the grid is not selecting.
  final bool? selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Optional corner marker, such as a video duration.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final Widget photo = SizedPhoto(image: image);
    final bool on = selected ?? false;
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      scale: 0.96,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (heroTag == null)
            photo
          else
            PhotoHero(tag: heroTag!, child: photo),
          AnimatedOpacity(
            opacity: on ? 1 : 0,
            duration: GDesign.motion(context, GDesign.fast),
            child: const ColoredBox(color: Color(0x2EFFFFFF)),
          ),
          if (badge != null)
            PositionedDirectional(start: 6, bottom: 6, child: badge!),
          if (selected != null)
            PositionedDirectional(
              end: 6,
              bottom: 6,
              child: SelectMark(selected: on),
            ),
        ],
      ),
    );
  }
}

/// Round selection mark: an empty ring, or the accent with a tick.
class SelectMark extends StatelessWidget {
  const SelectMark({required this.selected, super.key, this.size = 22});

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Duration duration = GDesign.motion(
      context,
      Springs.snappyCurve.settle,
    );
    return AnimatedContainer(
      duration: duration,
      curve: Springs.snappyCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? g.accent : const Color(0x00000000),
        border: Border.all(color: const Color(0xFFFFFFFF), width: 1.5),
        boxShadow: selected
            ? null
            : const <BoxShadow>[
                BoxShadow(color: Color(0x4D000000), blurRadius: 4),
              ],
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: duration,
        curve: Springs.snappyCurve,
        child: Icon(GIcons.check, size: size * 0.64, color: g.onAccent),
      ),
    );
  }
}

/// A section title with an optional underlined action on the trailing side.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(
      GDesign.gutter,
      GDesign.space24,
      GDesign.gutter,
      GDesign.space4,
    ),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: g.headline()),
            ),
          ),
          if (actionLabel != null && onAction != null)
            Pressable(
              onTap: onAction,
              child: Container(
                height: GDesign.touch,
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsetsDirectional.only(
                  start: GDesign.space12,
                ),
                child: Text(
                  actionLabel!,
                  style: g
                      .footnote(color: g.text, weight: FontWeight.w600)
                      .copyWith(decoration: TextDecoration.underline),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
