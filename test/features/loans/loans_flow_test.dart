import 'package:dupe/app/router.dart';
import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/loans/data/loans_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_reminders.dart';
import '../../helpers/scan_helpers.dart';

late Item dune;

Future<void> seedDune(AppDatabase db) async {
  final repo = repoOf(db);
  dune = repo.newItem(CollectionType.livre).copyWith(title: 'Dune');
  await repo.saveItem(dune);
}

Future<ProviderContainer> openItem(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  );
  container.read(appRouterProvider).go(AppRoutes.item(dune.type, dune.id));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('lend an item, suggest known borrowers, mark it returned', (
    tester,
  ) async {
    final reminders = FakeLoanReminders(canSchedule: true);
    await pumpApp(tester, seed: seedDune, reminders: reminders);
    await openItem(tester);

    await tester.tap(find.byKey(const Key('lendButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('borrowerField')), 'Alice');
    await tester.pump();
    await tester.tap(find.byKey(const Key('confirmLend')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('activeLoan')), findsOneWidget);
    expect(find.text('Prêté à Alice'), findsOneWidget);
    // No due date: nothing to schedule.
    expect(reminders.scheduled, isEmpty);

    await tester.tap(find.byKey(const Key('markReturned')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lendButton')), findsOneWidget);

    // The name is suggested next time.
    await tester.tap(find.byKey(const Key('lendButton')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('borrowerField')), 'al');
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget);
  });

  testWidgets('loans screen highlights overdue loans and keeps history', (
    tester,
  ) async {
    await pumpApp(
      tester,
      seed: (db) async {
        await seedDune(db);
        final loans = LoansRepository(
          db,
          now: () => DateTime(2026, 10),
          newId: () => 'loan-1',
        );
        await loans.lend(
          dune.id,
          borrower: 'Bob',
          dueAt: DateTime(2026, 10, 15),
        );
      },
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(appRouterProvider).go(AppRoutes.loans);
    await tester.pumpAndSettle();

    expect(find.text('En cours (1)'), findsOneWidget);
    expect(find.textContaining('En retard'), findsOneWidget);
    await tester.tap(find.text('Rendu'));
    await tester.pumpAndSettle();
    expect(find.text('En cours (0)'), findsOneWidget);

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Prêté à Bob · Rendu le'), findsOneWidget);
  });

  testWidgets('history emptied after confirmation, current loans kept', (
    tester,
  ) async {
    var id = 0;
    final db = await pumpApp(
      tester,
      seed: (db) async {
        await seedDune(db);
        final loans = LoansRepository(
          db,
          now: () => DateTime(2026, 10),
          newId: () => 'loan-${++id}',
        );
        await loans.markReturned(await loans.lend(dune.id, borrower: 'Bob'));
        await loans.lend(dune.id, borrower: 'Eve');
      },
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    container.read(appRouterProvider).go(AppRoutes.loans);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('clearLoanHistory')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Le prêt rendu sera supprimé'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmClearLoanHistory')));
    await tester.pumpAndSettle();

    expect(find.text('Historique des prêts vidé'), findsOneWidget);
    expect(find.text('En cours (1)'), findsOneWidget);
    expect(find.byKey(const Key('clearLoanHistory')), findsNothing);
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();
    expect(find.text('Aucun prêt rendu'), findsOneWidget);
    // Soft-deleted, to be synced to the other devices.
    final bob = await tester.runAsync(
      () => (db.select(
        db.loansTable,
      )..where((t) => t.borrowerName.equals('Bob'))).getSingle(),
    );
    expect((bob!.deletedAt != null, bob.syncPending), (true, true));
  });
}
