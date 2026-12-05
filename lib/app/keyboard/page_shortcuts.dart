import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Keyboard shortcuts exist on computers only (PLAN_V5 phase 43): never on
/// Android, where a hardware keyboard is rare and keys may differ.
bool get keyboardShortcutsEnabled => switch (defaultTargetPlatform) {
  TargetPlatform.linux || TargetPlatform.windows => true,
  _ => false,
};

/// Whether a text field has the focus: shortcuts other than Escape are then
/// left to the typing.
bool get isTyping =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>() !=
    null;

/// Shortcuts of one screen (item sheet: Delete, Ctrl+E), on computers only
/// and never while typing. The screen takes the focus so that its keys reach
/// it without a click first.
class PageShortcuts extends StatelessWidget {
  const new({required this.bindings, required this.child, super.key});

  final Map<ShortcutActivator, VoidCallback> bindings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!keyboardShortcutsEnabled) return child;
    return CallbackShortcuts(
      bindings: {
        for (final MapEntry(:key, :value) in bindings.entries)
          key: () {
            if (!isTyping) value();
          },
      },
      child: Focus(autofocus: true, child: child),
    );
  }
}
