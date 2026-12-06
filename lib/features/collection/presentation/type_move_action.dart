import 'package:dupe/app/router.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/data/type_move.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/item.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/presentation/labels.dart';
import 'package:dupe/features/releases/data/releases_repository.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Changer d'onglet": asks for the tab, moves [item] (with its series,
/// if it has one) or [series] there, then opens it in its new tab.
Future<void> moveToOtherTab(
  BuildContext context,
  WidgetRef ref, {
  Series? series,
  Item? item,
}) async {
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(collectionRepositoryProvider);
  final seriesId = series?.id ?? item?.seriesId;
  final ofSeries =
      series ?? (seriesId == null ? null : await repo.getSeries(seriesId));
  final from = ofSeries?.type ?? item!.type;
  if (!context.mounted) return;
  final to = await showDialog<CollectionType>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.moveTabTitle),
      children: [
        if (ofSeries != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.moveTabSeriesHint(ofSeries.title)),
          ),
        for (final type in CollectionType.values)
          if (type != from)
            SimpleDialogOption(
              key: ValueKey('moveTo-${type.dbValue}'),
              onPressed: () => Navigator.pop(context, type),
              child: Text(type.label(l10n)),
            ),
      ],
    ),
  );
  if (to == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final String route;
  var joined = false;
  if (ofSeries != null) {
    final into = await repo.moveSeries(
      ofSeries,
      to,
      ref.read(releasesRepositoryProvider),
    );
    joined = into.id != ofSeries.id;
    route = item == null
        ? AppRoutes.series(to, into.id)
        : AppRoutes.item(to, item.id);
  } else {
    await repo.moveItem(item!, to);
    route = AppRoutes.item(to, item.id);
  }
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        joined
            ? l10n.movedTabJoined(to.label(l10n))
            : l10n.movedTab(to.label(l10n)),
      ),
    ),
  );
  router.go(route);
}
