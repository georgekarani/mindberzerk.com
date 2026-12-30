/// The page a card opens before you pay for it.
///
/// ─── WHY THE LIST COULD NOT CARRY THIS ──────────────────────────────────────
///
/// A storefront card is a picture, a name, two rows and a strip of chips, and
/// that is already the most a list item can hold before fifteen of them become
/// a scroll nobody finishes. What it has to leave out is everything a person
/// actually wants before spending money: the rest of the feature rows, which of
/// them the free settings could reproduce anyway, what is in the download, and
/// what the purchase covers.
///
/// ─── IT IS REACHED FROM TWO STATES, NOT FIVE ────────────────────────────────
///
/// Only `locked` and `available` cards open this. Everything already on the
/// device keeps its one-tap apply, because switching distros is the frequent
/// action on that screen and growing it a tap to accommodate the rare one would
/// be the wrong trade. See `tapCard` in `themes_screen.dart`.
///
/// A consequence worth knowing while testing: on a device where every distro is
/// installed, nothing routes here at all.
///
/// ─── IT RUNS THE ACTION IN PLACE, AND IT USED TO POP FIRST ──────────────────
///
/// This page took the flow as an `onAction` callback and called
/// `Navigator.pop()` before invoking it, so that the storefront's messages
/// would land on a visible screen. The cost was the thing a review reported:
/// you read the page, decide to buy, tap, and are thrown back to the list
/// before Play's sheet arrives. On a slow payment method the two look
/// unrelated — the page vanished, and some time later a sheet appeared over
/// something else.
///
/// `runThemeCardAction` now takes a context, so this page passes its own and
/// stays where it is. There is still exactly one copy of the flow, which was
/// the whole reason for the callback; only the navigation side effect is gone.
///
/// The page WATCHES the catalogue, so the button relabels itself under the
/// user's thumb: Buy becomes Get becomes Apply as the purchase and the download
/// land, with no navigation at all.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_launcher/i18n/i18n.dart';

import '../../data/billing/bundle_offer.dart';
import '../../data/billing/entitlements.dart';
import '../../data/billing/trials.dart';
import '../../data/cdn/pack_repository.dart';
import '../../design/components/components.dart';
import '../../design/device_preview.dart';
import 'store_preview.dart';
import 'store_shots.dart';
import 'theme_actions.dart';
import 'theme_catalog.dart';
import 'theme_peek.dart';
import 'themes_screen.dart';

class ThemeDetailScreen extends ConsumerWidget {
  const ThemeDetailScreen({super.key, required this.packId});

  /// The card's [ThemeCard.packIdOrSpec], not its `id`.
  ///
  /// The two differ on the bundled distros ('ubuntu' against 'ubuntu-24-04')
  /// and the pack pipeline knows only the second, so keying this page on `id`
  /// would look right and find nothing the moment a floor card reached it.
  final String packId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ChromeScope.of(context);
    d.colors;

    // WATCHED, so the page follows the catalogue rather than a snapshot taken
    // when it opened. A purchase completing invalidates `catalogueProvider`,
    // and this page is the screen the user is looking at when that happens: it
    // has to stop saying Buy.
    // ─── .value, NOT asData ───────────────────────────────────────────────
    //
    // `asData` is null while the provider is reloading, even though that state
    // carries the previous value. Every pack install invalidates the catalogue,
    // so mid-refresh this page found no matching card and rendered "no longer
    // in the catalogue" at somebody who was about to pay.
    final cards = ref.watch(themeCatalogProvider).value ?? const <ThemeCard>[];

    ThemeCard? found;
    for (final entry in cards) {
      if (entry.packIdOrSpec == packId) {
        found = entry;
        break;
      }
    }

    // AN EARLY RETURN, not a ternary around the whole body. `found` is a
    // reassigned local, and reading one inside the action closure below would
    // leave the rest of this method working with a nullable it has to bang at
    // every use. One final binding after the guard is promoted everywhere.
    if (found == null) {
      return ThemedScaffold(
        body: _Missing(top: MediaQuery.viewPaddingOf(context).top),
      );
    }
    final card = found;

