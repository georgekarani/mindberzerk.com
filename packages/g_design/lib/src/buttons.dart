import 'package:flutter/material.dart';

import 'glass.dart';
import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// The one primary action on a screen, filled with the accent.
///
/// [pill] is the rounded 48 dp form used inside action bars; the default is
/// the full-width 50 dp block used in content.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onTap,
    super.key,
    this.icon,
    this.destructive = false,
    this.pill = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Fills with the danger colour instead of the accent. Only for actions
  /// that cannot be undone.
  final bool destructive;
  final bool pill;

  /// Shows a spinner in place of the label and ignores taps.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final bool enabled = onTap != null && !busy;
    final Color fill = destructive ? g.danger : g.accent;
    final Color ink = destructive ? g.onDanger : g.onAccent;
    return _ButtonFrame(
      label: label,
      icon: icon,
      busy: busy,
      pill: pill,
      background: enabled || busy ? fill : g.fill,
      foreground: enabled || busy ? ink : g.faint,
      onTap: enabled ? onTap : null,
    );
  }
}

/// A quieter action beside or below the primary one: neutral fill, text ink.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onTap,
    super.key,
    this.icon,
    this.pill = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    return _ButtonFrame(
      label: label,
      icon: icon,
      busy: false,
      pill: pill,
      background: g.fill,
      foreground: onTap == null ? g.faint : g.text,
      onTap: onTap,
    );
  }
}

class _ButtonFrame extends StatelessWidget {
  const _ButtonFrame({
    required this.label,
    required this.icon,
    required this.busy,
    required this.pill,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool busy;
  final bool pill;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final double height = pill ? GDesign.pillHeight : GDesign.buttonHeight;
    final BorderRadius radius = BorderRadius.circular(
      pill ? height / 2 : GDesign.buttonRadius,
    );
    final Duration duration = GDesign.motion(context, GDesign.fast);

    final Widget content = busy
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20, color: foreground),
                const SizedBox(width: GDesign.space8),
              ],
              // Long translations shrink to fit rather than being cut off.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: g.headline(color: foreground),
                  ),
                ),
              ),
            ],
          );

    return Pressable(
      onTap: onTap,
      scale: 0.97,
      semanticLabel: busy ? label : null,
      child: AnimatedContainer(
        duration: duration,
        height: height,
        padding: EdgeInsets.symmetric(horizontal: pill ? 28 : GDesign.space16),
        decoration: BoxDecoration(color: background, borderRadius: radius),
        // Blocks fill their width; pills hug their label.
        alignment: pill ? null : Alignment.center,
        child: content,
      ),
    );
  }
}

/// Bottom toolbar on material: a leading icon, a centred primary pill and a
/// trailing icon. Replaces the tab bar while a grid is selecting.
class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    this.leading,
    this.center,
    this.trailing,
    this.floating = false,
  });

  final Widget? leading;
  final Widget? center;
  final Widget? trailing;

  /// No bar behind the controls; for the viewer, where the photo is the
  /// background and each control carries its own material.
  final bool floating;

  /// Height this bar covers, gesture area included, for content padding.
  static double extent(BuildContext context) =>
      68 + MediaQuery.viewPaddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final double gesture = MediaQuery.viewPaddingOf(context).bottom;
    final Widget row = Padding(
      padding: EdgeInsets.fromLTRB(
        GDesign.gutter,
        GDesign.space8,
        GDesign.gutter,
        gesture + GDesign.space12,
      ),
      child: SizedBox(
        height: GDesign.touch,
        child: Row(
          children: <Widget>[
            SizedBox(width: GDesign.touch, child: leading),
            Expanded(child: Center(child: center)),
            SizedBox(width: GDesign.touch, child: trailing),
          ],
        ),
      ),
    );
    if (floating) return row;

    final GDesignTheme g = GDesignTheme.of(context);
    return GlassSurface(
      borderRadius: BorderRadius.zero,
      border: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: g.hairline, width: 0.5)),
        ),
        child: row,
      ),
    );
  }
}

/// A plain icon action for bars: no background, 48 dp target.
class BarIconButton extends StatelessWidget {
  const BarIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    super.key,
    this.color,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      scale: 0.9,
      child: SizedBox.square(
        dimension: GDesign.touch,
        child: Icon(
          icon,
          size: 24,
          color: onTap == null ? g.faint : (color ?? g.text),
        ),
      ),
    );
  }
}
