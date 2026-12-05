import 'package:integration_test/integration_test_driver.dart';

/// Host side of `flutter drive` (PLAN_V5 phase 44): writes what the test
/// reports (frame timings) to build/integration_response_data.json.
Future<void> main() => integrationDriver();
