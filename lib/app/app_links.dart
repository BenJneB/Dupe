import 'package:dupe/app/app_routes.dart';
import 'package:go_router/go_router.dart';

/// Internal `dupe://` links opened from outside the app: the home-screen
/// widget, the icon shortcut and the notifications (PLAN_V6 phase 48).
abstract final class AppLinks {
  static final Uri scan = Uri.parse('dupe://scan');
  static final Uri releases = Uri.parse('dupe://nouveautes');
  static final Uri loans = Uri.parse('dupe://prets');
}

/// Where a link leads. `push`: over the current page (the scan, so that
/// "back" returns to it); otherwise `go` (a page of the "Plus" tab).
typedef LinkTarget = ({String route, bool push});

/// Route of [link], or null (unknown link, or `dupe://home`: the app only).
LinkTarget? targetOfLink(Uri? link) {
  if (link == null || link.scheme != 'dupe') return null;
  return switch (link.host) {
    'scan' => (route: AppRoutes.scanFor(null), push: true),
    'nouveautes' => (route: AppRoutes.releases, push: false),
    'prets' => (route: AppRoutes.loans, push: false),
    _ => null,
  };
}

/// Opens [link] with [router]; nothing when its page is already shown.
void openAppLink(GoRouter router, Uri? link) {
  final target = targetOfLink(link);
  if (target == null) return;
  final current = router.routerDelegate.currentConfiguration.uri.path;
  if (current == Uri.parse(target.route).path) return;
  if (target.push) {
    // Not awaited: the scan page result is not used.
    router.push<void>(target.route).ignore();
  } else {
    router.go(target.route);
  }
}
