import 'dart:math' as math;

import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/item_checks.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/labels.dart';
import 'package:dupe/features/collection/presentation/series/volume_pastille.dart';
import 'package:dupe/features/quality/data/quality_providers.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Grid of colored pastilles, one per volume, as a sliver: only the rows on
/// screen are built, and at the opening a few rows per frame (a series of
/// 170 volumes built them all at once and stalled its opening, PLAN_V5
/// phase 44).
class VolumeGridSliver extends ConsumerStatefulWidget {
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

  @override
  ConsumerState<VolumeGridSliver> createState() => _VolumeGridSliverState();
}

class _VolumeGridSliverState extends ConsumerState<VolumeGridSliver> {
  /// Cell widths: a 44 pt pastille and its 8 pt gap; a titled column.
  static const _cell = 52.0;
  static const _titledCell = 84.0;

  /// Pastilles added per frame while the page opens (7: a row on a phone;
  /// 14 took over a frame there).
  static const _step = 7;

  /// Beyond this the screen is full (the grid is lazy): all are listed.
  static const _openedPast = 210;

  /// Pastilles shown while the page opens; null once it has opened (all,
  /// even volumes added later).
  int? _shown = _step;

  /// Each volume's own title, computed once per grid (not on every frame
  /// of the opening).
  late List<String?> _titles;
  late bool _titled;

  /// Cells built while the page opens (at most [_openedPast]): the same
  /// widget is handed back, so those on screen are not rebuilt every frame.
  /// Cleared when what they show changes (grid, setting, theme, text
  /// size).
  final _cells = <int, Widget>{};
  bool? _cellsMarkIsbn;

  @override
  void initState() {
    super.initState();
    _computeTitles();
    _grow();
  }

  @override
  void didUpdateWidget(VolumeGridSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The cells' callbacks read `widget` when called: only new data counts.
    if (widget.grid != oldWidget.grid ||
        widget.seriesTitle != oldWidget.seriesTitle) {
      _computeTitles();
      _changed();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _changed();
  }

  void _computeTitles() {
    final series = widget.seriesTitle;
    _titles = [
      for (final slot in widget.grid.slots)
        if (series == null) null else slot.ownTitle(series),
    ];
    _titled = _titles.any((t) => t != null);
  }

  /// The cells must be rebuilt, and the pastilles' Ink repainted. It is
  /// painted on the page's Material, which repaints it on scroll only: when
  /// new data moves the grid (a line above it appears or goes away), it is
  /// told here. Anything that could move the grid without new data would
  /// have to rebuild this widget too.
  void _changed() {
    _cells.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) const SizeChangedLayoutNotification().dispatch(context);
    });
  }

  void _grow() {
    final shown = _shown;
    if (shown == null) return;
    if (shown >= math.min(widget.grid.slots.length, _openedPast)) {
      _shown = null;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _shown = shown + _step);
      _grow();
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.grid.slots.length;
    // Quality setting (phase 22): dot on owned volumes without ISBN.
    final markIsbn = ref.watch(
      missingIsbnInGridProvider.select((v) => v.value ?? false),
    );
    if (markIsbn != _cellsMarkIsbn) {
      _cells.clear();
      _cellsMarkIsbn = markIsbn;
    }
    // Title under the pastille: two lines at most, at the user's text size.
    final style = Theme.of(context).textTheme.labelSmall;
    final line =
        MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 11) *
        (style?.height ?? 1.5);
    final shown = _shown;
    // A grid, not rows rebuilt from a layout builder: those were rebuilt on
    // every scrolled frame.
    return SliverGrid.builder(
      gridDelegate: _CellGridDelegate(
        cellWidth: _titled ? _titledCell : _cell,
        cellHeight: _titled ? 44 + 2 + line * 2 : 44,
      ),
      itemCount: shown == null ? count : math.min(shown, count),
      // Once opened, the cells of the opening are still handed back (not
      // all rebuilt at once), new ones are not kept.
      itemBuilder: (_, i) => shown == null
          ? _cells[i] ?? _cellOf(i, markIsbn: markIsbn)
          : _cells[i] ??= _cellOf(i, markIsbn: markIsbn),
    );
  }

  /// Built with the state's context: what the cells read from it (theme,
  /// texts) clears the cache when it changes.
  Widget _cellOf(int index, {required bool markIsbn}) {
    final l10n = AppLocalizations.of(context);
    final slot = widget.grid.slots[index];
    // A wide pastille ("HS 12", read and signed) shrinks to its cell.
    final pastille = FittedBox(
      fit: BoxFit.scaleDown,
      child: VolumePastille(
        slot: slot,
        missingIsbn: markIsbn && slot.copies.any((c) => c.lacksIsbn),
        semanticLabel: l10n.slotSemantics(
          slot.label,
          [
            slot.status.label(l10n),
            if (slot.isRead) ReadingStatus.lu.label(l10n),
            if (slot.copies.any((c) => c.isSigned)) l10n.fieldSigned,
            if (slot.copies.length > 1) l10n.slotCopies(slot.copies.length),
            if (markIsbn && slot.copies.any((c) => c.lacksIsbn))
              l10n.slotNoIsbn,
          ].join(', '),
        ),
        onTap: () => widget.onTap(slot),
        onLongPress: () => widget.onLongPress(slot),
      ),
    );
    if (!_titled) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: pastille,
      );
    }
    final title = _titles[index];
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: _titledCell - 8,
        child: Column(
          children: [
            pastille,
            if (title != null)
              Flexible(
                child: Padding(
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
              ),
          ],
        ),
      ),
    );
  }
}

/// As many fixed-width cells per row as fit, left-aligned, 8 pt between rows.
class _CellGridDelegate extends SliverGridDelegate {
  const new({required this.cellWidth, required this.cellHeight});

  final double cellWidth;
  final double cellHeight;

  @override
  SliverGridLayout getLayout(
    SliverConstraints constraints,
  ) => SliverGridRegularTileLayout(
    crossAxisCount: math.max(1, (constraints.crossAxisExtent + 8) ~/ cellWidth),
    mainAxisStride: cellHeight + 8,
    crossAxisStride: cellWidth,
    childMainAxisExtent: cellHeight,
    childCrossAxisExtent: cellWidth,
    reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
  );

  @override
  bool shouldRelayout(_CellGridDelegate old) =>
      old.cellWidth != cellWidth || old.cellHeight != cellHeight;
}
