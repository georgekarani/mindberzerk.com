import 'package:flutter/widgets.dart';

/// G VPN's icons: Phosphor (MIT) glyphs from the phosphor_flutter package's
/// fonts, as plain const [IconData] so icon tree shaking keeps working.
/// (The package's own IconData subclasses no longer compile as constants.)
/// Only directional icons mirror in right-to-left languages.
///
/// Outline ([GIcons]) in rows, headers and buttons; duotone ([GDuo] with
/// [DuoIcon]) for active tabs, hero cards and tiles.

const _pkg = 'phosphor_flutter';

/// Outline icons, the default weight.
abstract final class GIcons {
  static const alarm = IconData(0xe006, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowClockwise = IconData(0xe036, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowDown = IconData(0xe03e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowLeft = IconData(0xe058, fontFamily: 'PhosphorRegular', fontPackage: _pkg, matchTextDirection: true);
  static const arrowSquareOut = IconData(0xe5de, fontFamily: 'PhosphorRegular', fontPackage: _pkg, matchTextDirection: true);
  static const arrowUp = IconData(0xe08e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowsClockwise = IconData(0xe094, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowsLeftRight = IconData(0xe0a0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowsOut = IconData(0xe0a2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const arrowsSplit = IconData(0xed3c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const article = IconData(0xe0a8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const at = IconData(0xe0ac, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const bank = IconData(0xe0b4, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const bell = IconData(0xe0ce, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const bridge = IconData(0xea68, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const broadcast = IconData(0xe0f2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const camera = IconData(0xe10e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const caretDown = IconData(0xe136, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const caretRight = IconData(0xe13a, fontFamily: 'PhosphorRegular', fontPackage: _pkg, matchTextDirection: true);
  static const cellSignalHigh = IconData(0xe144, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const chartBar = IconData(0xe150, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const chartLine = IconData(0xe154, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const chatCircle = IconData(0xe168, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const check = IconData(0xe182, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const checks = IconData(0xe53a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const circle = IconData(0xe18a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const circleHalf = IconData(0xe18c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const clipboard = IconData(0xe196, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const clock = IconData(0xe19a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const clockCounterClockwise = IconData(0xe1a0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const cloud = IconData(0xe1aa, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const copy = IconData(0xe1ca, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const crosshair = IconData(0xe1d6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const crown = IconData(0xe614, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const desktop = IconData(0xe560, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const deviceMobile = IconData(0xe1e0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const devices = IconData(0xeba4, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const door = IconData(0xe61c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const dotsThree = IconData(0xe1fe, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const dotsThreeVertical = IconData(0xe208, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const downloadSimple = IconData(0xe20c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const envelope = IconData(0xe214, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const export = IconData(0xeaf0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const eye = IconData(0xe220, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const eyeSlash = IconData(0xe224, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const fileText = IconData(0xe23a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const filmStrip = IconData(0xe792, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const flag = IconData(0xe244, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const folderOpen = IconData(0xe256, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const gameController = IconData(0xe26e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const gauge = IconData(0xe628, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const gear = IconData(0xe270, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const globe = IconData(0xe288, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const graph = IconData(0xeb58, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const hardDrives = IconData(0xe2a0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const house = IconData(0xe2c2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const image = IconData(0xe2ca, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const infinity = IconData(0xe634, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const info = IconData(0xe2ce, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const key = IconData(0xe2d6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const laptop = IconData(0xe586, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const leaf = IconData(0xe2da, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const lightbulb = IconData(0xe2dc, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const lightning = IconData(0xe2de, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const link = IconData(0xe2e2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const handHeart = IconData(0xe810, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const shareNetwork = IconData(0xe408, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const package = IconData(0xe390, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const detective = IconData(0xe83e, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const linkBreak = IconData(0xe2e4, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const listBullets = IconData(0xe2f2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const listChecks = IconData(0xeadc, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const lock = IconData(0xe2fa, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const lockKey = IconData(0xe2fe, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const magnifyingGlass = IconData(0xe30c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const mapPin = IconData(0xe316, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const mapPinLine = IconData(0xe318, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const mapTrifold = IconData(0xe31a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const medal = IconData(0xe320, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const minus = IconData(0xe32a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const monitorPlay = IconData(0xe58c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const moon = IconData(0xe330, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const musicNote = IconData(0xe33c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const paperPlaneTilt = IconData(0xe398, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const password = IconData(0xe752, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const path = IconData(0xe39c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const pauseCircle = IconData(0xe3a0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const pencilSimple = IconData(0xe3b4, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const phone = IconData(0xe3b8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const plus = IconData(0xe3d4, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const power = IconData(0xe3da, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const printer = IconData(0xe3dc, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const prohibit = IconData(0xe3de, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const pulse = IconData(0xe000, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const qrCode = IconData(0xe3e6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const question = IconData(0xe3e8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const scan = IconData(0xebb6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const sealCheck = IconData(0xe606, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const shield = IconData(0xe40a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const shieldCheck = IconData(0xe40c, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const shieldSlash = IconData(0xe410, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const shieldWarning = IconData(0xe412, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const slidersHorizontal = IconData(0xe434, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const speakerHigh = IconData(0xe44a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const squaresFour = IconData(0xe464, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const star = IconData(0xe46a, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const sun = IconData(0xe472, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const television = IconData(0xe754, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const terminalWindow = IconData(0xeae8, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const toggleRight = IconData(0xe676, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const trash = IconData(0xe4a6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const user = IconData(0xe4c2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const videoCamera = IconData(0xe4da, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const warning = IconData(0xe4e0, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const wifiHigh = IconData(0xe4ea, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const wifiSlash = IconData(0xe4f2, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
  static const x = IconData(0xe4f6, fontFamily: 'PhosphorRegular', fontPackage: _pkg);
}

/// Filled icons, for on states (a set star, a checked radio).
abstract final class GIconsFill {
  static const checkCircle = IconData(0xe184, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const lock = IconData(0xe2fa, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const play = IconData(0xe3d0, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const radioButton = IconData(0xeb08, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const star = IconData(0xe46a, fontFamily: 'PhosphorFill', fontPackage: _pkg);
  static const starHalf = IconData(0xe70a, fontFamily: 'PhosphorFill', fontPackage: _pkg);
}

/// Bold icons, for marks inside small badges.
abstract final class GIconsBold {
  static const check = IconData(0xe182, fontFamily: 'PhosphorBold', fontPackage: _pkg);
}

/// A duotone icon: an outline over a soft tint of the same shape.
@immutable
class DuoIconData {
  const DuoIconData(this.line, this.tint);

  final IconData line;
  final IconData tint;
}

/// Duotone icons, drawn with [DuoIcon].
abstract final class GDuo {
  static const arrowsClockwise = DuoIconData(
    IconData(0xe095, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe094, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const crown = DuoIconData(
    IconData(0xe615, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe614, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const gameController = DuoIconData(
    IconData(0xe26f, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe26e, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const gauge = DuoIconData(
    IconData(0xe629, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe628, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const globe = DuoIconData(
    IconData(0xe289, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe288, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const hardDrives = DuoIconData(
    IconData(0xe2a1, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe2a0, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const house = DuoIconData(
    IconData(0xe2c3, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe2c2, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const lightning = DuoIconData(
    IconData(0xe2df, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe2de, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const lockOpen = DuoIconData(
    IconData(0xe307, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe306, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const medal = DuoIconData(
    IconData(0xe321, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe320, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const path = DuoIconData(
    IconData(0xe39d, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe39c, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const playCircle = DuoIconData(
    IconData(0xe3d3, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe3d2, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const power = DuoIconData(
    IconData(0xe3db, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe3da, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const shield = DuoIconData(
    IconData(0xe40d, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe40a, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const shieldCheck = DuoIconData(
    IconData(0xe40f, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe40c, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const shieldWarning = DuoIconData(
    IconData(0xe414, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe412, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const slidersHorizontal = DuoIconData(
    IconData(0xe435, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe434, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
  static const star = DuoIconData(
    IconData(0xe46b, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
    IconData(0xe46a, fontFamily: 'PhosphorDuotone', fontPackage: _pkg),
  );
}

/// Draws a [DuoIconData]: the tint at [tintOpacity] under the outline, both
/// in [color] (else the ambient icon colour).
class DuoIcon extends StatelessWidget {
  const DuoIcon(this.icon, {super.key, this.size, this.color, this.tintOpacity = .2, this.semanticLabel});

  final DuoIconData icon;
  final double? size;
  final Color? color;
  final double tintOpacity;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color;
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: tintOpacity, child: Icon(icon.tint, size: size, color: c)),
        Icon(icon.line, size: size, color: c, semanticLabel: semanticLabel),
      ],
    );
  }
}
