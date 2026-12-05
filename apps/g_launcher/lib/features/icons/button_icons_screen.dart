/// Settings > Icons > Button icons: what the launcher's own buttons wear.
///
/// Free, and for every distro. Each choice is saved the moment it is tapped,
/// so the desktop behind the sheet is the preview.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/single_flight_picker.dart';
import '../../data/prefs/chrome_icons.dart';
import '../../data/prefs/prefs_repository.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import '../settings/settings_rows.dart';
import 'chrome_icon.dart';

/// Each slot's name key and the glyph the distro draws there by default.
const _slots = <String, (String, IconData)>{
  ChromeIcons.appGrid: ('icons.button.appGrid', Icons.apps_rounded),
  ChromeIcons.activities: ('home.activities', Icons.grid_view_rounded),
  ChromeIcons.menu: ('icons.button.menu', Icons.menu_rounded),
  ChromeIcons.quickSettings: ('gestures.quickSettings', Icons.tune),
};

class ButtonIconsScreen extends ConsumerWidget {
  const ButtonIconsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) {
      return ThemedScaffold(
        title: context.t('icons.buttonIcons'),
        body: const SizedBox.shrink(),
      );
    }
    final chosen = theme.prefs.chromeIcons;

    return ThemedScaffold(
      title: context.t('icons.buttonIcons'),
      settingsLook: true,
      body: ListView(
        padding: EdgeInsets.only(
          top: 8,
          bottom: 28 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          SettingsGroup(
            label: context.t('icons.buttonIcons'),
            rows: [
              for (final MapEntry(key: slot, value: (nameKey, glyph))
                  in _slots.entries)
                FilterRow(
                  ['button', 'icon', context.t(nameKey)],
                  SettingsRow(
                    icon:
                        chromeGlyphs[ChromeIcons.parse(chosen[slot])?.glyph] ??
                            glyph,
                    title: context.t(nameKey),
                    trailing: ValueLabel(
                      context.t(
                        chosen.containsKey(slot)
                            ? 'icons.button.custom'
                            : 'icons.button.default',
                      ),
                    ),
                    onTap: () => _showPicker(context, slot, nameKey),
                  ),
                ),
            ],
          ),
          if (chosen.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: ThemedButton(
                  kind: ThemedButtonKind.text,
                  label: context.t('icons.button.resetAll'),
                  onPressed: () => ref
                      .read(prefsProvider(theme.spec.id).notifier)
                      .edit(ChromeIcons.resetAll),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static Future<void> _showPicker(
    BuildContext context,
    String slot,
    String nameKey,
  ) =>
      showLookSheet(
        context,
        title: context.t(nameKey),
        builder: (_) => _Picker(slot: slot),
      );
}

/// The sheet's body. Reads prefs itself, because the sheet is a new route and
/// must redraw as each choice is saved.
class _Picker extends ConsumerWidget {
  const _Picker({required this.slot});

  final String slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(effectiveThemeProvider).value;
    if (theme == null) return const SizedBox.shrink();
    final d = ChromeScope.of(context);
    final c = d.colors;
    final current = ChromeIcons.parse(theme.prefs.chromeIcons[slot]);
    final glyph = current?.glyph ?? 'grid';
    final notifier = ref.read(prefsProvider(theme.spec.id).notifier);

    Future<void> save(String? choice) {
      HapticFeedback.selectionClick();
      return notifier.edit((p) => ChromeIcons.set(p, slot, choice));
    }

    Widget label(String key) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 10),
          child: Text(
            context.t(key),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textMuted,
            ),
          ),
        );

    Widget cell({
      required bool selected,
      required VoidCallback onTap,
      required Widget child,
      String? semantics,
    }) =>
        Semantics(
          button: true,
          selected: selected,
          label: semantics,
          child: Material(
            color: selected ? c.accent : c.surface,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(height: 52, child: Center(child: child)),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cell(
          selected: current == null,
          onTap: () => save(null),
          child: Text(
            context.t('icons.button.default'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: current == null ? c.onAccent : c.text,
            ),
          ),
        ),
        label('icons.button.glyph'),
        GridView.count(
          crossAxisCount: 6,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final MapEntry(key: id, value: data) in chromeGlyphs.entries)
              cell(
                selected: current?.glyph == id,
                semantics: id,
                onTap: () => save(ChromeIcons.glyph(id, plate: current?.plate)),
                child: Icon(
                  data,
                  size: 22,
                  color: current?.glyph == id ? c.onAccent : c.text,
                ),
              ),
          ],
        ),
        label('icons.button.plate'),
        Row(
          children: [
            for (final plate in ChromePlate.all) ...[
              if (plate != ChromePlate.all.first) const SizedBox(width: 8),
              Expanded(
                child: cell(
                  selected: current?.glyph != null && current?.plate == plate,
                  semantics: plate,
                  onTap: () => save(ChromeIcons.glyph(glyph, plate: plate)),
                  child: ChromeIconView(
                    choice: ChromeIconChoice(glyph: glyph, plate: plate),
                    size: 20,
                    color: c.text,
                    accent: c.accent,
                    fallback: const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ],
        ),
        label('icons.button.photo'),
        cell(
          selected: current?.isImage ?? false,
          onTap: () async {
            final path = await _pickPhoto(slot);
            if (path != null) await save(ChromeIcons.image(path));
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_outlined, size: 20, color: c.text),
              const SizedBox(width: 8),
              Text(
                context.t('icons.button.choosePhoto'),
                style: TextStyle(fontSize: 14, color: c.text),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Copy a picked photo into this app's own files under a fresh name, so a
  /// later photo for the same button never shows the cached earlier one.
  static Future<String?> _pickPhoto(String slot) async {
    final picked = await SingleFlightPicker.pickImage();
    if (picked == null) return null;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/chrome_icons');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final path = '${dir.path}/${slot}_${DateTime.now().millisecondsSinceEpoch}';
    await picked.saveTo(path);
    return path;
  }
}
