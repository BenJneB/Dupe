import 'package:dupe/app/router.dart';
import 'package:dupe/features/online/data/online_reads_repository.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// On a collection series sheet: how far it is read online (reads linked
/// to that series), nothing when none is.
class SeriesOnlineProgress extends ConsumerWidget {
  const new({required this.seriesId, super.key});

  final String seriesId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reads = ref.watch(onlineReadsOfSeriesProvider(seriesId)).value;
    if (reads == null || reads.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        for (final r in reads)
          ListTile(
            key: ValueKey('seriesOnline-${r.id}'),
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: const Icon(Icons.chrome_reader_mode_outlined),
            title: Text(
              r.lastChapter == null
                  ? l10n.seriesOnlineNoChapter
                  : l10n.seriesOnlineProgress(r.lastChapter!),
            ),
            onTap: () => context.go(AppRoutes.onlineRead(r.id)),
          ),
      ],
    );
  }
}
