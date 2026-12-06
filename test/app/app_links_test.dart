import 'package:dupe/app/app_links.dart';
import 'package:dupe/app/app_routes.dart';
import 'package:dupe/core/notifications/local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each internal link leads to its screen', () {
    expect(targetOfLink(AppLinks.scan), (
      route: AppRoutes.scanFor(null),
      push: true,
    ));
    expect(targetOfLink(AppLinks.releases), (
      route: AppRoutes.releases,
      push: false,
    ));
    expect(targetOfLink(AppLinks.loans), (route: AppRoutes.loans, push: false));
  });

  test('unknown links only open the app', () {
    for (final link in [
      null,
      Uri.parse('dupe://home'),
      Uri.parse('dupe://inconnu'),
      Uri.parse('https://nouveautes'),
    ]) {
      expect(targetOfLink(link), isNull, reason: '$link');
    }
  });

  test('notification payloads are read back as links', () {
    expect(linkOfPayload(AppLinks.releases.toString()), AppLinks.releases);
    expect(linkOfPayload(AppLinks.loans.toString()), AppLinks.loans);
    expect(linkOfPayload(null), isNull);
    expect(linkOfPayload(''), isNull);
  });
}
