import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Ready-made gradient backgrounds for posts without a photo.
const List<List<Color>> gradientPresets = [
  [Color(0xFF0B7A5E), Color(0xFF043D2F)], // emerald
  [Color(0xFF1D2B64), Color(0xFFF8CDDA)], // dusk
  [Color(0xFFE0A526), Color(0xFF8E3B0B)], // gold
  [Color(0xFF141E30), Color(0xFF243B55)], // night
  [Color(0xFFDA4453), Color(0xFF89216B)], // rose
  [Color(0xFFF5F0E6), Color(0xFFE6D5B8)], // paper
];

/// Simple photo filters built from colour matrices (no extra packages).
enum PhotoFilter {
  original('Original', null),
  mono('Mono', [
    0.33, 0.59, 0.11, 0, 0, //
    0.33, 0.59, 0.11, 0, 0, //
    0.33, 0.59, 0.11, 0, 0, //
    0, 0, 0, 1, 0,
  ]),
  warm('Warm', [
    1.15, 0, 0, 0, 10, //
    0, 1.02, 0, 0, 4, //
    0, 0, 0.85, 0, -6, //
    0, 0, 0, 1, 0,
  ]),
  cool('Cool', [
    0.9, 0, 0, 0, -4, //
    0, 1.0, 0, 0, 0, //
    0, 0, 1.15, 0, 10, //
    0, 0, 0, 1, 0,
  ]),
  vintage('Vintage', [
    0.62, 0.32, 0.18, 0, 12, //
    0.22, 0.70, 0.17, 0, 8, //
    0.20, 0.30, 0.50, 0, 4, //
    0, 0, 0, 1, 0,
  ]);

  const PhotoFilter(this.label, this.matrix);
  final String label;
  final List<double>? matrix;
}

/// What sits behind the text: a photo or a gradient.
@immutable
class CanvasBackground {
  const CanvasBackground.photo(Uint8List this.photo) : gradient = null;
  const CanvasBackground.gradient(List<Color> this.gradient) : photo = null;

  final Uint8List? photo;
  final List<Color>? gradient;

  bool get isPhoto => photo != null;
}

/// Canvas aspect ratios that match common social media formats.
enum CanvasRatio {
  square('1:1', 1),
  portrait('4:5', 4 / 5),
  story('9:16', 9 / 16),
  wide('16:9', 16 / 9);

  const CanvasRatio(this.label, this.value);
  final String label;
  final double value;
}
