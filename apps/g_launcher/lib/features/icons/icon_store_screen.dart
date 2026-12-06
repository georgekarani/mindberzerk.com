/// The icon store: icon themes sold by style, each shown with this phone's
/// own apps.
///
/// Settings > Icons keeps what configures icons (theme, shape, size, packs
/// from Play); this screen is only for choosing and buying a style.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/billing/entitlements.dart';
import '../../data/cdn/pack_repository.dart';
import '../../design/components/components.dart';
import '../../engine/effective_theme.dart';
import '../../platform/pack_api.g.dart';
import '../themes/theme_catalog.dart' show CardStatus;
import 'icon_family_page.dart';
import 'icon_pack_actions.dart';
import 'icon_preview.dart';
import 'icon_styles_page.dart';
import 'studio_styles.dart';
import 'icon_store_model.dart';
import 'icon_store_widgets.dart';
import 'icon_theme_screen.dart' show packCoverageProvider;

/// The store's filters. Local to the screen, so reopening starts at All.
enum _Tab {
  all('icons.tab.all'),
  line('icons.tab.line'),
  linux('icons.tab.linux'),
  yours('icons.tab.yours');

  const _Tab(this.key);
  final String key;
}

class IconStoreScreen extends ConsumerStatefulWidget {
  const IconStoreScreen({super.key});

  @override
  ConsumerState<IconStoreScreen> createState() => _IconStoreScreenState();
}

class _IconStoreScreenState extends ConsumerState<IconStoreScreen> {
  _Tab _tab = _Tab.all;

