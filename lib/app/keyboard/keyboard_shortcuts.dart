import 'dart:async';

import 'package:dupe/app/keyboard/page_shortcuts.dart';
import 'package:dupe/app/keyboard/shortcuts_help_dialog.dart';
import 'package:dupe/app/router.dart';
import 'package:dupe/core/sync/sync_controller.dart';
import 'package:dupe/features/collection/domain/collection_type.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide keyboard shortcuts on computers (PLAN_V5 phase 43): Ctrl+F
/// search, Ctrl+N new book in the current tab, Ctrl+1…5 tabs, Escape back,
/// F5 sync, F1 / Ctrl+/ help. Wraps the router's navigator: keys a screen or
/// a text field does not use reach it. Only Escape works while typing.
class KeyboardShortcuts extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!keyboardShortcutsEnabled) return child;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => event is KeyDownEvent && _handle(ref, event)
          ? KeyEventResult.handled
          : KeyEventResult.ignored,
      child: child,
    );
  }

  /// Tab index of each digit key, top row or numpad.
  static final Map<LogicalKeyboardKey, int> _tabKeys = {
    LogicalKeyboardKey.digit1: 0,
    LogicalKeyboardKey.digit2: 1,
    LogicalKeyboardKey.digit3: 2,
    LogicalKeyboardKey.digit4: 3,
    LogicalKeyboardKey.digit5: 4,
    LogicalKeyboardKey.numpad1: 0,
    LogicalKeyboardKey.numpad2: 1,
    LogicalKeyboardKey.numpad3: 2,
    LogicalKeyboardKey.numpad4: 3,
    LogicalKeyboardKey.numpad5: 4,
  };

  bool _handle(WidgetRef ref, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) return _back();
    if (isTyping) return false;
    final ctrl = HardwareKeyboard.instance.isControlPressed;
    final router = ref.read(appRouterProvider);
    if (!ctrl) {
      if (key == LogicalKeyboardKey.f5) {
        unawaited(ref.read(syncControllerProvider.notifier).syncNow());
        return true;
      }
      if (key == LogicalKeyboardKey.f1) return _help(router);
      return false;
    }
    if (key == LogicalKeyboardKey.keyF) {
      unawaited(router.push<void>(AppRoutes.search));
      return true;
    }
    if (key == LogicalKeyboardKey.keyN) {
      final type = _currentType(router);
      if (type == null) return false;
      unawaited(router.push<void>(AppRoutes.newItem(type)));
      return true;
    }
    if (key == LogicalKeyboardKey.slash || event.character == '/') {
      return _help(router);
    }
    final tab = _tabKeys[key];
    if (tab == null) return false;
    router.go(
      tab < CollectionType.values.length
          ? AppRoutes.base(CollectionType.values[tab])
          : AppRoutes.more,
    );
    return true;
  }

  /// The page (or dialog, menu) the focus is in goes back; nothing on a tab's
  /// root. Pop guards (unsaved form) still apply.
  bool _back() {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return false;
    Navigator.maybePop(context);
    return true;
  }

  bool _help(GoRouter router) {
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context == null) return false;
    unawaited(showShortcutsHelp(context));
    return true;
  }

  /// Collection type of the tab shown (null in "Plus" and full-screen pages).
  static CollectionType? _currentType(GoRouter router) {
    final path = router.state.uri.path;
    for (final type in CollectionType.values) {
      final base = AppRoutes.base(type);
      if (path == base || path.startsWith('$base/')) return type;
    }
    return null;
  }
}
