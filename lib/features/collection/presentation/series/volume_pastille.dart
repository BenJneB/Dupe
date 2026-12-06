import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/series/volume_slot_colors.dart';
import 'package:material_ui/material_ui.dart';

/// One volume of the grid: its number on the color of its status (with an
/// icon when loaned or wished, never told by the color alone), a check when
/// read, a pen when signed, ×N for several copies.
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
    final theme = Theme.of(context);
    final colors = volumeSlotColors(slot.status, theme.colorScheme);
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
          backgroundColor: theme.colorScheme.tertiary,
          // Ink on the page's Material, not a Material per pastille: a
          // series of 170 volumes built them all at once (phase 44).
          child: Ink(
            key: ValueKey('slot-${slot.label}'),
            decoration: ShapeDecoration(color: colors.background, shape: shape),
            child: InkWell(
              customBorder: shape,
              onTap: onTap,
              onLongPress: onLongPress,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (volumeSlotIcon(slot.status) case final icon?)
                        _mark(icon, slot.status.name, colors),
                      if (slot.isRead) _mark(Icons.check, 'read', colors),
                      if (slot.copies.any((c) => c.isSigned))
                        _mark(Icons.draw, 'signed', colors),
                      Text(
                        slot.label,
                        style: theme.textTheme.labelLarge?.copyWith(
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
      ),
    );
  }

  /// Small icon before the number: read, signed.
  Widget _mark(IconData icon, String name, VolumeSlotColors colors) => Padding(
    padding: const EdgeInsets.only(right: 2),
    child: Icon(
      icon,
      key: ValueKey('$name-${slot.label}'),
      size: 14,
      color: colors.foreground,
    ),
  );
}

/// Dot of a status's color: legend, rows of the list view.
class VolumeDot extends StatelessWidget {
  const new({required this.colors, this.size = 12, super.key});

  final VolumeSlotColors colors;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: colors.background,
      shape: BoxShape.circle,
      border: colors.border == null ? null : Border.all(color: colors.border!),
    ),
  );
}
