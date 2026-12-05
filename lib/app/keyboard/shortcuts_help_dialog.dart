import 'package:dupe/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The keyboard shortcuts of the computer version (F1, Ctrl+/, or Plus → À
/// propos → "Raccourcis clavier").
Future<void> showShortcutsHelp(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final shortcuts = [
    ('Ctrl+F', l10n.shortcutSearch),
    ('Ctrl+N', l10n.shortcutNewItem),
    ('Ctrl+1 … 5', l10n.shortcutTabs),
    (l10n.keyEscape, l10n.shortcutBack),
    ('F5', l10n.shortcutSync),
    (l10n.keyDelete, l10n.shortcutDelete),
    ('Ctrl+E', l10n.shortcutEdit),
    (l10n.keyEnter, l10n.shortcutScanEnter),
    ('F1, Ctrl+/', l10n.shortcutHelp),
  ];
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('shortcutsHelp'),
      title: Text(l10n.shortcutsTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.shortcutsHelp),
            const SizedBox(height: 8),
            for (final (keys, label) in shortcuts)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: SizedBox(
                  width: 96,
                  child: Text(
                    keys,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                title: Text(label),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    ),
  );
}
