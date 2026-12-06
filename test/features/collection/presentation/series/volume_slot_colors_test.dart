import 'package:dupe/app/theme.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/series/volume_slot_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio of two opaque colors.
double contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  // The screen guideline does not see the pastille numbers (their semantics
  // is the spoken label): checked here, in both themes.
  test('pastille numbers are readable on every status color', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      for (final status in VolumeSlotStatus.values) {
        final c = volumeSlotColors(status, theme.colorScheme);
        expect(
          contrast(c.foreground, c.background),
          greaterThanOrEqualTo(4.5),
          reason: '$status ${theme.brightness}',
        );
      }
    }
  });

  test('loaned and wished have an icon, not only a color', () {
    expect(volumeSlotIcon(VolumeSlotStatus.loaned), isNotNull);
    expect(volumeSlotIcon(VolumeSlotStatus.wished), isNotNull);
    expect(
      volumeSlotIcon(VolumeSlotStatus.loaned),
      isNot(volumeSlotIcon(VolumeSlotStatus.wished)),
    );
  });
}
