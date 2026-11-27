import 'package:flutter/material.dart';

import 'image_prep_processor.dart';
import 'image_prep_strings.dart';

class ImagePrepModeSelector extends StatelessWidget {
  final ImagePrepMode selected;
  final ValueChanged<ImagePrepMode> onChanged;
  final ImagePrepStrings strings;

  const ImagePrepModeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.strings = const ImagePrepStrings(),
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ImagePrepMode>(
      segments: [
        ButtonSegment(
          value: ImagePrepMode.aiFast,
          icon: const Icon(Icons.bolt_rounded, size: 18),
          label: Text(strings.modeAiFastLabel),
        ),
        ButtonSegment(
          value: ImagePrepMode.documentBw,
          icon: const Icon(Icons.document_scanner_outlined, size: 18),
          label: Text(strings.modeDocumentBwLabel),
        ),
        ButtonSegment(
          value: ImagePrepMode.highQuality,
          icon: const Icon(Icons.hd_outlined, size: 18),
          label: Text(strings.modeHighQualityLabel),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (set) {
        if (set.isNotEmpty) onChanged(set.first);
      },
    );
  }
}

class ImagePrepStatsBadge extends StatelessWidget {
  final PreparedImageResult result;
  final ImagePrepStrings strings;

  const ImagePrepStatsBadge({
    super.key,
    required this.result,
    this.strings = const ImagePrepStrings(),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final kb = (result.compressedByteLength / 1024).toStringAsFixed(1);
    final saved = result.savedPercent.round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(
            '${result.width}×${result.height} • ${kb}KB (${strings.savedBadgePrefix} $saved%)',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
          ),
          Text(
            '${strings.estimatedTokensPrefix}: ~${result.estimatedVisionTokens}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
          ),
        ],
      ),
    );
  }
}
