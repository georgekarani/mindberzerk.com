import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// One entry on a [CategoryBar].
@immutable
class CategoryItem {
  const CategoryItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// A sideways row of icon-over-label categories with one underline that
/// glides on a spring to the chosen category, which is also scrolled to the
/// middle.
class CategoryBar extends StatefulWidget {
  const CategoryBar({
    required this.items,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<CategoryItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<CategoryBar> createState() => _CategoryBarState();
}

class _CategoryBarState extends State<CategoryBar> {
  late List<GlobalKey> _keys = _makeKeys();
  final GlobalKey _row = GlobalKey();
  final ScrollController _scroll = ScrollController();

  /// The underline's place inside the row, measured after layout.
  Rect? _line;

  List<GlobalKey> _makeKeys() => <GlobalKey>[
    for (int i = 0; i < widget.items.length; i++) GlobalKey(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(CategoryBar old) {
    super.didUpdateWidget(old);
    if (old.items.length != widget.items.length) _keys = _makeKeys();
    if (old.selected != widget.selected ||
        old.items.length != widget.items.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _measure();
        _reveal(widget.selected);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Finds the chosen item's position and width within the row.
  void _measure() {
    if (!mounted || widget.selected >= _keys.length) return;
    final RenderBox? item =
        _keys[widget.selected].currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? row =
        _row.currentContext?.findRenderObject() as RenderBox?;
    if (item == null || row == null || !item.hasSize) return;
    final Offset at = item.localToGlobal(Offset.zero, ancestor: row);
    final Rect next = at & item.size;
    if (next != _line) setState(() => _line = next);
  }

  void _reveal(int index) {
    final RenderObject? item = _keys[index].currentContext?.findRenderObject();
    if (item == null || !_scroll.hasClients) return;
    final double target = RenderAbstractViewport.of(item)
        .getOffsetToReveal(item, 0.5)
        .offset
        .clamp(0.0, _scroll.position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
      return;
    }
    _scroll.animateTo(
      target,
      duration: Springs.standardCurve.settle,
      curve: Springs.standardCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Rect? line = _line;
    return SizedBox(
      height: GDesign.categoryBarHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: g.hairline, width: 0.5)),
        ),
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: GDesign.gutter),
          child: Stack(
            children: <Widget>[
              Row(
                key: _row,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < widget.items.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 28),
                    _Item(
                      key: _keys[i],
                      item: widget.items[i],
                      selected: i == widget.selected,
                      onTap: () {
                        if (i == widget.selected) return;
                        Haptics.select();
                        widget.onSelected(i);
                      },
                    ),
                  ],
                ],
              ),
              if (line != null)
                AnimatedPositioned(
                  duration: GDesign.motion(
                    context,
                    Springs.standardCurve.settle,
                  ),
                  curve: Springs.standardCurve,
                  left: line.left,
                  width: line.width,
                  bottom: 0,
                  height: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: g.text,
                      borderRadius: BorderRadius.circular(1),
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

class _Item extends StatelessWidget {
  const _Item({
    required this.item,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final CategoryItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final GDesignTheme g = GDesignTheme.of(context);
    final Duration duration = GDesign.motion(context, GDesign.fast);
    final Color tone = selected ? g.text : g.muted;

    return Pressable(
      onTap: onTap,
      selected: selected,
      scale: 0.94,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          // The chosen icon pops on a spring as the underline arrives.
          TweenAnimationBuilder<double>(
            key: ValueKey<bool>(selected),
            tween: Tween<double>(begin: selected ? 0.8 : 1, end: 1),
            duration: GDesign.motion(context, Springs.snappyCurve.settle),
            curve: Springs.snappyCurve,
            builder: (BuildContext context, double scale, Widget? child) =>
                Transform.scale(scale: scale, child: child),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: tone),
              duration: duration,
              builder: (BuildContext context, Color? color, Widget? _) =>
                  Icon(item.icon, size: 24, color: color),
            ),
          ),
          const SizedBox(height: 6),
          AnimatedDefaultTextStyle(
            duration: duration,
            style: g.footnote(
              color: tone,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            child: Text(item.label, maxLines: 1, softWrap: false),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
