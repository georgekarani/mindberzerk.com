/// Settings › Desktop › Status bar stickers.
///
/// A preview of the bar as the desktop will draw it, the switch, the packs,
/// and two choices: sticker size and which characters show. Rows follow the
/// distro's own settings look like every other sub page.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/prefs/prefs_repository.dart';
import '../../design/branded_message.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import '../icons/studio_styles.dart' show studioUnlockedProvider;
import '../settings/settings_rows.dart';
import 'custom_status_bar.dart';
import 'status_stickers.dart';

/// Open the page from a settings row.
void openStatusStickersPage(BuildContext context, EffectiveTheme theme) {
  final look = SettingsLookScope.of(context) ?? SettingsLook.forTheme(theme);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SettingsSubPage(
        title: context.t('statusStickers.title'),
        look: look,
        builder: (context, ref, theme) =>
            statusStickerRows(context, ref, theme, look),
      ),
    ),
  );
}

List<Widget> statusStickerRows(
  BuildContext context,
  WidgetRef ref,
  EffectiveTheme theme,
  SettingsLook look,
) {
  final prefs = ref.watch(stickerPrefsProvider).value ?? const StickerPrefs();
  final cat =
      ref.watch(stickerCatalogueProvider).value ?? StickerCatalogue.empty;
  final studio = ref.watch(studioUnlockedProvider);
  final notifier = ref.read(stickerPrefsProvider.notifier);
  final worn = wornPack(cat, prefs, themeId: theme.spec.id, studio: studio);
  final today = DateTime.now();
  final shown = [
    for (final p in cat.packs)
      if (p.liveOn(DateTime(today.year, today.month, today.day))) p,
  ];

  return [
    // Fetches the signed list once per visit. Renders nothing.
    const _RefreshOnOpen(),
    if (worn != null) _Preview(theme: theme, pack: worn, prefs: prefs),
    SettingsGroup(
      label: context.t('statusStickers.title'),
      rows: [
        FilterRow(
          const ['status bar', 'stickers', 'battery', 'emoji'],
          SettingsToggleRow(
            icon: Icons.emoji_emotions_outlined,
            accent: true,
            title: context.t('statusStickers.custom'),
            // A distro whose panel owns the top row has no Android bar to
            // replace. The switch stays visible and inert, with the reason,
            // and the row below hands the row back to Android.
            subtitle: theme.statusBar
                ? null
                : context
                    .t('statusStickers.needsBar', {'name': theme.spec.name}),
            enabled: theme.statusBar && shown.isNotEmpty,
            value: prefs.enabled && theme.statusBar,
            onChanged: (v) =>
                unawaited(notifier.set(prefs.copyWith(enabled: v))),
          ),
        ),
        if (!theme.statusBar)
          FilterRow(
            const ['status bar'],
            SettingsRow(
              icon: Icons.smartphone_outlined,
              title: context.t('statusStickers.showBar'),
              trailing: const Chevron(),
              onTap: () => ref
                  .read(prefsProvider(theme.spec.id).notifier)
                  .edit((p) => p.copyWith(statusBar: true)),
            ),
          ),
        if (shown.isEmpty)
          FilterRow(
            const [],
            SettingsRow(
              icon: Icons.cloud_off_outlined,
              title: context.t('statusStickers.none'),
              trailing: const SizedBox.shrink(),
            ),
          ),
      ],
    ),
    if (shown.isNotEmpty) ...[
      ThemedSectionHeader(context.t('statusStickers.packs')),
      _PackGrid(
        packs: shown,
        wornId: worn?.id,
        studio: studio,
        onPick: (p) => unawaited(
            notifier.set(prefs.copyWith(packId: p.id, enabled: true))),
      ),
      SettingsGroup(
        label: context.t('statusStickers.stickers'),
        rows: [
          FilterRow(
            const ['size', 'sticker'],
            LookSlider(
              look: look,
              label: context.t('statusStickers.size'),
              value: prefs.size,
              min: StickerPrefs.minSize,
              max: StickerPrefs.maxSize,
              divisions:
                  ((StickerPrefs.maxSize - StickerPrefs.minSize) / 2).round(),
              format: (v) => '${v.round()}',
              onChanged: (v) =>
                  unawaited(notifier.set(prefs.copyWith(size: v))),
            ),
          ),
          FilterRow(
            const ['characters', 'buddy', 'rider'],
            LookValueRow(
              look: look,
              title: context.t('statusStickers.characters'),
              value: context.t('statusStickers.${prefs.characters}'),
              onTap: () {
                const all = StickerCharacters.all;
                final next =
                    all[(all.indexOf(prefs.characters) + 1) % all.length];
                unawaited(notifier.set(prefs.copyWith(characters: next)));
              },
            ),
          ),
        ],
      ),
    ],
  ];
}

class _RefreshOnOpen extends ConsumerStatefulWidget {
  const _RefreshOnOpen();

  @override
  ConsumerState<_RefreshOnOpen> createState() => _RefreshOnOpenState();
}

class _RefreshOnOpenState extends ConsumerState<_RefreshOnOpen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(stickerCatalogueProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The bar on the distro's own dark base, at the height the desktop will use.
class _Preview extends StatelessWidget {
  const _Preview(
      {required this.theme, required this.pack, required this.prefs});

  final EffectiveTheme theme;
  final StickerPack pack;
  final StickerPrefs prefs;

  @override
  Widget build(BuildContext context) {
    final height = customBarHeight(
        system: 28, sticker: prefs.size, rider: prefs.showRider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ColoredBox(
          color: theme.spec.palette.bgBottom,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: SizedBox(
              height: height,
              child: CustomStatusBar(pack: pack, prefs: prefs),
            ),
          ),
        ),
      ),
    );
  }
}

class _PackGrid extends StatelessWidget {
  const _PackGrid({
    required this.packs,
    required this.wornId,
    required this.studio,
    required this.onPick,
  });

  final List<StickerPack> packs;
  final String? wornId;
  final bool studio;
  final ValueChanged<StickerPack> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: GridView.count(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final p in packs)
            _PackTile(
              pack: p,
              selected: p.id == wornId,
              locked: !p.free && !studio,
              onTap: () {
                HapticFeedback.selectionClick();
                if (!p.free && !studio) {
                  context.showMessage(context.t('statusStickers.studioOnly'));
                  return;
                }
                onPick(p);
              },
            ),
        ],
      ),
    );
  }
}

class _PackTile extends ConsumerWidget {
  const _PackTile({
    required this.pack,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final StickerPack pack;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ChromeScope.of(context);
    final c = d.colors;
    final folder = ref.watch(stickerFilesProvider(pack.id)).value;
    final art = folder == null ? null : pack.fileIn(folder, StickerRole.rider);
    final name = pack.name(Localizations.localeOf(context).languageCode);

    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Material(
        color: c.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          // theme-exempt: no ring on an unselected tile
          side: BorderSide(
              color: selected ? c.accent : Colors.transparent, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Stack(
            children: [
              Center(
                child: art == null
                    ? Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                            color: pack.accent, shape: BoxShape.circle),
                      )
                    : StickerImage(path: art, size: 40),
              ),
              if (locked)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Icon(Icons.lock_outline, size: 14, color: c.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
