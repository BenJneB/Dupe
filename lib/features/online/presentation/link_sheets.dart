import 'package:dupe/app/error_text.dart';
import 'package:dupe/core/metadata/series_metadata.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/series_matching.dart';
import 'package:dupe/features/online/data/chapter_source.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'link_sheets.g.dart';

/// A collection series for a read: `(series: null)` = none; null when
/// dismissed.
Future<({Series? series})?> pickCollectionSeries(
  BuildContext context,
  List<Series> series,
) {
  // Normalized and sorted once; each search only filters.
  final titled = [
    for (final s in series) (series: s, normalized: normalizeTitle(s.title)),
  ]..sort((a, b) => a.series.title.compareTo(b.series.title));
  return showModalBottomSheet<({Series? series})>(
    context: context,
    isScrollControlled: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: _SearchSheet<Series>(
        fieldKey: const Key('onlineSeriesField'),
        initialQuery: '',
        results: (query) async {
          final wanted = normalizeTitle(query);
          return [
            for (final t in titled)
              if (t.normalized.contains(wanted)) t.series,
          ];
        },
        title: (s) => s.title,
        noneLabel: (l10n) => l10n.onlineSeriesNone,
      ),
    ),
  );
}

/// MangaUpdates search, asked by the user only.
@riverpod
Future<List<SeriesMetadata>> mangaUpdatesSearch(Ref ref, String query) async {
  final source = ref.watch(chapterSourceProvider);
  if (source == null || query.trim().isEmpty) return const [];
  return await source.search(query.trim());
}

/// A MangaUpdates series for a read, searched from [title].
Future<SeriesMetadata?> pickMangaUpdatesSeries(
  BuildContext context,
  WidgetRef ref,
  String title,
) async {
  final picked = await showModalBottomSheet<({SeriesMetadata? series})>(
    context: context,
    isScrollControlled: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: _SearchSheet<SeriesMetadata>(
        fieldKey: const Key('mangaUpdatesField'),
        initialQuery: title,
        results: (q) => ref.read(mangaUpdatesSearchProvider(q).future),
        title: (s) => [s.title, ?s.startYear?.toString()].join(' · '),
      ),
    ),
  );
  return picked?.series;
}

/// Search field and results, re-run on submit.
class _SearchSheet<T> extends StatefulWidget {
  const new({
    required this.fieldKey,
    required this.initialQuery,
    required this.results,
    required this.title,
    this.noneLabel,
  });

  final Key fieldKey;
  final String initialQuery;
  final Future<List<T>> Function(String query) results;
  final String Function(T) title;
  final String Function(AppLocalizations)? noneLabel;

  @override
  State<_SearchSheet<T>> createState() => _SearchSheetState<T>();
}

class _SearchSheetState<T> extends State<_SearchSheet<T>> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  late Future<List<T>> _results = widget.results(widget.initialQuery);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              key: widget.fieldKey,
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l10n.onlineSeriesSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onSubmitted: (q) => setState(() => _results = widget.results(q)),
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: _results,
              builder: (context, snapshot) => switch (snapshot) {
                AsyncSnapshot(:final error?) => Center(
                  child: Text(reportError(l10n, 'online', error)),
                ),
                AsyncSnapshot(data: final items?) => _list(l10n, items),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Built lazily: a large collection lists hundreds of series.
  Widget _list(AppLocalizations l10n, List<T> items) {
    final header = switch (widget.noneLabel) {
      final none? => ListTile(
        title: Text(none(l10n)),
        onTap: () => Navigator.pop<({T? series})>(context, (series: null)),
      ),
      null when items.isEmpty => ListTile(
        title: Text(l10n.onlineMangaUpdatesNoResult),
      ),
      null => null,
    };
    final first = header == null ? 0 : 1;
    return ListView.builder(
      itemCount: items.length + first,
      itemBuilder: (context, i) {
        if (i < first) return header;
        final item = items[i - first];
        return ListTile(
          title: Text(widget.title(item)),
          onTap: () => Navigator.pop<({T? series})>(context, (series: item)),
        );
      },
    );
  }
}
