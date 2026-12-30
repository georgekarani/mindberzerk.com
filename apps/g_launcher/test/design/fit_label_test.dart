import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:g_launcher/design/components/fit_label.dart';
import 'package:g_launcher/design/text_caps.dart';

/// The test font draws every glyph as a square as wide as the font size, so a
/// five-letter word at 10 is 50 wide.
void main() {
  const style = TextStyle(fontSize: 12, height: 1.25);

  Widget host(Widget child, {double scale = 1}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Center(child: child),
        ),
      );

  Text drawn(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text));

  testWidgets('a tight name shrinks and never ends in an ellipsis', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const SizedBox(width: 50, child: FitLabel('Phone', style: style))),
    );
    final text = drawn(tester, 'Phone');
    expect(text.style!.fontSize, 10);
    expect(text.overflow, TextOverflow.clip);
  });

  testWidgets('every name in a group is drawn at one size', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 50,
          child: Builder(
            builder: (context) => FitLabelGroup(
              size: FitLabelGroup.sizeFor(
                context,
                const ['Maps', 'Phone'],
                style: style,
                width: 50,
                maxLines: 2,
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FitLabel('Maps', style: style, maxLines: 2),
                  FitLabel('Phone', style: style, maxLines: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(drawn(tester, 'Maps').style!.fontSize, 10);
    expect(drawn(tester, 'Phone').style!.fontSize, 10);
  });

  testWidgets('one very long name does not shrink the rest past the floor', (
    tester,
  ) async {
    late double size;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            size = FitLabelGroup.sizeFor(
              context,
              const ['Maps', 'Extraordinarily'],
              style: style,
              width: 50,
              maxLines: 2,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(size, FitLabelGroup.floor);
  });

  testWidgets('names stop growing at the cap', (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(width: 200, child: FitLabel('Maps', style: style)),
        scale: 2,
      ),
    );
    expect(
      drawn(tester, 'Maps').textScaler!.scale(100),
      moreOrLessEquals(100 * TextCaps.names),
    );
  });

  testWidgets('a joined-up name breaks at a capital, not mid-word',
      (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          // Room for "KenyaHomes" and the soft break beside it, which the test
          // font draws as wide as a letter. Real fonts give it no width.
          width: 115,
          child: FitLabel('KenyaHomesHub', style: style, maxLines: 2),
        ),
      ),
    );
    final text = tester.widget<Text>(find.byType(Text));
    expect(text.data, 'Kenya\u200BHomes\u200BHub');
    expect(text.semanticsLabel, 'KenyaHomesHub');
    expect(text.style!.fontSize, greaterThan(9));
  });

  testWidgets('a joined-up name that fits by shrinking stays whole',
      (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 70,
          child: FitLabel('YouTube', style: style, maxLines: 2),
        ),
      ),
    );
    expect(drawn(tester, 'YouTube').style!.fontSize, 10);
  });
}
