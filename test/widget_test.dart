// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/main.dart';

void main() {
  group('ExpenseTrackerApp Widget Tests', () {
    testWidgets('App displays title and initial state correctly', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Verify that app title is displayed
      expect(find.text('Expense Tracker'), findsOneWidget);

      // Verify that total expenses shows 0.00 initially
      expect(find.text('\$0.00'), findsOneWidget);

      // Verify that no expenses message is displayed
      expect(find.text('No expenses yet!'), findsOneWidget);

      // Verify that floating action button is present
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('FloatingActionButton opens add expense modal', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Tap the floating action button
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Verify that the add expense modal is displayed
      expect(find.text('Add New Expense'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Amount'), findsOneWidget);
      expect(find.text('Category'), findsOneWidget);
    });

    testWidgets('Can cancel adding expense', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Open the add expense modal
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Tap cancel button
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Verify modal is closed and we're back to main screen
      expect(find.text('Add New Expense'), findsNothing);
      expect(find.text('No expenses yet!'), findsOneWidget);
    });

    testWidgets('Adding expense with empty fields shows error', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Open the add expense modal
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Try to add expense without filling fields
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      // Verify error message is shown
      expect(find.text('Please enter valid title and amount!'), findsOneWidget);
    });

    testWidgets('Adding valid expense updates the list', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Open the add expense modal
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Fill in the form
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Test Expense');
      await tester.enterText(find.widgetWithText(TextField, 'Amount'), '25.50');

      // Add the expense
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      // Verify expense is added to the list
      expect(find.text('Test Expense'), findsOneWidget);
      expect(find.text('\$25.50'), findsOneWidget);
      
      // Verify total is updated
      expect(find.text('\$0.00'), findsNothing);
      
      // Verify no expenses message is gone
      expect(find.text('No expenses yet!'), findsNothing);
    });
  });

  group('Expense Model Tests', () {
    test('Expense object creation', () {
      final expense = Expense(
        id: '1',
        title: 'Test Expense',
        amount: 25.50,
        date: DateTime(2024, 1, 15),
        category: ExpenseCategory.food,
      );

      expect(expense.id, '1');
      expect(expense.title, 'Test Expense');
      expect(expense.amount, 25.50);
      expect(expense.category, ExpenseCategory.food);
    });

    test('ExpenseCategory extensions work correctly', () {
      expect(ExpenseCategory.food.name, 'Food');
      expect(ExpenseCategory.transport.name, 'Transport');
      expect(ExpenseCategory.entertainment.name, 'Entertainment');
      
      expect(ExpenseCategory.food.icon, Icons.restaurant);
      expect(ExpenseCategory.transport.icon, Icons.directions_car);
      
      expect(ExpenseCategory.food.color, Colors.orange);
      expect(ExpenseCategory.transport.color, Colors.blue);
    });
  });

  group('ExpenseTrackerHome State Tests', () {
    testWidgets('Total expenses calculation works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Add first expense
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Expense 1');
      await tester.enterText(find.widgetWithText(TextField, 'Amount'), '10.00');
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      // Add second expense
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Expense 2');
      await tester.enterText(find.widgetWithText(TextField, 'Amount'), '15.50');
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      // Verify total is calculated correctly
      expect(find.text('\$25.50'), findsOneWidget);
    });

    testWidgets('Expense deletion works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const ExpenseTrackerApp());

      // Add an expense first
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Test Expense');
      await tester.enterText(find.widgetWithText(TextField, 'Amount'), '20.00');
      await tester.tap(find.text('Add Expense'));
      await tester.pumpAndSettle();

      // Verify expense is there
      expect(find.text('Test Expense'), findsOneWidget);

      // Delete the expense by swiping
      await tester.drag(find.text('Test Expense'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Verify expense is deleted and back to empty state
      expect(find.text('Test Expense'), findsNothing);
      expect(find.text('No expenses yet!'), findsOneWidget);
      expect(find.text('\$0.00'), findsOneWidget);
    });
  });
}