import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'icons.dart';
import 'motion.dart';
import 'motion_kit.dart';
import 'theme.dart';
import 'tokens.dart';

/// An inset grouped section: a short header, then rows on one rounded card.
///
/// Use on a grouped ground ([LargeTitlePage.grouped]). Separators between
/// rows are drawn by [ListRow] itself, inset past the leading icon.
class GroupedSection extends StatelessWidget {
  const GroupedSection({
    required this.children,
    super.key,
    this.header,
    this.footer,
  });

  final List<Widget> children;
  final String? header;

  /// One short line under the card, when a row needs context.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GDesign.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GDesign.space16,
                0,
                GDesign.space16,
                GDesign.space8,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  header!,
                  style: g.footnote(weight: FontWeight.w600),
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(GDesign.cardRadius),
            child: ColoredBox(
              color: g.card,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < children.length; i++)
                    _LastRow(
                      last: i == children.length - 1,
                      child: Reveal(index: i, rise: 8, child: children[i]),
                    ),
                ],
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GDesign.space16,
                GDesign.space8,
                GDesign.space16,
                0,
              ),
              child: Text(footer!, style: g.footnote()),
            ),
        ],
      ),
    );
  }
}

/// Tells a [ListRow] whether it is the last in its section, so the section
/// draws no separator under its final row.
class _LastRow extends InheritedWidget {
  const _LastRow({required this.last, required super.child});

  final bool last;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LastRow>()?.last ?? true;

  @override
  bool updateShouldNotify(_LastRow old) => old.last != last;
}

/// One row of a grouped section: a muted line icon, the title, an optional
/// detail value, then a chevron or a trailing control.
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    super.key,
    this.icon,
    this.leading,
    this.subtitle,
    this.detail,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final IconData? icon;

  /// A custom mark in the icon's place, such as a chart legend dot. Takes
  /// precedence over [icon] and gets the same 22 dp slot.
  final Widget? leading;

  /// A second line under the title, kept short.
  final String? subtitle;

  /// The current value, shown muted on the trailing side ("English").
  final String? detail;

  /// A control such as [ToggleSwitch]. Replaces the chevron.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Danger-coloured title, for rows that remove something.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final bool last = _LastRow.of(context);
    final Color ink = destructive ? g.danger : g.text;

    final Widget row = Row(
      children: <Widget>[
        if (leading != null || icon != null) ...<Widget>[
          const SizedBox(width: GDesign.space16),
          SizedBox.square(
            dimension: 22,
            child: Center(
              child:
                  leading ??
                  Icon(icon, size: 22, color: destructive ? g.danger : g.muted),
            ),
          ),
        ],
        const SizedBox(width: GDesign.space16),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: GDesign.rowMinHeight),
            padding: const EdgeInsetsDirectional.only(
              end: GDesign.space16,
              top: 10,
              bottom: 10,
            ),
            decoration: BoxDecoration(
              border: last
                  ? null
                  : Border(bottom: BorderSide(color: g.hairline, width: 0.5)),
            ),
            child: Row(
              children: <Widget>[
                // The value sits on the title's line so a subtitle can use
                // the full width instead of wrapping in a narrow column.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // The title keeps at least three fifths of the
                          // line, so a long value wraps before the name does.
                          Expanded(
                            flex: 3,
                            child: Text(title, style: g.body(color: ink)),
                          ),
                          if (detail != null) ...<Widget>[
                            const SizedBox(width: GDesign.space8),
                            Expanded(
                              flex: 2,
                              child: Text(
                                detail!,
                                textAlign: TextAlign.end,
                                style: g.body(color: g.muted),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (subtitle != null)
                        Text(subtitle!, style: g.footnote()),
                    ],
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: GDesign.space8),
                  trailing!,
                ] else if (onTap != null) ...<Widget>[
                  const SizedBox(width: 6),
                  Icon(GIcons.forward, size: 18, color: g.faint),
                ],
              ],
            ),
          ),
        ),
      ],
    );

    if (onTap == null) return MergeSemantics(child: row);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

/// The system-style switch: accent track, white thumb on a spring.
class ToggleSwitch extends StatefulWidget {
  const ToggleSwitch({
    required this.value,
    required this.onChanged,
    super.key,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  State<ToggleSwitch> createState() => _ToggleSwitchState();
}

class _ToggleSwitchState extends State<ToggleSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.value ? 1 : 0,
  );

  @override
  void didUpdateWidget(ToggleSwitch old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _go(widget.value ? 1 : 0);
  }

  void _go(double target) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _t.value = target;
      return;
    }
    _t.animateWith(
      SpringSimulation(Springs.snappy, _t.value, target, _t.velocity),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  void _toggle() {
    final ValueChanged<bool>? change = widget.onChanged;
    if (change == null) return;
    widget.value ? Haptics.select() : Haptics.confirm();
    change(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    const double w = 51;
    const double h = 31;
    const double thumb = 27;
    final bool enabled = widget.onChanged != null;
    final Color off = g.isDark
        ? const Color(0xFF39393D)
        : const Color(0xFFE5E5EA);

    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        child: SizedBox(
          height: GDesign.touch,
          child: Center(
            child: Opacity(
              opacity: enabled ? 1 : 0.4,
              child: AnimatedBuilder(
                animation: _t,
                builder: (BuildContext context, Widget? _) {
                  final double v = _t.value;
                  final bool rtl =
                      Directionality.of(context) == TextDirection.rtl;
                  final double travel = (w - thumb - 4) * v.clamp(-0.05, 1.05);
                  return Container(
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      color: Color.lerp(off, g.accent, v.clamp(0.0, 1.0)),
                      borderRadius: BorderRadius.circular(h / 2),
                    ),
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          top: 2,
                          left: rtl ? null : 2 + travel,
                          right: rtl ? 2 + travel : null,
                          child: Container(
                            width: thumb,
                            height: thumb,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFFFFF),
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x33000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
