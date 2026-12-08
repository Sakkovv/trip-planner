import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trip_planner/features/meals/fake_meal_repository.dart';
import 'package:trip_planner/features/meals/meals_notifier.dart';
import 'package:trip_planner/features/meals/meals_screen.dart';

void main() {
  Widget wrap(FakeMealRepository repo) {
    return ChangeNotifierProvider(
      create: (_) => MealsNotifier(repo),
      child: const MaterialApp(home: Scaffold(body: MealsScreen())),
    );
  }

  testWidgets('MealsScreen shows items after loading', (tester) async {
    final repo = FakeMealRepository();
    await tester.pumpWidget(wrap(repo));
    await tester.pumpAndSettle();

    expect(find.text('Spicy Arrabiata Penne'), findsOneWidget);
  });

  testWidgets('MealsScreen shows ErrorView on failure and recovers on Retry', (
    tester,
  ) async {
    final repo = FakeMealRepository(shouldFail: true);
    await tester.pumpWidget(wrap(repo));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Spicy Arrabiata Penne'), findsOneWidget);
  });

  testWidgets('MealsScreen shows EmptyView when search matches nothing', (
    tester,
  ) async {
    final repo = FakeMealRepository();
    await tester.pumpWidget(wrap(repo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'nonexistent_dish_xyz');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Блюда по запросу не найдены'), findsOneWidget);
  });
}
