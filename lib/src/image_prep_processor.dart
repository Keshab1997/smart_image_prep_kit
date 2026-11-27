import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

enum ImagePrepMode {
  aiFast,
  documentBw,
  highQuality,
}

class ImagePrepPreset {
  final ImagePrepMode mode;
  final int maxDimension;
  final int jpegQuality;
  final bool documentHighContrast;

  const ImagePrepPreset({
    required this.mode,
    required this.maxDimension,
    required this.jpegQuality,
    required this.documentHighContrast,
  });

  static const ImagePrepPreset aiFast = ImagePrepPreset(
    mode: ImagePrepMode.aiFast,
    maxDimension: 1280,
    jpegQuality: 78,
    documentHighContrast: false,
  );

  static const ImagePrepPreset documentBw = ImagePrepPreset(
    mode: ImagePrepMode.documentBw,
    maxDimension: 1600,
    jpegQuality: 82,
    documentHighContrast: true,
  );

  static const ImagePrepPreset highQuality = ImagePrepPreset(
    mode: ImagePrepMode.highQuality,
    maxDimension: 2048,
    jpegQuality: 88,
    documentHighContrast: false,
  );

  static ImagePrepPreset forMode(ImagePrepMode mode) {
    switch (mode) {
      case ImagePrepMode.aiFast:
        return aiFast;
      case ImagePrepMode.documentBw:
        return documentBw;
      case ImagePrepMode.highQuality:
        return highQuality;
    }
  }
}

class PreparedImageResult {
  final Uint8List bytes;
  final int width;
  final int height;
  final int originalByteLength;

  const PreparedImageResult({
    required this.bytes,
    required this.width,
    required this.height,
    required this.originalByteLength,
  });

  int get compressedByteLength => bytes.length;

  double get savedPercent {
    if (originalByteLength <= 0 || compressedByteLength >= originalByteLength) {
      return 0.0;
    }
    return ((originalByteLength - compressedByteLength) / originalByteLength) *
        100.0;
  }

  /// Approximate multimodal vision tile token cost (~258 base + tiles of 768px).
  int get estimatedVisionTokens {
    final tilesX = ((width + 767) ~/ 768).clamp(1, 16);
    final tilesY = ((height + 767) ~/ 768).clamp(1, 16);
    return 258 * tilesX * tilesY;
  }

  String toBase64() => base64Encode(bytes);

  String toDataUri({String mimeType = 'image/jpeg'}) =>
      'data:$mimeType;base64,${toBase64()}';
}

class SmartImagePreprocessor {
  static PreparedImageResult prepareBytes(
    Uint8List rawBytes, {
    ImagePrepPreset preset = ImagePrepPreset.aiFast,
  }) {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const FormatException('Unsupported or corrupted image bytes');
    }

    var working = img.bakeOrientation(decoded);
    final longest =
        working.width > working.height ? working.width : working.height;
    if (longest > preset.maxDimension) {
      if (working.width >= working.height) {
        working = img.copyResize(working, width: preset.maxDimension);
      } else {
        working = img.copyResize(working, height: preset.maxDimension);
      }
    }

    if (preset.documentHighContrast) {
      working = img.grayscale(working);
      working = img.adjustColor(working, contrast: 1.42, brightness: 1.04);
    }

    final jpgBytes = Uint8List.fromList(
      img.encodeJpg(working, quality: preset.jpegQuality.clamp(35, 95)),
    );

    return PreparedImageResult(
      bytes: jpgBytes,
      width: working.width,
      height: working.height,
      originalByteLength: rawBytes.length,
    );
  }
}
