import 'package:dupe/core/metadata/metadata_result.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_harness.dart';
import '../../../helpers/fake_sources.dart';
import '../../../helpers/scan_helpers.dart';

// Store mode: scan type outside a tab, book owned in another edition.

void main() {
  testWidgets('scan opened outside a tab: type chosen and remembered', (
    tester,
  ) async {
    await pumpApp(tester, size: desktopSize);
    await tester.tap(find.text('Plus').last);
    await tester.pumpAndSettle();
    await openScan(tester);
    final menu = find.byKey(const Key('scanTypeMenu'));
    expect(
      find.descendant(of: menu, matching: find.text('Livres')),
      findsOneWidget,
    );

    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scanType_bd')));
    await tester.pumpAndSettle();
    await goBack(tester);
    await openScan(tester);

    expect(
      find.descendant(of: menu, matching: find.text('BD')),
      findsOneWidget,
    );
  }, variant: linux);

  testWidgets('a standalone book owned in another edition (title + author)', (
    tester,
  ) async {
    // Owned: Dune, large format, no ISBN known for the pocket one.
    const pocket = '9782266320481';
    await pumpApp(
      tester,
      size: desktopSize,
      overrides: [
        fakeMetadataSources(
          byIsbn: {
            pocket: const MetadataResult(
              source: MetadataSource.bnf,
              sourceId: 'p',
              title: 'Dune',
              authors: ['Frank Herbert'],
              publisher: 'Pocket',
            ),
            '9782070612758': const MetadataResult(
              source: MetadataSource.bnf,
              sourceId: 'n',
              title: 'Dune',
              authors: ['Ann Other'],
            ),
          },
        ),
      ],
      seed: (db) async {
        final repo = repoOf(db);
        await repo.saveItem(
          repo
              .newItem(CollectionType.livre)
              .copyWith(
                title: 'Dune',
                authors: ['Frank Herbert'],
                publisher: 'Robert Laffont',
              ),
        );
      },
    );

    await openScan(tester);
    await typeCode(tester, pocket);
    expect(find.byKey(const Key('store_owned')), findsOneWidget);
    expect(find.text('Tu as ce livre dans une autre édition'), findsOneWidget);

    // Same title by someone else: not "already owned".
    await typeCode(tester, '9782070612758');
    expect(find.byKey(const Key('store_owned')), findsNothing);
  }, variant: linux);
}
