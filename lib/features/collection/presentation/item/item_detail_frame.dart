import 'dart:async';

import 'package:dupe/app/keyboard/page_shortcuts.dart';
import 'package:dupe/app/router.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/presentation/confirm_delete_dialog.dart';
import 'package:dupe/features/collection/presentation/type_move_action.dart';
import 'package:dupe/features/collection/presentation/undo_delete.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Scaffold of the item sheet: its actions (add a copy, edit, delete), also
/// on the keyboard on computers (Ctrl+E, Delete; PLAN_V5 phase 43).
class ItemDetailFrame extends ConsumerWidget {
  const new({
    required this.item,
    required this.title,
    required this.body,
    super.key,
  });

  final Item item;
  final String title;
  final Widget body;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmDelete(context, l10n.deleteItemMessage(item.title));
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(collectionRepositoryProvider);
    await repo.deleteItem(item.id);
    showUndoDelete(
      messenger,
      l10n,
      l10n.itemDeleted(item.title),
      () => repo.restoreItem(item.id),
    );
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void edit() =>
        unawaited(context.push<void>(AppRoutes.itemEdit(item.type, item.id)));
    void delete() => unawaited(_delete(context, ref));
    return PageShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.delete): delete,
        const SingleActivator(LogicalKeyboardKey.keyE, control: true): edit,
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            IconButton(
              key: const Key('addCopy'),
              tooltip: l10n.addCopy,
              icon: const Icon(Icons.library_add_outlined),
              onPressed: () => context.push(
                AppRoutes.newItem(
                  item.type,
                  seriesId: item.seriesId,
                  volume: item.volumeNumber,
                  copyOf: item.id,
                ),
              ),
            ),
            IconButton(
              key: const Key('moveTab'),
              tooltip: l10n.moveTab,
              icon: const Icon(Icons.drive_file_move_outlined),
              onPressed: () => moveToOtherTab(context, ref, item: item),
            ),
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: edit,
            ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: delete,
            ),
          ],
        ),
        body: body,
      ),
    );
  }
}
