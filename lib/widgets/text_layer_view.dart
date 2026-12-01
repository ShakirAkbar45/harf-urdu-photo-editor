import 'package:material_ui/material_ui.dart';

import '../models/text_layer.dart';

/// Draws one [TextLayer] at its real size for a canvas of [canvasWidth].
class TextLayerView extends StatelessWidget {
  const TextLayerView({
    super.key,
    required this.layer,
    required this.canvasWidth,
  });

  final TextLayer layer;
  final double canvasWidth;

  @override
  Widget build(BuildContext context) {
    final fontSize = layer.relativeSize * canvasWidth;
    final base = TextStyle(
      fontFamily: layer.font.family,
      fontSize: fontSize,
      height: layer.font.lineHeight,
    );

    final fill = Text(
      layer.text,
      textAlign: layer.align,
      textDirection: TextDirection.rtl,
      style: base.copyWith(
        color: layer.color,
        shadows: layer.shadow
            ? [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: fontSize * 0.18,
                  offset: Offset(0, fontSize * 0.05),
                ),
              ]
            : null,
      ),
    );

    Widget content = fill;
    if (layer.outline) {
      // A stroked copy underneath gives a clean outline around each letter.
      content = Stack(
        children: [
          Text(
            layer.text,
            textAlign: layer.align,
            textDirection: TextDirection.rtl,
            style: base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = fontSize * 0.09
                ..strokeJoin = StrokeJoin.round
                ..color = layer.outlineColor,
            ),
          ),
          fill,
        ],
      );
    }

    if (layer.highlight) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          color: layer.highlightColor,
          borderRadius: BorderRadius.circular(fontSize * 0.35),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: fontSize * 0.5,
            vertical: fontSize * 0.1,
          ),
          child: content,
        ),
      );
    }

    return Opacity(
      opacity: layer.opacity,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: canvasWidth * 0.92),
        child: content,
      ),
    );
  }
}
