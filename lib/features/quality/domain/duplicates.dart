import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/volume_number.dart';
import 'package:flutter/foundation.dart';

/// Books that are probably the same one entered twice (PLAN_V5 phase 41):
/// a CSV import then a scan, a double entry. Only pointed out, never merged.
@immutable
class DuplicateGroup {
  new(this.items) : key = (items.map((i) => i.id).toList()..sort()).join('+');

  /// Two or more live items, oldest first.
  final List<Item> items;

  /// Identifies the group whatever its order: remembered when the user says
  /// these are wanted copies (`IgnoredDuplicates`).
  final String key;
}

/// Groups of probable duplicates among the live [items], except those whose
/// [DuplicateGroup.key] is in [ignored]:
/// - the same ISBN on several items;
/// - the same volume of a series (`VolumeNumber.key`) several times, unless
///   they look like different editions (two different ISBNs, or two
///   different publishers).
List<DuplicateGroup> findDuplicates(
  List<Item> items, {
  Set<String> ignored = const {},
}) {
  final byIsbn = <String, List<Item>>{};
  final byVolume = <(String, String), List<Item>>{};
  for (final item in items) {
    if (item.isbn13 case final isbn? when isbn.isNotEmpty) {
      byIsbn.putIfAbsent(isbn, () => []).add(item);
    }
    final number = VolumeNumber.key(item.volumeNumber);
    if (item.seriesId case final series? when number != null) {
      byVolume.putIfAbsent((series, number), () => []).add(item);
    }
  }
  final groups = <String, DuplicateGroup>{};
  void add(List<Item> found) {
    if (found.length < 2) return;
    final group = DuplicateGroup(
      [...found]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
    );
    groups[group.key] = group;
  }

  byIsbn.values.forEach(add);
  for (final copies in byVolume.values) {
    // Each copy with the ones that may be the same edition as it.
    for (final item in copies) {
      add([
        for (final other in copies)
          if (identical(other, item) || _sameEdition(item, other)) other,
      ]);
    }
  }
  // A group included in a larger one (same ISBN and same volume) is shown
  // once; one included in wanted copies is wanted too. Compared with every
  // group, the ignored ones included: else ignoring a group brought back its
  // subgroups.
  final all = groups.values.toList();
  bool inside(DuplicateGroup g, DuplicateGroup o) =>
      o.items.length > g.items.length && g.items.every(o.items.contains);
  return [
    for (final g in all)
      if (!ignored.contains(g.key) && !all.any((o) => inside(g, o))) g,
  ]..sort((a, b) => a.items.first.createdAt.compareTo(b.items.first.createdAt));
}

bool _sameEdition(Item a, Item b) {
  bool differ(String? x, String? y) =>
      x != null &&
      y != null &&
      x.trim().isNotEmpty &&
      y.trim().isNotEmpty &&
      x.trim().toLowerCase() != y.trim().toLowerCase();
  return !differ(a.isbn13, b.isbn13) && !differ(a.publisher, b.publisher);
}
