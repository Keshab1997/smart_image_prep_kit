import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:smart_image_prep_kit/smart_image_prep_kit.dart';

void main() {
  test('SmartImagePreprocessor downscales oversized PNG and applies B&W scan',
      () {
    final huge = img.Image(width: 2400, height: 1800);
    img.fill(huge, color: img.ColorRgb8(210, 195, 180));
    final rawPng = Uint8List.fromList(img.encodePng(huge, level: 0));

    final fast = SmartImagePreprocessor.prepareBytes(
      rawPng,
      preset: ImagePrepPreset.aiFast,
    );
    expect(fast.width, 1280);
    expect(fast.height, 960);
    expect(fast.compressedByteLength, lessThan(rawPng.length));
    expect(fast.toDataUri(), startsWith('data:image/jpeg;base64,'));

    final doc = SmartImagePreprocessor.prepareBytes(
      rawPng,
      preset: ImagePrepPreset.documentBw,
    );
    expect(doc.width, 1600);
  });

  testWidgets('ImagePrepModeSelector switches mode in Bangla', (tester) async {
    var current = ImagePrepMode.aiFast;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ImagePrepModeSelector(
              selected: current,
              strings: const ImagePrepStrings.bn(),
              onChanged: (m) => setState(() => current = m),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('স্পষ্ট সাদা-কালো স্ক্যান'));
    await tester.pumpAndSettle();
    expect(current, ImagePrepMode.documentBw);
  });
}
