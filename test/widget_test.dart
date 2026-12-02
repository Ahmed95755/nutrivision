import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/main.dart';
import 'package:nutrivision/features/onboarbing/onboarding_page.dart';

void main() {
  testWidgets('NutriVision opens the onboarding screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NutriVisionApp(useGoogleFonts: false));

    expect(find.byType(OnboardingPage), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
