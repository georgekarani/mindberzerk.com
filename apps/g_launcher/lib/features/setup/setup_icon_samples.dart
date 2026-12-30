import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/app_repository.dart';
import '../../engine/effective_theme.dart';
import '../../platform/launcher_api.g.dart' show AppEntry;
import '../icons/icon_preview.dart';

/// Generic shapes for a distro set that is not on the phone yet. A line pack
/// draws its OWN outline of a messaging app, so recolouring the installed
/// artwork would be a more convincing wrong answer.
const setupSampleGlyphs = <IconData>[
  Icons.chat_bubble_outline,
  Icons.photo_camera_outlined,
  Icons.public,
  Icons.music_note_outlined,
  Icons.mail_outline,
  Icons.place_outlined,
  Icons.calendar_today_outlined,
  Icons.shopping_bag_outlined,
];

/// The first [count] apps on this phone in their own artwork, with no pack over
/// them. Not `AppIcon`: that draws the applied style, which on a phone that
/// already has the distro set would make both choices look the same.
final setupOwnIconsProvider =
    FutureProvider.family<List<Uint8List?>, ({int sizePx, int count})>((
  ref,
  key,
) async {
  final apps = ref.watch(appListProvider).asData?.value ?? const <AppEntry>[];
  if (apps.isEmpty) return const [];
  try {
    return await ref.read(launcherHostApiProvider).previewGeneratedIcons([
      for (final a in apps.take(key.count)) a.componentKey,
    ], key.sizePx);
  } catch (_) {
    // No bridge, as in a widget test. The strip draws nothing.
    return const [];
  }
});

/// Five icons in one style: what a choice on the Icons sheet looks like, in
/// place of a line describing it.
class SetupIconSamples extends ConsumerWidget {
  const SetupIconSamples({
    super.key,
    required this.theme,
    required this.distro,
  });

  final EffectiveTheme theme;

  /// The distro's own set, or each app's own artwork.
  final bool distro;

  static const _count = 5;
  static const _size = 40.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sizePx = (_size * MediaQuery.devicePixelRatioOf(context)).round();
    final p = theme.palette;
    final shot = distro
        ? ref.watch(
            iconPreviewProvider((
              tint: previewHexOf(p.accent),
              sizePx: sizePx,
              count: _count,
            )),
          )
        : ref.watch(setupOwnIconsProvider((sizePx: sizePx, count: _count)));
    final drawn = [
      for (final b in shot.value ?? const <Uint8List?>[])
        if (b != null) b,
    ];
    final radius = _size * theme.icons.cornerRadius.clamp(0.0, 0.5).toDouble();

    // Wrap, so a narrow phone drops an icon to a second line instead of
    // overflowing. The row's words already say what these are.
    return ExcludeSemantics(
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          for (var i = 0; i < _count; i++)
            SizedBox.square(
              dimension: _size,
              child: i < drawn.length
                  ? Image.memory(
                      drawn[i],
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    )
                  : distro
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.bgTop,
                            borderRadius: BorderRadius.circular(radius),
                          ),
                          child: Icon(
                            setupSampleGlyphs[i],
                            size: _size * 0.58,
                            color: p.accent,
                          ),
                        )
                      : null,
            ),
        ],
      ),
    );
  }
}
