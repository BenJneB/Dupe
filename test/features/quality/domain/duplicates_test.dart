import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/quality/domain/collection_quality.dart';
import 'package:dupe/features/quality/domain/duplicates.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_repositories.dart';

/// PLAN_V5 phase 41: the same book entered twice.
void main() {
  late TestEnv env;
  late Series blast;

  setUp(() {
    env = TestEnv();
    blast = env.repo.newSeries(CollectionType.bd).copyWith(title: 'Blast');
  });
  tearDown(() => env.dispose());

  /// Each item one minute after the previous one.
  Item item({String? isbn, String? volume, String? publisher, String? title}) {
    env.now = env.now.add(const Duration(minutes: 1));
    final base = volume == null
        ? env.repo.newItem(CollectionType.livre)
        : env.repo.newItem(
            CollectionType.bd,
            series: blast,
            volumeNumber: volume,
          );
    return base.copyWith(
      isbn13: isbn,
      publisher: publisher,
      title: title ?? base.title,
    );
  }

  test('the same ISBN twice, oldest first', () {
    final imported = item(isbn: '9782266320481', title: 'Dune');
    final scanned = item(isbn: '9782266320481', title: 'Dune (scan)');
    final other = item(isbn: '9782075215091');

    final groups = findDuplicates([scanned, other, imported]);

    expect(groups.single.items, [imported, scanned]);
  });

  test('the same volume of a series, "07" being "7"', () {
    final a = item(volume: '7', isbn: '9782505000001');
    final b = item(volume: '07');
    final c = item(volume: '8');

    expect(findDuplicates([a, b, c]).single.items, [a, b]);
  });

  test('two editions of a volume are not duplicates', () {
    final isbns = [
      item(volume: '1', isbn: '9782505000001'),
      item(volume: '1', isbn: '9782505000002'),
    ];
    final publishers = [
      item(volume: '2', publisher: 'Dargaud'),
      item(volume: '2', publisher: 'Le Lombard'),
    ];
    final samePublisher = [
      item(volume: '3', publisher: 'Dargaud'),
      item(volume: '3', publisher: ' dargaud'),
    ];

    final groups = findDuplicates([...isbns, ...publishers, ...samePublisher]);

    expect(groups.single.items, samePublisher);
  });

  test('same ISBN and same volume: one group, not two', () {
    final a = item(volume: '4', isbn: '9782505000004');
    final b = item(volume: '4', isbn: '9782505000004');

    expect(findDuplicates([a, b]), hasLength(1));
  });

  test('wanted copies are not shown again, whatever the order', () {
    final a = item(isbn: '9782266320481');
    final b = item(isbn: '9782266320481');
    final key = DuplicateGroup([b, a]).key;

    expect(findDuplicates([a, b], ignored: {key}), isEmpty);
    // A third copy makes a new group: shown again.
    final c = item(isbn: '9782266320481');
    expect(findDuplicates([a, b, c], ignored: {key}).single.items, [a, b, c]);
  });

  test('ignoring a group does not bring back the groups inside it', () {
    // Same ISBN for a and b: {a, b}; same volume for the three: {a, b, c}.
    final a = item(volume: '3', isbn: '9782505000003');
    final b = item(volume: '3', isbn: '9782505000003');
    final c = item(volume: '3');
    final shown = findDuplicates([a, b, c]).single;
    expect(shown.items, [a, b, c]);

    expect(findDuplicates([a, b, c], ignored: {shown.key}), isEmpty);
  });

  test('nor the pairs of editions it was made of', () {
    // a and c differ (publishers), b may be either: {a, b} and {b, c} are
    // inside {a, b, c}, the only group shown.
    final a = item(volume: '5', publisher: 'Dargaud');
    final b = item(volume: '5');
    final c = item(volume: '5', publisher: 'Le Lombard');
    final shown = findDuplicates([a, b, c]).single;
    expect(shown.items, [a, b, c]);

    expect(findDuplicates([a, b, c], ignored: {shown.key}), isEmpty);
  });

  test('Quality counts the groups', () {
    final a = item(isbn: '9782266320481');
    final b = item(isbn: '9782266320481');
    final q = computeQuality([a, b, item()], [blast]);

    expect(q.count(QualityIssue.probableDuplicate), 1);
    expect(
      computeQuality(
        [a, b],
        [blast],
        ignoredDuplicates: {
          DuplicateGroup([a, b]).key,
        },
      ).count(QualityIssue.probableDuplicate),
      0,
    );
  });
}
