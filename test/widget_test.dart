import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/main.dart';

void main() {
  testWidgets('Nutrition Assistant UI renders initial conversation and prompts',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Nutrivision());

    expect(find.text('Nutrition Assistant'), findsOneWidget);
    expect(find.text('Ask anything about balanced eating.'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('Hi there! 👋'), findsOneWidget);
    expect(
      find.text('How can I make my breakfast more balanced?'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Try combining 3 things:'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Try combining 3 things:'), findsOneWidget);
    expect(find.text('QUICK PROMPTS'), findsOneWidget);
    expect(find.text('Easy breakfast ideas'), findsOneWidget);
    expect(find.text('Healthy snacks'), findsOneWidget);
    expect(find.text('Ask a nutrition question...'), findsOneWidget);
    expect(
      find.text('AI can make mistakes. Check important nutrition advice.'),
      findsOneWidget,
    );
  });

  testWidgets('Tapping a quick prompt sends a message and receives a reply',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Nutrivision());

    await tester.tap(find.text('Healthy snacks'));
    await tester.pumpAndSettle();

    expect(find.text('Balanced snack ideas:'), findsOneWidget);
  });

  testWidgets('Typing a custom question and tapping send appends messages',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Nutrivision());

    await tester.enterText(
      find.byType(TextField),
      'What should I eat after a workout?',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();

    expect(find.text('What should I eat after a workout?'), findsOneWidget);
    expect(find.text('Here is a balanced approach:'), findsOneWidget);
  });
}
