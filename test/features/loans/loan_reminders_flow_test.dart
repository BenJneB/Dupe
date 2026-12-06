import 'package:dupe/core/database/app_database.dart';
import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/database/local_stores.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/loans/data/loan_actions.dart';
import 'package:dupe/features/loans/data/loan_reminders.dart';
import 'package:dupe/features/loans/data/loans_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_reminders.dart';
import '../../helpers/scan_helpers.dart';

// Loan reminders: notifications on desktop and Android, at start-up and on
// change.

late Item dune;

Future<void> seedDune(AppDatabase db) async {
  final repo = repoOf(db);
  dune = repo.newItem(CollectionType.livre).copyWith(title: 'Dune');
  await repo.saveItem(dune);
}

void main() {
  test('desktop: overdue loans are notified once a day at start-up', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    var now = DateTime(2026, 11, 14, 9);
    final reminders = FakeLoanReminders();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        loanRemindersProvider.overrideWithValue(reminders),
      ],
    );
    addTearDown(container.dispose);
    await seedDune(db);
    final repo = container.read(loansRepositoryProvider);
    await repo.lend(dune.id, borrower: 'Bob', dueAt: DateTime(2026, 11, 10));
    await repo.lend(dune.id, borrower: 'Eve', dueAt: DateTime(2026, 12));

    final actions = container.read(loanActionsProvider);
    await actions.notifyOverdueOnStartup();
    await actions.notifyOverdueOnStartup();
    expect(reminders.overdueShown, hasLength(1));
    expect(reminders.overdueShown.single.single.loan.borrowerName, 'Bob');

    now = now.add(const Duration(days: 1));
    await actions.notifyOverdueOnStartup();
    expect(reminders.overdueShown, hasLength(2));
    expect(
      await AppSettingsStore(db).get('loans_overdue_notified_on'),
      '2026-11-15',
    );
  });

  test('Android: a due date schedules a reminder, return cancels it', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final reminders = FakeLoanReminders(canSchedule: true);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        loanRemindersProvider.overrideWithValue(reminders),
      ],
    );
    addTearDown(container.dispose);
    await seedDune(db);

    final actions = container.read(loanActionsProvider);
    final loan = await actions.lend(
      dune,
      borrower: 'Bob',
      dueAt: DateTime.now().add(const Duration(days: 7)),
    );
    expect(reminders.scheduled, {loan.id});
    await actions.markReturned(loan);
    expect(reminders.scheduled, isEmpty);
  });

  test(
    'start-up: reminders scheduled again, returned loans cancelled',
    () async {
      // Recette N-01: after a reinstall (or for loans of another device), no
      // reminder was scheduled any more.
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final reminders = FakeLoanReminders(canSchedule: true);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          loanRemindersProvider.overrideWithValue(reminders),
        ],
      );
      addTearDown(container.dispose);
      await seedDune(db);
      final repo = container.read(loansRepositoryProvider);
      final soon = DateTime.now().add(const Duration(days: 3));
      final active = await repo.lend(dune.id, borrower: 'Bob', dueAt: soon);
      final returned = await repo.lend(dune.id, borrower: 'Eve', dueAt: soon);
      await repo.markReturned(returned);
      await repo.lend(dune.id, borrower: 'Zoé'); // No due date.
      reminders.scheduled.add(returned.id); // Left over from before.

      await container.read(loanActionsProvider).syncReminders();

      expect(reminders.scheduled, {active.id});
    },
  );

  test('a reminder will not show when notifications are off', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    LoanActions actions(FakeLoanReminders reminders) => ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        loanRemindersProvider.overrideWithValue(reminders),
      ],
    ).read(loanActionsProvider);
    final due = DateTime.now().add(const Duration(days: 1));

    final off = actions(FakeLoanReminders(canSchedule: true, allowed: false));
    expect(await off.reminderWillShow(due), isFalse);
    expect(await off.reminderWillShow(null), isTrue);
    expect(
      await actions(FakeLoanReminders(canSchedule: true)).reminderWillShow(due),
      isTrue,
    );
    // Desktop: no scheduled reminders, nothing to warn about.
    expect(
      await actions(FakeLoanReminders(allowed: false)).reminderWillShow(due),
      isTrue,
    );
  });

  test('Android: a loan already overdue is notified at start-up', () async {
    // A loan synced from a computer, or due today after the reminder time:
    // no reminder can be scheduled any more.
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final reminders = FakeLoanReminders(canSchedule: true);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 14, 9)),
        loanRemindersProvider.overrideWithValue(reminders),
      ],
    );
    addTearDown(container.dispose);
    await seedDune(db);
    await container
        .read(loansRepositoryProvider)
        .lend(dune.id, borrower: 'Bob', dueAt: DateTime(2026, 11, 10));

    await container.read(loanActionsProvider).notifyOverdueOnStartup();

    expect(reminders.overdueShown.single.single.loan.borrowerName, 'Bob');
  });

  test('start-up: the reminder of a deleted volume is cancelled', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final reminders = FakeLoanReminders(canSchedule: true);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        loanRemindersProvider.overrideWithValue(reminders),
      ],
    );
    addTearDown(container.dispose);
    await seedDune(db);
    final loan = await container
        .read(loanActionsProvider)
        .lend(
          dune,
          borrower: 'Bob',
          dueAt: DateTime.now().add(const Duration(days: 3)),
        );
    expect(reminders.scheduled, {loan.id});

    await container.read(collectionRepositoryProvider).deleteItem(dune.id);
    await container.read(loanActionsProvider).syncReminders();

    expect(reminders.scheduled, isEmpty);
  });
}
