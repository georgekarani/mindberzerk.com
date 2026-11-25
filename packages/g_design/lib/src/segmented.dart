import 'package:flutter/material.dart';

import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// The system segmented control: a grey track with a raised thumb that
/// slides on a spring to the chosen segment.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    required this.segments,
    required this.value,
    required this.onChanged,
    super.key,
    this.semanticLabel,
  });

  /// Values and their labels, in display order.
  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final String? semanticLabel;

  /// Height for [LargeTitlePage.pinnedExtent], padding included.
  static const double extent = 48;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final int index = segments.indexWhere(((T, String) s) => s.$1 == value);
    final int count = segments.length;
    final Duration duration = GDesign.motion(
      context,
      Springs.standardCurve.settle,
    );
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GDesign.gutter,
          GDesign.space4,
          GDesign.gutter,
          GDesign.space12,
        ),
        child: Container(
          height: 32,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: g.fill,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Stack(
            children: <Widget>[
              if (index >= 0)
                AnimatedAlign(
                  duration: duration,
                  curve: Springs.standardCurve,
                  alignment: Alignment(
                    count == 1
                        ? 0
                        : (rtl ? -1 : 1) * (-1 + 2 * index / (count - 1)),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / count,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: g.isDark ? const Color(0xFF636366) : g.card,
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x1F000000),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Row(
                children: <Widget>[
                  for (int i = 0; i < count; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == index,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i == index) return;
                            Haptics.select();
                            onChanged(segments[i].$1);
                          },
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: GDesign.space8,
                                ),
                                child: Text(
                                  segments[i].$2,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: g.footnote(
                                    color: g.text,
                                    weight: i == index
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
