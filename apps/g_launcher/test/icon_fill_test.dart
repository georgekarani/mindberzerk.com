import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:g_launcher/features/drawer/app_icon.dart';

/// A [size]-square RGBA canvas with an opaque square of side [art], centred.
Uint8List _canvas(int size, int art) {
  final rgba = Uint8List(size * size * 4);
  final from = (size - art) ~/ 2;
  for (var y = from; y < from + art; y++) {
    for (var x = from; x < from + art; x++) {
      rgba[(y * size + x) * 4 + 3] = 255;
    }
  }
  return rgba;
}

void main() {
  test('art at two thirds of the canvas is enlarged to the edge', () {
    final s = fillScaleFor(_canvas(90, 60), width: 90, height: 90);
    expect(s, closeTo(1.5, 0.01));
  });

  test('full-bleed art is left alone', () {
    expect(fillScaleFor(_canvas(90, 90), width: 90, height: 90), 1.0);
  });

  test('tiny art is capped, never blown up past 1.6x', () {
    expect(fillScaleFor(_canvas(90, 20), width: 90, height: 90), 1.6);
  });

  test('an empty canvas is left alone', () {
    expect(fillScaleFor(Uint8List(90 * 90 * 4), width: 90, height: 90), 1.0);
  });
  test('the edge scan finds the same box as a full scan', () {
    // The reference is the full scan this replaced, kept here so the faster
    // version is held to exactly its answer on irregular, off-centre art.
    double reference(Uint8List rgba, int w, int h) {
      var minX = w, minY = h, maxX = -1, maxY = -1;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          if (rgba[(y * w + x) * 4 + 3] > 24) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }
      if (maxX < 0) return 1.0;
      final cx = w / 2, cy = h / 2;
      final reach = [
        (cx - minX) / cx,
        (maxX + 1 - cx) / cx,
        (cy - minY) / cy,
        (maxY + 1 - cy) / cy,
      ].reduce((a, b) => a > b ? a : b);
      if (reach <= 0) return 1.0;
      return (1 / reach).clamp(1.0, 1.6);
    }

    final rnd = Random(7);
    for (var i = 0; i < 200; i++) {
      final w = 8 + rnd.nextInt(60);
      final h = 8 + rnd.nextInt(60);
      final rgba = Uint8List(w * h * 4);
      final dots = rnd.nextInt(12);
      for (var d = 0; d < dots; d++) {
        rgba[(rnd.nextInt(h) * w + rnd.nextInt(w)) * 4 + 3] = rnd.nextInt(256);
      }
      expect(fillScaleFor(rgba, width: w, height: h), reference(rgba, w, h));
    }
  });
}
