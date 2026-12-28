import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mindgrove_app/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the Mindgrove welcome experience offline', (tester) async {
    await tester.pumpWidget(const MindgroveApp());
    await tester.pumpAndSettle();
    expect(find.text('Grow your mind.\\nCalm your day.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('onboarding opens from the welcome screen', (tester) async {
    await tester.pumpWidget(const MindgroveApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to grow?'), findsOneWidget);
  });
}
