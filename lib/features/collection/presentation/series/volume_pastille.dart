import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/series/volume_slot_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One volume of the grid: its number on the color of its status, a check
/// when read, a pen when signed, ×N for several copies.
class VolumePastille extends StatelessWidget {
  const new({
    required this.slot,
    required this.semanticLabel,
    required this.onTap,
    required this.onLongPress,
    this.missingIsbn = false,
    super.key,
  });

  final VolumeSlot slot;

  /// Owned without ISBN (quality setting): small dot at the bottom.
  final bool missingIsbn;
  final String semanticLabel;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = volumeSlotColors(slot.status, Theme.of(context).colorScheme);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: colors.border == null
          ? BorderSide.none
          : BorderSide(color: colors.border!),
    );
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Badge(
        // Several copies of this volume (editions).
        isLabelVisible: slot.copies.length > 1,
        label: Text('×${slot.copies.length}'),
        child: Badge(
          key: missingIsbn ? ValueKey('noIsbn-${slot.label}') : null,
          isLabelVisible: missingIsbn,
          smallSize: 9,
          alignment: AlignmentDirectional.bottomEnd,
          backgroundColor: Theme.of(context).colorScheme.tertiary,
          child: Material(
            key: ValueKey('slot-${slot.label}'),
            color: colors.background,
            shape: shape,
            child: InkWell(
              customBorder: shape,
              onTap: onTap,
              onLongPress: onLongPress,
              child: Container(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (slot.isRead)
                      Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: Icon(
                          Icons.check,
                          key: ValueKey('read-${slot.label}'),
                          size: 14,
                          color: colors.foreground,
                        ),
                      ),
                    if (slot.copies.any((c) => c.isSigned))
                      Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: Icon(
                          Icons.draw,
                          key: ValueKey('signed-${slot.label}'),
                          size: 14,
                          color: colors.foreground,
                        ),
                      ),
                    Text(
                      slot.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Legend dot: the color of a status.
class VolumeDot extends StatelessWidget {
  const new({required this.colors, super.key});

  final ({Color background, Color foreground, Color? border}) colors;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: colors.background,
      shape: BoxShape.circle,
      border: colors.border == null ? null : Border.all(color: colors.border!),
    ),
  );
}
