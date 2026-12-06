import 'package:dupe/features/collection/domain/enums.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('VolumeGrid.compute', () {
    test('series of 10 with 7 owned has 3 missing (phase 1 criterion)', () {
      final grid = VolumeGrid.compute(
        items: [for (var n = 1; n <= 7; n++) testItem('i$n', volume: '$n')],
        totalVolumes: 10,
        followed: true,
      );

      expect(grid.slots, hasLength(10));
      expect(grid.ownedCount, 7);
      expect(grid.missingNumbers, [8, 9, 10]);
      expect(grid.isComplete, isFalse);
      expect(
        grid.slots.map((s) => s.status).skip(7),
        everyElement(VolumeSlotStatus.missing),
      );
    });

    test(
      '"Ajouter des tomes" proposes to fill gaps, not an unknown volume',
      () {
        VolumeGrid grid(List<String?> volumes, {int? total}) =>
            VolumeGrid.compute(
              items: [
                for (final (i, v) in volumes.indexed)
                  testItem('i$i', volume: v),
              ],
              totalVolumes: total,
              followed: true,
            );

        // Jumeaux Fowl 1 and 3 (plus an unnumbered copy): up to 3, not 4.
        expect(grid(['1', '3', null]).suggestedRangeEnd, 3);
        expect(grid(['1', '2']).suggestedRangeEnd, 3);
        expect(grid(['1', '3'], total: 12).suggestedRangeEnd, 12);
        expect(grid([]).suggestedRangeEnd, 1);
      },
    );

    test('"Tome I" fills volume 1, not a slot of its own', () {
      // Oneira, l'ère des souverains: the BnF numbers its first volume "I".
      final grid = VolumeGrid.compute(
        items: [
          testItem('t1', volume: 'I'),
          testItem('t2', volume: '2'),
        ],
        totalVolumes: null,
        followed: true,
      );

      expect(grid.slots.map((s) => s.label), ['1', '2']);
      expect(grid.slots.first.item?.id, 't1');
      expect(grid.missingNumbers, isEmpty);
    });

    test('a volume without number is shown last as "?"', () {
      // Jumeaux Fowl 1 in Folio: the BnF record has no volume number.
      final grid = VolumeGrid.compute(
        items: [
          testItem('t2', volume: '2'),
          testItem('t1'),
        ],
        totalVolumes: null,
        followed: true,
      );

      expect(grid.slots.map((s) => s.label), ['1', '2', '?']);
      expect(grid.slots.last.item?.id, 't1');
      expect(grid.slots.last.status, VolumeSlotStatus.owned);
      // Its number is unknown: volume 1 stays missing.
      expect(grid.missingNumbers, [1]);
    });

    test('wished volumes are shown as wished and still count as missing', () {
      final grid = VolumeGrid.compute(
        items: [
          testItem('a', volume: '1'),
          testItem('b', volume: '2', ownership: Ownership.envie),
        ],
        totalVolumes: 3,
        followed: true,
      );

      expect(grid.slots[1].status, VolumeSlotStatus.wished);
      expect(grid.missingNumbers, [2, 3]);
    });

    test('loaned volumes are owned and flagged as loaned', () {
      final grid = VolumeGrid.compute(
        items: [testItem('a', volume: '1')],
        totalVolumes: 1,
        followed: true,
        loanedItemIds: {'a'},
      );

      expect(grid.slots.single.status, VolumeSlotStatus.loaned);
      expect(grid.ownedCount, 1);
      expect(grid.isComplete, isTrue);
    });

    test('unknown total: grid extends to the highest known number', () {
      final grid = VolumeGrid.compute(
        items: [
          testItem('a', volume: '1'),
          testItem('b', volume: '4'),
        ],
        totalVolumes: null,
        followed: true,
      );

      expect(grid.slots.map((s) => s.label), ['1', '2', '3', '4']);
      expect(grid.missingNumbers, [2, 3]);
      expect(grid.isComplete, isFalse);
    });

    test('unknown total: every owned volume counts, specials too', () {
      // Recette 2026-11-19: La clé des vents as "3,5", L'assassin royal
      // "Première époque" were not counted.
      final grid = VolumeGrid.compute(
        items: [
          testItem('a', volume: '1'),
          testItem('b', volume: '3,5'),
          testItem('c', volume: 'Première époque'),
          testItem('d'),
          testItem('e', volume: '2', ownership: Ownership.envie),
          testItem('f', volume: '0'),
        ],
        totalVolumes: null,
        followed: true,
      );

      // Volume "0" is shown (with the specials) and counted, as in the list.
      expect(grid.slots.map((s) => s.label), contains('0'));
      expect(grid.ownedCount, 5);
    });

    test('owned volume beyond total extends the grid without counting', () {
      final grid = VolumeGrid.compute(
        items: [testItem('a', volume: '3')],
        totalVolumes: 2,
        followed: true,
      );

      expect(grid.slots, hasLength(3));
      expect(grid.ownedCount, 0);
      expect(grid.missingNumbers, [1, 2]);
    });

    test('special volumes come after numbered ones in natural order', () {
      final grid = VolumeGrid.compute(
        items: [
          testItem('a', volume: 'HS 2'),
          testItem('b', volume: 'HS 1'),
          testItem('c', volume: '1.5'),
          testItem('d', volume: '01'),
        ],
        totalVolumes: 1,
        followed: true,
      );

      expect(grid.slots.map((s) => s.label), ['1', '1.5', 'HS 1', 'HS 2']);
    });

    test('owned variant wins over a wished duplicate', () {
      final grid = VolumeGrid.compute(
        items: [
          testItem('w', volume: '1', ownership: Ownership.envie),
          testItem('o', volume: '1'),
        ],
        totalVolumes: 1,
        followed: true,
      );

      expect(grid.slots.single.item!.id, 'o');
    });

    test('not followed series report no missing volumes', () {
      final grid = VolumeGrid.compute(
        items: [testItem('a', volume: '1')],
        totalVolumes: 5,
        followed: false,
      );

      expect(grid.missingNumbers, isEmpty);
      expect(grid.slots, hasLength(5));
    });

    test('to read: owned volumes of which no copy has been read', () {
      final grid = VolumeGrid.compute(
        items: [
          testItem('a', volume: '1'),
          // Volume 2 in two editions, one of them read.
          testItem('b1', volume: '2'),
          testItem('b2', volume: '2').copyWith(readingStatus: ReadingStatus.lu),
          testItem(
            'c',
            volume: '3',
          ).copyWith(readingStatus: ReadingStatus.enCours),
          testItem('d', volume: '4', ownership: Ownership.envie),
        ],
        totalVolumes: 4,
        followed: true,
      );

      expect(grid.toReadCount, 2);
      expect(grid.slots[1].copies, hasLength(2));
    });
  });
}
