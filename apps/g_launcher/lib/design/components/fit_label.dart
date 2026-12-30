import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../text_caps.dart';
import '../tokens/script_fallback.dart';

/// Text shrunk to fit its lines rather than cut off.
///
/// ─── NO ELLIPSIS ON A NAME ──────────────────────────────────────────────────
///
/// Home and folder cells are narrow, and with `TextOverflow.ellipsis` names
/// like "Productivity & Finance" ended in "…". A name is how a person finds
/// the one thing they came for, so a truncated name is the one thing these
/// surfaces must not show. The label keeps its line budget (the box the grid
/// reserved still holds) and steps its size down until the whole name fits:
/// within [maxLines], and with no single word wider than the box, because
/// Flutter otherwise breaks an overlong word mid-letters ("Instash" / "ot").
/// Past [minFontSize], which only a very long name reaches, it clips at the
/// edge with no ellipsis character.
///
/// Uses a [LayoutBuilder], so it cannot sit under an `IntrinsicHeight` or
/// `IntrinsicWidth`. Desklets measure themselves that way and use plain text.
class FitLabel extends StatelessWidget {
  const FitLabel(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 1,
    this.minFontSize = 9,
    this.textAlign = TextAlign.center,
    this.spans,
    this.cap = TextCaps.names,
  });

  /// A label in a row, heading or control rather than under an icon: starts at
  /// the leading edge and grows with the font size as far as the screen does.
  const FitLabel.line(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 1,
    this.minFontSize = 9,
    this.textAlign = TextAlign.start,
    this.spans,
  }) : cap = TextCaps.app;

  /// The same text split into styled runs (search letters lit). Sized as the
  /// plain [text]; only the drawing uses them.
  final List<InlineSpan>? spans;

  final String text;
  final TextStyle style;
  final int maxLines;
  final double minFontSize;
  final TextAlign textAlign;

  /// The most the phone's font size may scale this label.
  final double cap;

  static const _step = 0.5;

  /// Where a line may end: a space, or a soft break from [_softened].
  static final _breaks = RegExp('[\\s\u200B]+');
  static final _humps = RegExp(r'(?<=[a-z])(?=[A-Z])');

  /// [text] with a zero-width break at each inner capital, so a joined-up name
  /// wider than its cell reads "KenyaHomes" / "Hub" and not "KenyaHomesH" /
  /// "ub". Only for a name that shrinking alone cannot fit: "YouTube" stays
  /// one word.
  static String _softened(String text) => text.replaceAll(_humps, '\u200B');

  // ─── MEASURED ONCE PER NAME AND WIDTH ─────────────────────────────────────
  //
  // Finding the size takes several TextPainter layouts per label, and a home
  // page rebuilds every label on a drag, a theme emit or a badge change. The
  // answer depends only on the inputs below, so it is remembered. Bounded,
  // oldest dropped first, so a phone with hundreds of apps cannot grow it.
  static final _sizes = <String, double>{};
  static const _cacheMax = 600;

  /// The largest size, from [style] down to [minFontSize], at which [text]
  /// shows whole in [width].
  static double sizeFor(
    String text, {
    required TextStyle style,
    required double width,
    required TextScaler scaler,
    required TextDirection direction,
    int maxLines = 1,
    double minFontSize = 9,
  }) {
    var size = style.fontSize ?? 14;
    final key = '$text|${width.toStringAsFixed(1)}|$maxLines|'
        '$size|$minFontSize|${style.fontFamily}|${style.fontWeight}|'
        '${style.height}|${style.letterSpacing}|${scaler.scale(1)}|$direction';
    final known = _sizes[key];
    if (known != null) return known;
    while (size > minFontSize) {
      if (_fits(text, style, size, width, maxLines, scaler, direction)) break;
      size -= _step;
    }
    size = math.max(size, math.min(minFontSize, style.fontSize ?? 14));
    if (_sizes.length >= _cacheMax) _sizes.remove(_sizes.keys.first);
    return _sizes[key] = size;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: cap);
        // What the Text below will really be drawn in: a style with no family
        // or size of its own takes both from the ambient one.
        final drawn = DefaultTextStyle.of(context).style.merge(style);
        final shared = FitLabelGroup._sizeOf(context);
        final own = drawn.fontSize ?? 14;
        final start = shared == null ? own : math.min(own, shared);
        var shown = text;
        var size = start;
        if (box.maxWidth.isFinite) {
          double fitted(String value) => sizeFor(
                value,
                style: drawn.copyWith(fontSize: start),
                width: box.maxWidth,
                scaler: scaler,
                direction: Directionality.of(context),
                maxLines: maxLines,
                minFontSize: minFontSize,
              );
          size = fitted(text);
          if (maxLines > 1 && size <= minFontSize) {
            final soft = _softened(text);
            final softSize = soft == text ? size : fitted(soft);
            if (softSize > size) {
              shown = soft;
              size = softSize;
            }
          }
        }
        final runs = spans;
        if (runs != null && runs.length > 1) {
          return Text.rich(
            TextSpan(children: runs),
            maxLines: maxLines,
            overflow: TextOverflow.clip,
            textAlign: textAlign,
            textScaler: scaler,
            style: style.copyWith(fontSize: size),
          );
        }
        return Text(
          shown,
          // The soft break is for the eye only.
          semanticsLabel: shown == text ? null : text,
          maxLines: maxLines,
          overflow: TextOverflow.clip,
          textAlign: textAlign,
          textScaler: scaler,
          style: style.copyWith(fontSize: size),
        );
      },
    );
  }

  static bool _fits(
    String text,
    TextStyle style,
    double size,
    double width,
    int maxLines,
    TextScaler scaler,
    TextDirection direction,
  ) {
    // Measured with the same fallback the painted Text inherits, or a Persian
    // name is sized against the system font and drawn in Vazirmatn.
    final sized = style.copyWith(
      fontSize: size,
      fontFamilyFallback: style.fontFamilyFallback ?? kScriptFallback,
    );
    final whole = TextPainter(
      text: TextSpan(text: text, style: sized),
      maxLines: maxLines,
      textDirection: direction,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final withinLines = !whole.didExceedMaxLines;
    whole.dispose();
    if (!withinLines) return false;

    for (final word in text.split(_breaks)) {
      if (word.isEmpty) continue;
      final one = TextPainter(
        text: TextSpan(text: word, style: sized),
        maxLines: 1,
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final wide = one.width > width;
      one.dispose();
      if (wide) return false;
    }
    return true;
  }
}

/// One size for every [FitLabel] below it.
///
/// Each label used to shrink on its own, so a page of names came out in four or
/// five sizes and read as a mistake. The group takes the size its tightest name
/// needs and starts every label there. [floor] stops one very long name from
/// shrinking the whole page: past it, that name alone goes smaller.
class FitLabelGroup extends InheritedWidget {
  const FitLabelGroup({super.key, required this.size, required super.child});

  /// The shared size, before the phone's font scaling. Null leaves each label
  /// to itself.
  final double? size;

  static const floor = 10.0;

  static double? _sizeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FitLabelGroup>()?.size;

  /// The size [names] share in cells [width] wide.
  static double sizeFor(
    BuildContext context,
    Iterable<String> names, {
    required TextStyle style,
    required double width,
    required int maxLines,
  }) {
    final drawn = DefaultTextStyle.of(context).style.merge(style);
    final scaler = TextCaps.namesOf(context);
    final direction = Directionality.of(context);
    final least = math.min(floor, drawn.fontSize ?? 14);
    var size = drawn.fontSize ?? 14;
    for (final name in names) {
      if (size <= least) break;
      // Measured from the running size, so a name that already fits costs one
      // look and only a tighter one is stepped down.
      size = FitLabel.sizeFor(
        name,
        style: drawn.copyWith(fontSize: size),
        width: width,
        scaler: scaler,
        direction: direction,
        maxLines: maxLines,
        minFontSize: least,
      );
    }
    return size;
  }

  @override
  bool updateShouldNotify(FitLabelGroup old) => old.size != size;
}
