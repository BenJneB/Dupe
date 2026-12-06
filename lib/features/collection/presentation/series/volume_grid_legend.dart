import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/labels.dart';
import 'package:dupe/features/collection/presentation/series/volume_pastille.dart';
import 'package:dupe/features/collection/presentation/series/volume_slot_colors.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Colors of the grid, above it (visible without scrolling a long series).
class VolumeGridLegend extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final status in VolumeSlotStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VolumeDot(colors: volumeSlotColors(status, scheme)),
              if (volumeSlotIcon(status) case final icon?) ...[
                const SizedBox(width: 2),
                Icon(icon, size: 14),
              ],
              const SizedBox(width: 6),
              Text(status.label(l10n), style: style),
            ],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check, size: 14),
            const SizedBox(width: 4),
            Text(ReadingStatus.lu.label(l10n), style: style),
          ],
        ),
      ],
    );
  }
}
