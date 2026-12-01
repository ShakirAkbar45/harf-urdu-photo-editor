import 'package:material_ui/material_ui.dart';

/// Urdu-friendly fonts bundled with the app (all SIL Open Font License).
enum UrduFont {
  nastaliq('NotoNastaliqUrdu', 'Nastaliq', 1.9),
  gulzar('Gulzar', 'Gulzar', 1.9),
  naskh('NotoNaskhArabic', 'Naskh', 1.5),
  lateef('Lateef', 'Lateef', 1.4);

  const UrduFont(this.family, this.label, this.lineHeight);

  final String family;
  final String label;

  /// Nastaliq script is tall, so it needs more line height than Naskh.
  final double lineHeight;
}

/// One piece of text placed on the canvas.
///
/// Position and size are stored *relative* to the canvas (0..1), so the
/// design stays the same when the canvas size or aspect ratio changes, and
/// the exported image looks exactly like the preview.
@immutable
class TextLayer {
  const TextLayer({
    required this.id,
    required this.text,
    this.center = const Offset(0.5, 0.5),
    this.relativeSize = 0.085,
    this.rotation = 0,
    this.font = UrduFont.nastaliq,
    this.color = Colors.white,
    this.align = TextAlign.center,
    this.shadow = true,
    this.outline = false,
    this.outlineColor = Colors.black,
    this.highlight = false,
    this.highlightColor = const Color(0xCC000000),
    this.opacity = 1,
  });

  final String id;
  final String text;
  final Offset center;
  final double relativeSize;
  final double rotation;
  final UrduFont font;
  final Color color;
  final TextAlign align;
  final bool shadow;
  final bool outline;
  final Color outlineColor;
  final bool highlight;
  final Color highlightColor;
  final double opacity;

  TextLayer copyWith({
    String? text,
    Offset? center,
    double? relativeSize,
    double? rotation,
    UrduFont? font,
    Color? color,
    TextAlign? align,
    bool? shadow,
    bool? outline,
    Color? outlineColor,
    bool? highlight,
    Color? highlightColor,
    double? opacity,
  }) {
    return TextLayer(
      id: id,
      text: text ?? this.text,
      center: center ?? this.center,
      relativeSize: relativeSize ?? this.relativeSize,
      rotation: rotation ?? this.rotation,
      font: font ?? this.font,
      color: color ?? this.color,
      align: align ?? this.align,
      shadow: shadow ?? this.shadow,
      outline: outline ?? this.outline,
      outlineColor: outlineColor ?? this.outlineColor,
      highlight: highlight ?? this.highlight,
      highlightColor: highlightColor ?? this.highlightColor,
      opacity: opacity ?? this.opacity,
    );
  }
}
