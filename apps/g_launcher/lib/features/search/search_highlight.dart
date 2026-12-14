import 'package:flutter/widgets.dart';

import '../../data/search/search_text.dart';
import '../../engine/effective_theme.dart';
import '../../engine/theme_spec.dart' show ShellKind;

/// How a drawer marks the letters you typed in a result's name.
enum HighlightMode {
  /// The distro's accent and heavier: GNOME, One UI-like and Pop drawers.
  accent,

  /// Heavier in the name's own colour: Plasma and Xfce mark a match in bold
  /// and keep the accent for the selected row.
  bold,
}

/// The mode a distro's own launcher uses. Plasma's Kickoff and Kicker,
/// Cinnamon's menu and Xfce's Whisker Menu bold the match; everything else
/// lights it in the accent. Terminal palettes paint their own (see
/// `tiling_launcher.dart`) and never read this.
HighlightMode highlightModeFor(EffectiveTheme theme) {
  const boldDrawers = {'whisker', 'cinnamon', 'kicker'};
  if (boldDrawers.contains(theme.appDrawer)) return HighlightMode.bold;
  // Plasma with no drawer override opens Kickoff (see ShellDrawer).
  const overrides = {'tools', 'card', 'zorin', 'query', 'library'};
  if (theme.shell == ShellKind.plasma && !overrides.contains(theme.appDrawer)) {
    return HighlightMode.bold;
  }
  return HighlightMode.accent;
}

/// The query a drawer is filtering by, for every name drawn below it.
///
/// ALWAYS MOUNTED by the drawers that use it, with an empty query while
/// nobody is typing: wrapping only while searching would change the tree's
/// shape on the first letter and rebuild the list's scroll state with it.
class SearchHighlight extends InheritedWidget {
  SearchHighlight({
    super.key,
    required EffectiveTheme theme,
    required String query,
    required super.child,
  })  : query = query.trim(),
        mode = highlightModeFor(theme),
        accent = theme.palette.accent;

  final String query;
  final HighlightMode mode;
  final Color accent;

  static SearchHighlight? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SearchHighlight>();

  @override
  bool updateShouldNotify(SearchHighlight old) =>
      old.query != query || old.mode != mode || old.accent != accent;
}

/// [text] as spans with the matched letters lit, under the nearest
/// [SearchHighlight]; one plain span when there is nothing to light.
List<InlineSpan> highlightSpans(BuildContext context, String text) {
  final scope = SearchHighlight.of(context);
  if (scope == null || scope.query.isEmpty) return [TextSpan(text: text)];
  final ranges = SearchText.matchRanges(text, scope.query);
  if (ranges.isEmpty) return [TextSpan(text: text)];

  final lit = switch (scope.mode) {
    HighlightMode.accent => TextStyle(color: scope.accent, fontWeight: FontWeight.w800),
    HighlightMode.bold => const TextStyle(fontWeight: FontWeight.w800),
  };
  final spans = <InlineSpan>[];
  var i = 0;
  for (final (start, end) in ranges) {
    if (start > i) spans.add(TextSpan(text: text.substring(i, start)));
    spans.add(TextSpan(text: text.substring(start, end), style: lit));
    i = end;
  }
  if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
  return spans;
}

/// A drop-in for `Text(name, ...)` on a result row: the same arguments, the
/// typed letters lit while a [SearchHighlight] above has a query.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: highlightSpans(context, text)),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
      );
}
