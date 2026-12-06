import 'package:dupe/app/router.dart';
import 'package:dupe/app/widgets/global_search_bar.dart';
import 'package:dupe/features/collection/presentation/next_read/next_read_sheet.dart';
import 'package:dupe/features/releases/presentation/releases_tile.dart';
import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Plus" tab: entry points to secondary features.
class MoreScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const GlobalSearchBar()),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: Text(l10n.moreWishlist),
            onTap: () => context.go(AppRoutes.wishlist),
          ),
          ListTile(
            leading: const Icon(Icons.handshake_outlined),
            title: Text(l10n.moreLoans),
            onTap: () => context.go(AppRoutes.loans),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: Text(l10n.moreStats),
            onTap: () => context.go(AppRoutes.stats),
          ),
          ListTile(
            key: const Key('moreNextRead'),
            leading: const Icon(Icons.casino_outlined),
            title: Text(l10n.moreNextRead),
            subtitle: Text(l10n.moreNextReadSubtitle),
            onTap: () => showNextRead(context),
          ),
          const ReleasesTile(),
          ListTile(
            key: const Key('moreOnline'),
            leading: const Icon(Icons.chrome_reader_mode_outlined),
            title: Text(l10n.moreOnline),
            subtitle: Text(l10n.moreOnlineSubtitle),
            onTap: () => context.go(AppRoutes.onlineReads),
          ),
          ListTile(
            key: const Key('moreSuggestions'),
            leading: const Icon(Icons.auto_awesome_outlined),
            title: Text(l10n.moreSuggestions),
            subtitle: Text(l10n.moreSuggestionsSubtitle),
            onTap: () => context.go(AppRoutes.suggestions),
          ),
          ListTile(
            key: const Key('moreQuality'),
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(l10n.qualityTitle),
            subtitle: Text(l10n.qualitySubtitle),
            onTap: () => context.go(AppRoutes.quality),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l10n.moreSettings),
            subtitle: Text(l10n.moreSettingsSubtitle),
            onTap: () => context.go(AppRoutes.settings),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.moreAbout),
            onTap: () => context.go(AppRoutes.about),
          ),
        ],
      ),
    );
  }
}
