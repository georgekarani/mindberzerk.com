import 'package:flutter/material.dart';

import 'buttons.dart';
import 'content_sheet.dart';
import 'motion.dart';
import 'theme.dart';
import 'tokens.dart';

/// Presents a sheet with a grabber that rises from the bottom.
///
/// The sheet sizes to its content up to 90 percent of the screen and is
/// dismissed by drag, back or the scrim.
Future<T?> presentSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final GDesignTheme g = GDesignTheme.of(context);
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: g.card,
    barrierColor: g.scrim,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(GDesign.sheetRadius),
      ),
    ),
    sheetAnimationStyle: AnimationStyle(
      curve: Springs.standardCurve,
      duration: GDesign.motion(context, Springs.standardCurve.settle),
      reverseDuration: GDesign.motion(context, GDesign.normal),
    ),
    builder: (BuildContext sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SheetHandle(),
          Flexible(child: builder(sheetContext)),
        ],
      ),
    ),
  );
}

/// Asks before something that cannot be undone. Replaces AlertDialog.
///
/// The action is the full-width primary button, the safe choice sits under
/// it. Resolves to true only when the action was tapped. Every string is
/// passed in so the caller can translate it.
Future<bool> showConfirmSheet({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = true,
}) async {
  final bool? answer = await presentSheet<bool>(
    context: context,
    builder: (BuildContext sheetContext) {
      final GDesignTheme g = GDesignTheme.of(sheetContext);
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          GDesign.gutter,
          GDesign.space8,
          GDesign.gutter,
          GDesign.space16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(header: true, child: Text(title, style: g.title2())),
            const SizedBox(height: GDesign.space8),
            Text(message, style: g.body(color: g.muted)),
            const SizedBox(height: GDesign.space24),
            PrimaryButton(
              label: confirmLabel,
              destructive: destructive,
              // No haptic here: the delete itself plays it when it lands.
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            const SizedBox(height: GDesign.space8),
            SecondaryButton(
              label: cancelLabel,
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      );
    },
  );
  return answer ?? false;
}
