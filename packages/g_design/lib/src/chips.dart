import 'package:flutter/material.dart';

import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// A sideways row of filter pills, Airbnb style: outlined when off, filled
/// with the text colour when on. One is always selected.
///
/// For filters whose options come from the data (one pill per messaging app)
/// where a segmented control could run out of room.
class ChoicePills<T> extends StatelessWidget {
  const ChoicePills({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Values and their labels, in display order.
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// Height for [LargeTitlePage.pinnedExtent], padding included.
  static const double extent = 52;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Duration duration = GDesign.motion(context, GDesign.fast);
    return SizedBox(
      height: extent,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          GDesign.gutter,
          GDesign.space4,
          GDesign.gutter,
          GDesign.space12,
        ),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: GDesign.space8),
        itemBuilder: (BuildContext context, int i) {
          final (T option, String label) = options[i];
          final bool on = option == value;
          return Pressable(
            selected: on,
            onTap: () {
              if (on) return;
              Haptics.select();
              onChanged(option);
            },
            child: AnimatedContainer(
              duration: duration,
              padding: const EdgeInsets.symmetric(horizontal: GDesign.space16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? g.text : g.text.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: on ? g.text : g.hairline,
                  width: on ? 1 : 1,
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: g.footnote(
                  color: on ? g.ground : g.text,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
