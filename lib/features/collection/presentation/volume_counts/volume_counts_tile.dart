import 'dart:async';

import 'package:dupe/features/collection/data/volume_count_scan.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Quality → "Vérifier le nombre de tomes des séries": runs in place, like
/// the other automatic actions; the totals found wait for the user's
/// approval in "Nombres de tomes proposés" (nothing saved before).
class VolumeCountsTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scan = ref.watch(volumeCountScanProvider);
    final status = switch (scan) {
      VolumeCountScanState(running: true) => l10n.volumeCountsProgress(
        scan.done,
        scan.total,
      ),
      VolumeCountScanState(finished: true) => l10n.volumeCountsDone(
        scan.total,
        scan.proposals.length,
      ),
      _ => l10n.volumeCountsTileHelp,
    };
    return ListTile(
      key: const Key('volumeCountsTile'),
      leading: scan.running
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.functions),
      title: Text(l10n.volumeCountsTile),
      subtitle: Text(
        scan.failed > 0
            ? '$status\n${l10n.volumeCountsFailed(scan.failed)}'
            : status,
      ),
      onTap: scan.running
          ? null
          : () => unawaited(ref.read(volumeCountScanProvider.notifier).run()),
    );
  }
}
