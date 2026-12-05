import 'dart:math' as math;

import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/item_checks.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/labels.dart';
import 'package:dupe/features/collection/presentation/series/volume_pastille.dart';
import 'package:dupe/features/collection/presentation/series/volume_slot_colors.dart';
import 'package:dupe/features/quality/data/quality_providers.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// Grid of colored pastilles, one per volume, as a sliver: only the rows on
/// screen are built (a series of 170 volumes used to build them all at once
/// and stall its opening, PLAN_V5 phase 44).
class VolumeGridSliver extends ConsumerWidget {
  const new({
    required this.grid,
    required this.onTap,
    required this.onLongPress,
    this.seriesTitle,
    super.key,
  });

  final VolumeGrid grid;

  /// To show each volume's own title under its pastille (phase 24).
  final String? seriesTitle;
  final ValueChanged<VolumeSlot> onTap;
  final ValueChanged<VolumeSlot> onLongPress;

  /// Cell widths: a 44 pt pastille and its 8 pt gap; a titled column.
  static const _cell = 52.0;
  static const _titledCell = 84.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Quality setting (phase 22): dot on owned volumes without ISBN.
    final markIsbn = ref.watch(missingIsbnInGridProvider).value ?? false;
    final series = seriesTitle;
    final titles = [
      for (final slot in grid.slots)
        if (series == null) null else slot.ownTitle(series),
    ];
    // Same column width for every volume once one has a title.
    final titled = titles.any((t) => t != null);
    final cell = titled ? _titledCell : _cell;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = math.max(1, (constraints.crossAxisExtent + 8) ~/ cell);
        final rows = (grid.slots.length / columns).ceil();
        return SliverList.builder(
          itemCount: rows,
          itemBuilder: (context, row) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (
                  var i = row * columns;
                  i < math.min((row + 1) * columns, grid.slots.length);
                  i++
                )
                  SizedBox(
                    width: cell,
                    child: _cellOf(
                      context,
                      i,
                      titles[i],
                      titled: titled,
                      markIsbn: markIsbn,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _cellOf(
    BuildContext context,
    int index,
    String? title, {
    required bool titled,
    required bool markIsbn,
  }) {
    final l10n = AppLocalizations.of(context);
    final slot = grid.slots[index];
    final pastille = VolumePastille(
      slot: slot,
      missingIsbn: markIsbn && slot.copies.any((c) => c.lacksIsbn),
      semanticLabel: l10n.slotSemantics(
        slot.label,
        [
          slot.status.label(l10n),
          if (slot.isRead) ReadingStatus.lu.label(l10n),
        ].join(', '),
      ),
      onTap: () => onTap(slot),
      onLongPress: () => onLongPress(slot),
    );
    if (!titled) {
      // A wide pastille ("HS 12", read and signed) shrinks to its cell.
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: FittedBox(fit: BoxFit.scaleDown, child: pastille),
      );
    }
    return SizedBox(
      width: _titledCell - 8,
      child: Column(
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: pastille),
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                title,
                key: ValueKey('volumeTitle-${slot.label}'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
        ],
      ),
    );
  }
}
