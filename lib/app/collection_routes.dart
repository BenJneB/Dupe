import 'package:dupe/app/app_routes.dart';
import 'package:dupe/features/authors/presentation/author_screen.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:dupe/features/collection/domain/metadata_mapping.dart';
import 'package:dupe/features/collection/presentation/collection_tab/collection_tab_screen.dart';
import 'package:dupe/features/collection/presentation/item/item_detail_screen.dart';
import 'package:dupe/features/collection/presentation/item/item_form_screen.dart';
import 'package:dupe/features/collection/presentation/series/series_detail_screen.dart';
import 'package:dupe/features/collection/presentation/series/series_form_screen.dart';
import 'package:dupe/features/collection/presentation/series_completion/series_completion_screen.dart';
import 'package:go_router/go_router.dart';

/// The branch of a collection tab: its list and every screen opened from it
/// (series, book, author…), kept when switching tabs.
StatefulShellBranch collectionBranch(CollectionType type) =>
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: AppRoutes.base(type),
          builder: (context, state) => CollectionTabScreen(type: type),
          routes: [
            GoRoute(
              path: 'auteur',
              builder: (context, state) => AuthorScreen(
                type: type,
                name: state.uri.queryParameters['nom'] ?? '',
              ),
            ),
            GoRoute(
              path: 'nouvelle-serie',
              builder: (context, state) => SeriesFormScreen(type: type),
            ),
            GoRoute(
              path: 'serie-complete',
              builder: (context, state) => SeriesCompletionScreen(
                type: type,
                title: state.uri.queryParameters['titre'],
                seriesId: state.uri.queryParameters['serie'],
              ),
            ),
            GoRoute(
              path: 'serie/:seriesId',
              builder: (context, state) => SeriesDetailScreen(
                seriesId: state.pathParameters['seriesId']!,
              ),
              routes: [
                GoRoute(
                  path: 'modifier',
                  builder: (context, state) => SeriesFormScreen(
                    type: type,
                    seriesId: state.pathParameters['seriesId'],
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'nouvel-ouvrage',
              builder: (context, state) => ItemFormScreen(
                type: type,
                seriesId: state.uri.queryParameters['serie'],
                volumeNumber: state.uri.queryParameters['tome'],
                copyOf: state.uri.queryParameters['copie'],
                prefill: state.extra as ItemPrefill?,
              ),
            ),
            GoRoute(
              path: 'ouvrage/:itemId',
              builder: (context, state) =>
                  ItemDetailScreen(itemId: state.pathParameters['itemId']!),
              routes: [
                GoRoute(
                  path: 'modifier',
                  builder: (context, state) => ItemFormScreen(
                    type: type,
                    itemId: state.pathParameters['itemId'],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