  @override
  Widget build(BuildContext context) {
    // The CDN check that runs once per app run, and prices from Play.
    ref.watch(catalogueRefreshProvider);
    ref.watch(ownedSkusProvider);

    final theme = ref.watch(effectiveThemeProvider).value;
    final families = ref.watch(iconFamiliesProvider);
    final d = ChromeScope.of(context);

    if (theme == null) return const ThemedScaffold(body: SizedBox.shrink());
    final actions = IconPackActions(context, ref, theme);

    bool yours(IconFamily f) => f.variants.any(
          (p) =>
              actions.isApplied(p) ||
              switch (actions.statusOf(p)) {
                CardStatus.bundled ||
                CardStatus.installed ||
                CardStatus.updateAvailable =>
                  true,
                _ => false,
              },
        );

    bool shown(IconFamily f) => switch (_tab) {
          _Tab.all => true,
          _Tab.line => f.kind == IconSetKind.line,
          _Tab.linux => f.kind == IconSetKind.linux,
          _Tab.yours => yours(f),
        };

    final visible = [
      for (final f in families)
        if (shown(f)) f,
    ];

    return ThemedScaffold(
      body: RefreshIndicator(
        color: d.colors.accent,
        backgroundColor: d.colors.line,
        onRefresh: () => ref.read(packActionsProvider).refresh(),
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.viewPaddingOf(context).top,
            bottom: 28 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            const _Back(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
              child: Text(
                context.t('icons.store.title'),
                style: d.text.display,
              ),
            ),
            _Tabs(current: _tab, onPick: (t) => setState(() => _tab = t)),
            // Original first: the way back to every app's own icon, which no
            // pack card can offer because it is the absence of a pack.
            if (_tab == _Tab.all || (_tab == _Tab.yours && actions.isOriginal))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: _OriginalCard(actions: actions),
              ),
            if (_tab == _Tab.all ||
                (_tab == _Tab.yours && theme.prefs.iconStudioStyle != null))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _StudioCard(worn: theme.prefs.iconStudioStyle != null),
              ),
            if (visible.isEmpty && !(_tab == _Tab.yours && actions.isOriginal))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 28),
                child: Text(
                  context.t('icons.store.empty'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: d.colors.textMuted, fontSize: 12.5),
                ),
              ),
            for (final kind in IconSetKind.values)
              if (visible.any((f) => f.kind == kind)) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                  child: Text(
                    context.t(switch (kind) {
                      IconSetKind.line => 'icons.tab.line',
                      IconSetKind.linux => 'icons.tab.linux',
                    }),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: d.colors.textMuted,
                    ),
                  ),
                ),
                for (final f in visible)
                  if (f.kind == kind)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: _FamilyCard(family: f, actions: actions),
                    ),
              ],
          ],
        ),
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back();

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: Icon(Icons.arrow_back, color: c.text),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.current, required this.onPick});

  final _Tab current;
  final ValueChanged<_Tab> onPick;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          for (final t in _Tab.values) ...[
            if (t != _Tab.values.first) const SizedBox(width: 6),
            Material(
              color: t == current ? c.text : c.surface,
              borderRadius: BorderRadius.circular(999),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onPick(t),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Text(
                    context.t(t.key),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          t == current ? FontWeight.w600 : FontWeight.w400,
                      color: t == current ? c.bg : c.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Whether native has [family]'s geometry loaded, so it can draw it live.
bool _wornGeometry(IconPackActions actions, IconFamily family) {
  final worn = actions.appliedLine;
  return worn != null && brandFamilyOf(worn) == family.id;
}

/// One style: ten of your apps drawn in it, its name, and one action.
class _FamilyCard extends ConsumerWidget {
  const _FamilyCard({required this.family, required this.actions});

  final IconFamily family;
  final IconPackActions actions;

  /// The variant the card speaks for: the one being worn, else the distro's
  /// own colour, else the first.
  PackInfo _lead() {
    for (final p in family.variants) {
      if (actions.isApplied(p) || actions.isUnderStyle(p)) return p;
    }
    for (final p in family.variants) {
      if (p.packId == actions.distroPack) return p;
    }
    return family.variants.first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final lead = _lead();
    final status = actions.statusOf(lead);
    final applied = family.variants.any(actions.isApplied);
    final progress = ref.watch(packProgressProvider)[lead.packId];
    final coverage = ref.watch(packCoverageProvider(lead.packId)).value;

    final worn = ref.watch(effectiveThemeProvider).value?.prefs.iconStudioStyle;
    final underStyle = actions.isUnderStyle(lead)
        ? studioStyleIn(ref.watch(studioStylesProvider), worn)?.label(ref)
        : null;

    final subtitle = underStyle != null
        ? context.t('icons.underStyle', {'name': underStyle})
        : family.kind == IconSetKind.line
            ? context.t('icons.colourCount', {'n': '${family.variants.length}'})
            : coverage != null && coverage.total > 0
                ? context.t('icons.coveredOfTotalApps', {
                    'covered': '${coverage.covered.clamp(0, coverage.total)}',
                    'total': '${coverage.total}',
                  })
                : lead.summary;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => IconFamilyPage(familyId: family.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              FamilyIcons(
                family: family,
                variant: lead,
                count: 10,
                columns: 5,
                size: 36,
                liveGeometry: _wornGeometry(actions, family),
              ),
              if (progress != null) ...[
                const SizedBox(height: 10),
                ThemedProgress.linear(value: progress <= 0 ? null : progress),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          family.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: c.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (applied)
                    const AppliedMark()
                  else if (packActionLabel(context, ref, lead, status)
                      case final label?)
                    StorePill(label, filled: status == CardStatus.locked),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every app with its own icon. Applied in one tap, because there is nothing
/// to download and nothing to buy.
class _OriginalCard extends ConsumerWidget {
  const _OriginalCard({required this.actions});

  final IconPackActions actions;

  static const _count = 10;
  static const _size = 36.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final icons = ref
            .watch(
              generatedIconPreviewProvider((
                sizePx: (_size * dpr).round(),
                count: _count,
              )),
            )
            .value ??
        const [];
    final applied = actions.isOriginal;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: applied ? null : actions.useOriginalIcons,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              GridView.count(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < _count; i++)
                    Center(
                      child: SizedBox.square(
                        dimension: _size,
                        child: i < icons.length && icons[i] != null
                            ? Image.memory(icons[i]!, fit: BoxFit.contain)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.t('icons.original'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (applied)
                    const AppliedMark()
                  else
                    StorePill(context.t('themes.apply')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Studio styles: five of your apps in Glass, and the way into every style.
class _StudioCard extends ConsumerWidget {
  const _StudioCard({required this.worn});

  /// A style is being worn on this distro.
  final bool worn;

  static const _size = 40.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final icons = ref
            .watch(studioPreviewProvider(
                (styleId: 'glass', sizePx: (_size * dpr).round(), count: 5)))
            .value ??
        const [];
    final unlocked = ref.watch(studioUnlockedProvider);
    final price = ref.watch(studioPriceProvider);

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const IconStylesPage()),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The accent behind the glass, so the card shows what glass is:
            // something the colour underneath comes through.
            Container(
              height: 96,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [c.accent, Color.lerp(c.accent, Colors.black, 0.6)!],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < 5; i++)
                    SizedBox.square(
                      dimension: _size,
                      child: i < icons.length && icons[i] != null
                          ? Image.memory(icons[i]!, fit: BoxFit.contain)
                          : null,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.t('icons.studio.title'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          // Worn: the look as one name, "Glass · Bold", so
                          // the line family under it is part of the design.
                          worn
                              ? ref.watch(studioLookLabelProvider) ?? ''
                              : context.t('icons.studio.count', {
                                  'n':
                                      '${ref.watch(studioStylesProvider).length}'
                                }),
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (worn)
                    const AppliedMark()
                  else if (!unlocked && price != null)
                    StorePill(price, filled: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