    // ─── A COLUMN, NOT ONE LIST ────────────────────────────────────────────
    //
    // The action used to be the last item in the ListView, which was fine while
    // the picture was 220dp. It is about half the screen now, so on every
    // distro with more than two feature rows the only button on the page starts
    // below the fold, and a store page whose Buy button has to be scrolled to
    // is a store page that loses the sale.
    //
    // So the scroller keeps everything that is READING material and the action
    // is pinned under it. That also fixes a smaller thing: the button no longer
    // moves as the catalogue fills in the contents table.
    return ThemedScaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                top: MediaQuery.viewPaddingOf(context).top,
                bottom: 8,
              ),
              children: [
                const _BackRow(),
                _Hero(card: card),
                _Title(card: card),
                ..._featureSection(
                  context,
                  title: context.t('themes.whatOnlyThisDistro'),
                  rows: [
                    for (final f in card.features)
                      if (f.exclusive) f,
                  ],
                  accented: true,
                ),
                ..._featureSection(
                  context,
                  title: context.t('themes.lookAndFeel'),
                  rows: [
                    for (final f in card.features)
                      if (!f.exclusive) f,
                  ],
                  accented: false,
                ),
                _Contents(card: card),
                if (card.status == CardStatus.locked) const _Terms(),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: _BuyArea(
              card: card,
              // NO POP. Play's sheet opens over this page, the messages land
              // here, and the button relabels itself as the catalogue changes.
              onTap: () => unawaited(runThemeCardAction(context, ref, card)),
            ),
          ),
        ],
      ),
    );
  }

  /// A titled block of feature rows, or nothing when there are none.
  ///
  /// ─── THE SPLIT IS THE PRICE ARGUMENT, MADE VISIBLE ────────────────────────
  ///
  /// [ThemeFeature.exclusive] has always decided which two rows the card shows,
  /// and it was invisible to the person reading it: an exclusive row and a
  /// palette row looked identical. Here they are separated and labelled, so
  /// "what only this distro does" is a heading with either something under it
  /// or nothing.
  ///
  /// A distro whose entire list is inexclusive therefore renders a page with no
  /// first block, which is exactly what it should look like. If that distro is
  /// also paid, the page is saying so plainly, and the fix is to build
  /// something rather than to word it better.
  List<Widget> _featureSection(
    BuildContext context, {
    required String title,
    required List<ThemeFeature> rows,
    required bool accented,
  }) {
    if (rows.isEmpty) return const [];
    final c = ChromeScope.of(context).colors;

    return [
      _SectionHeading(title),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final f in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(top: 6, right: 8),
                      decoration: BoxDecoration(
                        // The accent marks the rows that cost money. A muted
                        // dot on the second block says the same thing its
                        // heading does without repeating the word.
                        color: accented ? c.accent : c.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${f.title}. ',
                              style: TextStyle(
                                color: c.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: f.body,
                              style: TextStyle(color: c.textMuted),
                            ),
                          ],
                        ),
                        // NO maxLines. The card truncates at two because it is
                        // a list item; this page has the room and truncating
                        // here would hide the half of the sentence that says
                        // what the thing actually does.
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pieces
// ─────────────────────────────────────────────────────────────────────────────

/// The picture, and the three views of it.
///
/// ─── ABOUT HALF THE SCREEN, AND WHY THAT IS NOT VANITY ──────────────────────
///
/// This was a 220dp box, which is a card with more pixels. The page exists
/// because a card cannot answer "what am I buying", and the honest answer to
/// that is a picture big enough to read: where the panel is, what is in it,
/// which edge the dock takes, how the icons are shaped. Half the viewport is
/// what makes those legible, and everything under it is a caption on the
/// picture rather than the other way round.
///
/// A FRACTION of the viewport rather than a constant, because a 220dp box is a
/// third of a small phone and a fifth of a large one, and this is the one
/// element on the page whose whole job is being big.
///
/// ─── THREE MODES, AND THEY ARE THE THREE THINGS A DISTRO CHANGES ───────────
///
/// Desktop, drawer, folder. [DevicePreviewMode] already had exactly these, and
/// they are not an arbitrary tour: the desktop is the panel and the dock, the
/// drawer is the grid and its density, and the folder is the sheet. A distro
/// that only differs in one of them is a distro whose page shows you that.
///
/// STATIC, not interactive. A tappable preview that opened the real drawer
/// would be the strongest sales tool on the page and is close to handing the
/// distro over for browsing, and it would be a second app drawer to keep
/// working.
class _Hero extends ConsumerStatefulWidget {
  const _Hero({required this.card});

  final ThemeCard card;

  @override
  ConsumerState<_Hero> createState() => _HeroState();
}

class _HeroState extends ConsumerState<_Hero> {
  DevicePreviewMode _mode = DevicePreviewMode.desktop;

  static final _modes = <(DevicePreviewMode, String)>[
    (DevicePreviewMode.desktop, tr('setup.page.desktop')),
    (DevicePreviewMode.drawer, tr('keys.drawer')),
    (DevicePreviewMode.folder, 'Folder'),
  ];

  @override
  Widget build(BuildContext context) {
    final card = widget.card;

    final peeked = ref
        .watch(
          peekedThemeProvider((
            packId: card.packIdOrSpec,
            version: card.remoteVersion,
          )),
        )
        .value;

    // 0..1 while this pack is downloading, null otherwise. Watched here rather
    // than in the action button so the bar and the button's disabled state come
    // from one read and cannot disagree by a frame.
    final progress = ref.watch(packProgressProvider)[card.packIdOrSpec];

    // Half the viewport, floored and capped. The floor stops a landscape or
    // split-screen window collapsing it to a strip; the cap stops a tablet
    // giving it the whole page.
    //
    // ─── IT IS A HEIGHT, AND THE PANE'S WIDTH FOLLOWS FROM IT ──────────────
    //
    // This used to be the whole box, full width, and `StorePreview` filled it:
    // 328 x 390 on an S22, an aspect of 1.0 against a device's 0.462, so the
    // hero stretched the wallpaper by 2.2x for the same reason the card
    // stretched it by 4.7. `PreviewStrip` now derives a device-shaped pane
    // from this height and centres it over the distro's gradient, so the
    // number below still decides how big the picture is and no longer decides
    // what shape a phone is.
    final height = (MediaQuery.sizeOf(context).height * 0.5).clamp(
      240.0,
      520.0,
    );

    final shots = ref
            .watch(
              storeShotsProvider((
                packId: card.packIdOrSpec,
                version: card.remoteVersion,
              )),
            )
            .value ??
        const <ImageProvider>[];

    // Real screenshots, full height and swiped, when the distro ships them.
    // The drawn preview and its mode strip remain for packs without them.
    if (shots.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Stack(
          children: [
            StoreShotPager(shots: shots, height: height),
            if (progress != null)
              Positioned(
                left: 16,
                right: 16,
                top: height - 3,
                child: ThemedProgress.linear(
                  value: progress <= 0 ? null : progress,
                  accent: card.preview.accent,
                ),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // The index preview until the peek lands, and for good if it
                  // never does. Same floor the card uses, same reason: a blank
                  // picture on a page asking for money is worse than a less
                  // specific one.
                  StorePreview(
                    card: card,
                    // ── ONE MODE, THE ONLY THING THIS PAGE CHANGES ────────
                    //
                    // A card passes nothing and gets all three panes. This
                    // page has a strip for choosing, so it passes the chosen
                    // one and gets a single large pane through the same widget
                    // and the same resolution. That is what keeps the picture
                    // on the card and the picture on the page it opens from
                    // drifting.
                    modes: [_mode],
                    fallback: ThemePreview(card.preview),
                  ),
                  // ── THE SAME BAR THE STOREFRONT CARD DRAWS ──────────────
                  //
                  // This page had none, so a tap on Get did nothing visible
                  // until a message arrived: the button is the largest thing on
                  // screen and it neither moved nor relabelled while a download
                  // ran. Pinned to the preview's bottom edge rather than put
                  // inside the button, so it sits in the same place on the
                  // card and on the page the card opens.
                  //
                  // Inside the ClipRRect, so the 16dp corners cut it.
                  if (progress != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ThemedProgress.linear(
                        value: progress <= 0 ? null : progress,
                        accent: card.preview.accent,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        // ─── THE STRIP ONLY EXISTS WHEN THERE IS SOMETHING TO SWITCH ───────
        //
        // `ThemePreview` draws one thing and has no drawer or folder to show,
        // so three tabs over it would be three tabs that do nothing. Hidden
        // rather than disabled: a control that cannot act should not be on the
        // screen at all, which is the same rule the storefront's trailing slot
        // follows for `requiresAppUpdate`.
        if (peeked != null)
          _ModeStrip(
            mode: _mode,
            modes: _modes,
            onPick: (m) => setState(() => _mode = m),
          ),
      ],
    );
  }
}

class _ModeStrip extends StatelessWidget {
  const _ModeStrip({
    required this.mode,
    required this.modes,
    required this.onPick,
  });

  final DevicePreviewMode mode;
  final List<(DevicePreviewMode, String)> modes;
  final ValueChanged<DevicePreviewMode> onPick;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (m, label) in modes) ...[
            if (m != modes.first.$1) const SizedBox(width: 6),
            Material(
              color: m == mode ? c.surface : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: BorderSide(color: m == mode ? c.accent : c.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onPick(m),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: m == mode ? FontWeight.w600 : FontWeight.w400,
                      color: m == mode ? c.text : c.textMuted,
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

class _BackRow extends StatelessWidget {
  const _BackRow();

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chevron_left, size: 20, color: c.textMuted),
                const SizedBox(width: 2),
                Text(
                  context.t('themes.distros'),
                  style: TextStyle(fontSize: 13.5, color: c.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.card});

  final ThemeCard card;

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.name, style: d.text.display),
          if (card.subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              card.subtitle,
              style: d.text.value.copyWith(
                fontSize: 12.5,
                color: d.colors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The contents table.
///
/// Every row is nullable and an absent value draws NO ROW, never a placeholder.
/// That is the same rule [ThemeCard.contentsChips] follows on the card and the
/// same one the rest of this app follows for nullable stats: a table reading
/// `Typeface  --` is worse than a table with three rows.
///
/// A pack that published none of the block therefore shows the download size
/// alone, which is the honest state of every pack in the catalogue until it is
/// republished.
class _Contents extends StatelessWidget {
  const _Contents({required this.card});

  final ThemeCard card;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[];

    if (card.subtitle.isNotEmpty) {
      rows.add((tr('setup.page.desktop'), card.subtitle));
    }

    final icons = card.iconPackTitle;
    if (icons != null && icons.isNotEmpty) {
      rows.add((tr('settings.iconPack'), icons));
    }

    final walls = card.wallpaperCount;
    // Zero IS printed here, unlike on the card. A chip reading "0 wallpapers"
    // is noise in a strip of three; a table row saying it is an answer to a
    // question the reader is deliberately looking down a list for.
    if (walls != null) rows.add((tr('settings.wallpapers'), '$walls'));

    final font = card.fontName;
    if (font != null && font.isNotEmpty) {
      rows.add((tr('themes.typeface'), font));
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    final d = ChromeScope.of(context);
    final c = d.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(tr('themes.whatYouGet')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              for (final (label, value) in rows)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: c.line)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(fontSize: 13, color: c.textMuted),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Text(
                          value,
                          textAlign: TextAlign.right,
                          style: d.text.value.copyWith(
                            fontSize: 12.5,
                            color: c.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What the money buys, on the only screen where that question is being asked.
///
/// Shown for a LOCKED card and nothing else. On a card the user already owns it
/// would be answering a question they settled by paying, and on a free distro
/// it would be describing a transaction that is not happening.
class _Terms extends StatelessWidget {
  const _Terms();

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(tr('themes.goodToKnow')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            context.t('themes.oneTimePurchaseYours'),
            style: TextStyle(fontSize: 12.5, height: 1.5, color: c.textMuted),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final d = ChromeScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
      child: Text(
        text,
        style: d.text.label.copyWith(fontSize: 11, letterSpacing: 0.7),
      ),
    );
  }
}

/// The pinned purchase area: the action, plus the bundle choice above it when
/// there is one to make.
///
/// The choice appears only for a LOCKED distro that the all-distros bundle
/// covers and that the buyer does not own the bundle for. Everywhere else this
/// is exactly the old single button.
///
/// ─── THE DEFAULT IS THE DISTRO ON SCREEN, NOT THE BUNDLE ────────────────────
///
/// Someone who opened Kali came to buy Kali. Pre-selecting the dearer option
/// would earn a few accidental upgrades and the refunds and reviews that follow
/// them; the bundle is offered first and highlighted, and the tap is theirs.
class _BuyArea extends ConsumerStatefulWidget {
  const _BuyArea({required this.card, required this.onTap});

  final ThemeCard card;
  final VoidCallback onTap;

  @override
  ConsumerState<_BuyArea> createState() => _BuyAreaState();
}

class _BuyAreaState extends ConsumerState<_BuyArea> {
  bool _bundle = false;

  @override
  void initState() {
    super.initState();
    // The server's latest word on this phone's trials, every time a distro
    // page opens: the switch in the panel may have changed since.
    unawaited(ref.read(trialProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final offer = ref.watch(allDistrosOfferProvider);
    final price = ref.watch(productPriceProvider(card.sku));
    final trial = ref.watch(trialProvider);
    final packId = card.packIdOrSpec;

    // ON TRIAL, native treats the pack as owned, so the card is not locked.
    // What Play says decides whether the person has actually bought it.
    final owned =
        ref.watch(ownedSkusProvider).asData?.value ?? const <String>{};
    final bought = card.sku != null &&
        (owned.contains(card.sku) || (offer?.owned ?? false));
    final trying = !bought && trial.tryingDistro(packId);
    final locked = card.status == CardStatus.locked;

    final body = _buyBody(
      card,
      offer,
      price,
      sellable: locked || trying,
      trying: trying,
    );

    final note = trying
        ? context.t('icons.trial.left', {
            'time': _timeLeft(context, trial.left(kDistroTrial)),
          })
        : locked && trial.distroTrialEnded(packId)
            ? context.t('themes.trial.ended', {'name': card.name})
            : null;
    final canTry = locked && card.sku != null && trial.canStart(kDistroTrial);
    if (note == null && !canTry && !trying) return body;

    final c = ChromeScope.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              note,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: c.textMuted),
            ),
          ),
        body,
        if (canTry || trying) ...[
          const SizedBox(height: 4),
          ThemedButton(
            label: trying
                ? context.t('themes.trial.back', {'name': _previousName(trial)})
                : trial.hours == 24
                    ? context.t('themes.trial.try', {'name': card.name})
                    : context.t('themes.trial.tryHours', {
                        'name': card.name,
                        'n': '${trial.hours}',
                      }),
            expand: true,
            kind: ThemedButtonKind.text,
            onPressed: () => unawaited(
              trying
                  ? endDistroTrialEarly(context, ref)
                  : startDistroTrial(context, ref, card),
            ),
          ),
        ],
      ],
    );
  }

  /// The name of the distro a trial goes back to, from the catalogue.
  /// Nothing chosen before the trial means the engine's floor, Ubuntu.
  String _previousName(TrialState trial) {
    final back = trial.distro?.previousThemeId;
    final cards = ref.watch(themeCatalogProvider).value ?? const <ThemeCard>[];
    for (final c in cards) {
      if (back != null && (c.specId == back || c.id == back)) return c.name;
    }
    return 'Ubuntu';
  }

  static String _timeLeft(BuildContext context, Duration left) =>
      left.inHours >= 1
          ? context.t('icons.trial.hours', {'n': '${left.inHours}'})
          : context.t('icons.trial.minutes', {
              'n': '${left.inMinutes.clamp(1, 59)}',
            });

  /// The buy choice and its button, as before trials existed. [sellable] is a
  /// locked card or one on trial; [trying] sends the single Buy to Play
  /// directly, because the card itself is not locked while on trial.
  Widget _buyBody(
    ThemeCard card,
    BundleOffer? offer,
    String? price, {
    required bool sellable,
    required bool trying,
  }) {
    final action = trying
        ? _ActionButton(
            card: card.withStatus(CardStatus.locked),
            onTap: () => unawaited(runThemeCardPurchase(context, ref, card)),
          )
        : _ActionButton(card: card, onTap: widget.onTap);
    if (offer == null ||
        offer.owned ||
        !sellable ||
        !offer.covers(card.packIdOrSpec)) {
      return action;
    }

    final bundleOn = _bundle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ChoiceTile(
          selected: bundleOn,
          onTap: () => setState(() => _bundle = true),
          title: offer.title,
          subtitle: _bundleSubtitle(offer),
          price: offer.price,
          strike: offer.worth,
        ),
        const SizedBox(height: 8),
        _ChoiceTile(
          selected: !bundleOn,
          onTap: () => setState(() => _bundle = false),
          title: tr('themes.nameOnly', {'name': card.name}),
          subtitle: tr('themes.thisDistroAndIts'),
          price: price,
        ),
        const SizedBox(height: 12),
        if (bundleOn)
          _BundleBuyButton(
            label: offer.price == null
                ? tr('themes.buyEverything')
                : tr('themes.buyEverythingPrice', {'price': '${offer.price}'}),
            onTap: () => unawaited(
              runBundlePurchase(context, ref, offer, forCard: card),
            ),
          )
        else
          action,
      ],
    );
  }
}

/// "12 distros, 15 icon packs", from the signed grants. Falls back to the
/// bundle's own wording while the catalogue has not loaded.
String _bundleSubtitle(BundleOffer offer) {
  if (offer.distroCount == 0) return tr('themes.bundle.everything');
  final distros = offer.distroCount == 1
      ? tr('themes.oneDistro')
      : tr('themes.nDistros', {'n': '${offer.distroCount}'});
  if (offer.iconPackCount == 0) return distros;
  final icons = offer.iconPackCount == 1
      ? tr('themes.oneIconPack')
      : tr('themes.nIconPacks', {'n': '${offer.iconPackCount}'});
  return tr('themes.listPair', {'a': distros, 'b': icons});
}

/// One selectable row of the bundle choice. A real button with a selected
/// state, so TalkBack reads which option the Buy button will charge for.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.price,
    this.strike,
  });

  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final String? price;
  final String? strike;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.surfaceAlt : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? c.accent : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FitLabel.line(
                          title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: TextStyle(fontSize: 12, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (price != null)
                        Text(
                          price!,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      if (strike != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          strike!,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bundle's Buy button, styled as [_ActionButton] so the pinned area does
/// not change shape when the choice flips.
class _BundleBuyButton extends StatelessWidget {
  const _BundleBuyButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return Material(
      color: c.accent,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The one action, named for what it does.
///
/// The label follows [CardStatus] on the same ordering the storefront's trailing
/// slot uses, and for the same reason: an action that cannot succeed must not
/// present as one. `requiresAppUpdate` gets a flat label rather than a button,
/// because tapping it downloads nothing and the app looks broken rather than out
/// of date.
class _ActionButton extends ConsumerWidget {
  const _ActionButton({required this.card, required this.onTap});

  final ThemeCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ChromeScope.of(context).colors;

    if (card.status == CardStatus.requiresAppUpdate) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: c.line),
        ),
        child: Text(
          context.t('themes.needsANewerVersion'),
          style: TextStyle(fontSize: 13, color: c.textMuted),
        ),
      );
    }

    // WATCHED UNCONDITIONALLY, not inside the `locked` arm below. A `ref.watch`
    // that only runs on some branches means the page stops rebuilding when the
    // status changes under it, which is precisely the moment this page needs to
    // repaint. The provider already answers null for a null sku, so a free card
    // costs nothing here.
    //
    // Null is ORDINARY, not an error: no Play Services, no Play track yet, or a
    // product missing from the console. The plain word is what stops the button
    // going blank, exactly as the card's trailing slot does it.
    final price = ref.watch(productPriceProvider(card.sku));

    // ── INERT WHILE ITS OWN DOWNLOAD RUNS ──────────────────────────────────
    //
    // A second tap on Get calls `installPack` again for a pack already in
    // flight, and the label does not change in the meantime, so the only
    // feedback that anything happened at all is the bar over the preview. That
    // is easy to miss on a page where the button is the biggest element.
    //
    // Keyed on THIS pack rather than on the map being non-empty: downloads are
    // serialised natively, but a background `PackSyncWorker` pass can hold an
    // entry for something else entirely, and that must not disable a button
    // this user is looking at.
    final busy = ref.watch(packProgressProvider).containsKey(card.packIdOrSpec);

    final label = switch (card.status) {
      CardStatus.locked => price == null
          ? tr('themes.buy')
          : tr('themes.buyPrice', {'price': price}),
      CardStatus.available => tr('themes.get'),
      CardStatus.updateAvailable => tr('themes.update'),
      _ => tr('themes.apply'),
    };

    return AnimatedOpacity(
      // Dimmed rather than relabelled. The label is driven by `CardStatus`,
      // which does not move until the catalogue is re-read at the end of the
      // install, so anything written here would be this widget guessing at a
      // state the rest of the page does not share yet.
      opacity: busy ? 0.55 : 1,
      duration: const Duration(milliseconds: 140),
      child: Material(
        color: c.accent,
        borderRadius: BorderRadius.circular(11),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Null rather than a no-op callback, so the ink response goes away
          // with the tap instead of splashing on a button that will not act.
          onTap: busy ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.onAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The pack went away while this page was open.
///
/// Rare and real: an unpublish lands between opening the page and the next
/// catalogue refresh. Says so rather than rendering an empty page, which is
/// indistinguishable from one that failed to load.
class _Missing extends StatelessWidget {
  const _Missing({required this.top});

  final double top;

  @override
  Widget build(BuildContext context) {
    final c = ChromeScope.of(context).colors;
    return ListView(
      padding: EdgeInsets.only(top: top, bottom: 32),
      children: [
        const _BackRow(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 40, 18, 0),
          child: Text(
            context.t('themes.thisDistroIsNo'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.textMuted),
          ),
        ),
      ],
    );
  }
}
