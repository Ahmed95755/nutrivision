import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nutrivision/feature/recipe_substitutes/presentation/ui/widgets/section_header.dart';

void main() {
  testWidgets('Recipe section header fits narrow screens', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SectionHeader(
                title: 'المكونات الناقصة والبدائل',
                subtitle: 'كل المكونات متوفرة!',
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('المكونات الناقصة والبدائل'), findsOneWidget);

    expect(find.text('كل المكونات متوفرة!'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
