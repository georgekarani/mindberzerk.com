import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'effects.dart';
import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// The material: translucent, blurred and slightly saturated, like Apple's
/// bars. Used only for chrome (bars, sheets, chips over photos), never for
/// content, which sits on solid surfaces.
///
/// Falls back to the solid card colour under [GEffects] lite, so low-memory
/// phones keep the shape without paying for the blur.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    required this.borderRadius,
    super.key,
    this.border = true,
    this.shadow = false,
  });

  final Widget child;
  final BorderRadius borderRadius;

  /// Hairline edge, so the material reads on a matching background.
  final bool border;

  /// Soft lift for floating pieces such as the tab bar.
  final bool shadow;

  /// Blur first, then lift saturation so colour behind the bar stays alive.
  static final ImageFilter _filter = ImageFilter.compose(
    outer: const ColorFilter.matrix(_saturate),
    inner: ImageFilter.blur(
      sigmaX: GDesign.materialSigma,
      sigmaY: GDesign.materialSigma,
    ),
  );

  /// 1.8x saturation matrix (Rec. 709 luma weights).
  static const List<double> _saturate = <double>[
    1.62992, -0.57216, -0.05776, 0, 0, //
    -0.17008, 1.22784, -0.05776, 0, 0, //
    -0.17008, -0.57216, 1.74224, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final bool lite = GEffects.liteOf(context);

    final Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: lite ? g.card : g.material,
        borderRadius: borderRadius,
        border: border ? Border.all(color: g.materialEdge, width: 0.5) : null,
      ),
      child: child,
    );

    final Widget body = lite
        ? surface
        : ClipRRect(
            borderRadius: borderRadius,
            child: BackdropFilter(filter: _filter, child: surface),
          );

    if (!shadow) return body;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: g.shadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: body,
    );
  }
}

/// Round material button carrying one icon: 44 dp visible inside a 48 dp
/// touch area. Used over photos and in the viewer.
class FloatIconButton extends StatelessWidget {
  const FloatIconButton({
    required this.icon,
    required this.semanticLabel,
    super.key,
    this.onTap,
    this.color,
    this.solid = false,
  });

  final IconData icon;

  /// Read aloud by screen readers. Icon-only buttons have no other name.
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color? color;

  /// A plain fill instead of material, for buttons on solid ground.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    const double size = 44;
    final Widget glyph = SizedBox.square(
      dimension: size,
      child: Icon(icon, size: 22, color: color ?? g.text),
    );
    final BorderRadius radius = BorderRadius.circular(size / 2);

    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      scale: 0.92,
      child: SizedBox.square(
        dimension: GDesign.touch,
        child: Center(
          child: solid
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: g.fill,
                    borderRadius: radius,
                  ),
                  child: glyph,
                )
              : GlassSurface(borderRadius: radius, child: glyph),
        ),
      ),
    );
  }
}

/// A short label on material, floating over a photo ("Deleted yesterday").
class PhotoChip extends StatelessWidget {
  const PhotoChip(this.label, {super.key, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    return GlassSurface(
      borderRadius: BorderRadius.circular(GDesign.chipRadius),
      border: false,
      child: SizedBox(
        height: GDesign.chipHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GDesign.space12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 14, color: g.text),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: g.footnote(color: g.text, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
