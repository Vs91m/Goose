import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

class PixelSpriteBuilder {
  static ui.Paint pixelPaint() {
    return ui.Paint()
      ..filterQuality = ui.FilterQuality.none
      ..isAntiAlias = false;
  }

  static Future<ui.Image> fromGrid(
    List<String> rows,
    Map<String, ui.Color> palette,
  ) {
    final height = rows.length;
    final width = rows.first.length;
    final bytes = Uint8List(width * height * 4);

    for (var y = 0; y < height; y++) {
      final row = rows[y];
      for (var x = 0; x < width; x++) {
        final key = row[x];
        final offset = (y * width + x) * 4;
        final color = palette[key];
        if (color == null) {
          bytes[offset] = 0;
          bytes[offset + 1] = 0;
          bytes[offset + 2] = 0;
          bytes[offset + 3] = 0;
        } else {
          final argb = color.toARGB32();
          bytes[offset] = (argb >> 16) & 0xFF;
          bytes[offset + 1] = (argb >> 8) & 0xFF;
          bytes[offset + 2] = argb & 0xFF;
          bytes[offset + 3] = (argb >> 24) & 0xFF;
        }
      }
    }

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}
