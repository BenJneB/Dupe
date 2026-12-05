import 'package:dupe/app/widgets/cover_image.dart';
import 'package:dupe/features/authors/presentation/author_links.dart';
import 'package:dupe/features/collection/domain/series.dart';
import 'package:dupe/features/collection/domain/volume_grid.dart';
import 'package:dupe/features/collection/presentation/labels.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Top of the series sheet: cover, title, authors, publisher, status.
class SeriesHeader extends StatelessWidget {
  const new({
    required this.series,
    required this.grid,
    required this.authors,
    super.key,
  });

  final Series series;

  /// Its first volume cover stands for a series without one.
  final VolumeGrid grid;
  final List<String> authors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final subtitleParts = [?series.publisher, ?series.collection];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CoverImage(
          url: _nonEmpty(series.coverUrl) ?? grid.firstCover,
          width: 96,
          height: 144,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(series.title, style: theme.textTheme.titleLarge),
              if (series.originalTitle case final original?)
                Text(original, style: theme.textTheme.bodyMedium),
              AuthorLinks(type: series.type, authors: authors),
              const SizedBox(height: 4),
              if (subtitleParts.isNotEmpty) Text(subtitleParts.join(' · ')),
              const SizedBox(height: 4),
              Text(
                series.statusPublication.label(l10n),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String? _nonEmpty(String? s) => s == null || s.isEmpty ? null : s;
