import 'dart:async';

import 'package:dupe/app/router.dart';
import 'package:dupe/app/widgets/cover_image.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/presentation/labels.dart';
import 'package:dupe/features/collection/presentation/undo_delete.dart';
import 'package:dupe/features/quality/data/quality_providers.dart';
import 'package:dupe/features/quality/domain/duplicates.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Quality → "Doublons probables" (PLAN_V5 phase 41): one card per group;
/// delete one book (with "Annuler"), or say they are wanted copies (not
/// shown again on this device). Never merged automatically.
class DuplicatesList extends ConsumerWidget {
  const new({required this.groups, super.key});

  final List<DuplicateGroup> groups;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      key: const Key('duplicatesList'),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Text(
            groups.isEmpty ? l10n.duplicatesEmpty : l10n.duplicatesHelp,
          ),
        ),
        for (final g in groups) _GroupCard(g),
      ],
    );
  }
}

class _GroupCard extends ConsumerWidget {
  const new(this.group);

  final DuplicateGroup group;

  Future<void> _delete(BuildContext context, WidgetRef ref, Item item) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(collectionRepositoryProvider);
    await repo.deleteItem(item.id);
    showUndoDelete(
      messenger,
      l10n,
      l10n.itemDeleted(item.title),
      () => repo.restoreItem(item.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMMMd(l10n.localeName);
    final isbns = group.items.map((i) => i.isbn13).toSet();
    final reason = isbns.length == 1 && isbns.single != null
        ? l10n.duplicateSameIsbn(isbns.single!)
        : l10n.duplicateSameVolume;
    return Card(
      key: ValueKey('duplicateGroup-${group.key}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(reason, style: Theme.of(context).textTheme.labelLarge),
          ),
          for (final i in group.items)
            ListTile(
              key: ValueKey('duplicateItem-${i.id}'),
              leading: CoverImage(url: i.coverUrl, width: 32, height: 48),
              title: Text(i.displayTitle(l10n)),
              subtitle: Text(
                [
                  i.ownership.label(l10n),
                  ?i.publisher,
                  ?i.isbn13,
                  l10n.duplicateAdded(date.format(i.createdAt.toLocal())),
                ].join(' · '),
              ),
              onTap: () => context.push(AppRoutes.item(i.type, i.id)),
              trailing: IconButton(
                key: ValueKey('duplicateDelete-${i.id}'),
                tooltip: l10n.duplicateDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => unawaited(_delete(context, ref, i)),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: TextButton(
                key: ValueKey('duplicateWanted-${group.key}'),
                onPressed: () => unawaited(
                  ref.read(ignoredDuplicatesProvider.notifier).add(group.key),
                ),
                child: Text(l10n.duplicateWanted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
