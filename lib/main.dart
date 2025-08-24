import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const ExpenseTrackerHome(),
    );
  }
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });
}

enum ExpenseCategory {
  food,
  bills,
  entertainment,
  transport,
  shopping,
  other,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get name {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.bills:
        return 'Bills';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.transport:
        return 'Transportation';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.restaurant;
      case ExpenseCategory.bills:
        return Icons.receipt;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      case ExpenseCategory.transport:
        return Icons.directions_car;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag;
      case ExpenseCategory.other:
        return Icons.more_horiz;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFF2196F3); // Blue
      case ExpenseCategory.bills:
        return const Color(0xFFF44336); // Red
      case ExpenseCategory.entertainment:
        return const Color(0xFF9C27B0); // Purple
      case ExpenseCategory.transport:
        return const Color(0xFF4CAF50); // Green
      case ExpenseCategory.shopping:
        return const Color(0xFFFF9800); // Orange
      case ExpenseCategory.other:
        return const Color(0xFF607D8B); // Blue Grey
    }
  }
}

enum ActionType {
  addExpense,
  setBudget,
  updateIncome,
}

extension ActionTypeExtension on ActionType {
  String get name {
    switch (this) {
      case ActionType.addExpense:
        return 'Add Expense';
      case ActionType.setBudget:
        return 'Set Budget';
      case ActionType.updateIncome:
        return 'Update Income';
    }
  }

  IconData get icon {
    switch (this) {
      case ActionType.addExpense:
        return Icons.add_shopping_cart;
      case ActionType.setBudget:
        return Icons.trending_up;
      case ActionType.updateIncome:
        return Icons.account_balance_wallet;
    }
  }
}

class ExpenseTrackerHome extends StatefulWidget {
  const ExpenseTrackerHome({super.key});

  @override
  State<ExpenseTrackerHome> createState() => _ExpenseTrackerHomeState();
}

class _ExpenseTrackerHomeState extends State<ExpenseTrackerHome> {
  int _currentIndex = 0; // Home tab first (index 0)
  double _income = 1362.00;
  Map<ExpenseCategory, double> _budgets = {
    ExpenseCategory.food: 150.00,
    ExpenseCategory.bills: 200.00,
    ExpenseCategory.entertainment: 100.00,
    ExpenseCategory.transport: 80.00,
    ExpenseCategory.shopping: 120.00,
  };
  
  final List<Expense> _expenses = [
    Expense(
      id: '1',
      title: 'Nyama Choma',
      amount: 100.00,
      date: DateTime(2025, 7, 23),
      category: ExpenseCategory.food,
    ),
    Expense(
      id: '2',
      title: 'Electricity',
      amount: 100.00,
      date: DateTime(2025, 7, 22),
      category: ExpenseCategory.bills,
    ),
    Expense(
      id: '3',
      title: 'Smith Sumbua',
      amount: 150.00,
      date: DateTime(2025, 7, 22),
      category: ExpenseCategory.entertainment,
    ),
  ];

  double get _totalExpenses {
    return _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double get _balance {
    return _income - _totalExpenses;
  }

  Map<ExpenseCategory, double> get _categoryTotals {
    Map<ExpenseCategory, double> totals = {};
    for (var expense in _expenses) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void _addExpense(Expense expense) {
    setState(() {
      _expenses.add(expense);
    });
  }

  void _deleteExpense(String id) {
    setState(() {
      _expenses.removeWhere((expense) => expense.id == id);
    });
  }

  void _updateIncome(double newIncome) {
    setState(() {
      _income = newIncome;
    });
  }

  void _updateBudget(ExpenseCategory category, double budget) {
    setState(() {
      _budgets[category] = budget;
    });
  }

  void _showAddExpenseModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AddExpenseModal(onAddExpense: _addExpense),
    );
  }

  void _showIncomeModal() {
    showDialog(
      context: context,
      builder: (ctx) => IncomeModal(
        currentIncome: _income,
        onUpdateIncome: _updateIncome,
      ),
    );
  }

  void _showBudgetModal() {
    showDialog(
      context: context,
      builder: (ctx) => BudgetModal(
        budgets: _budgets,
        onUpdateBudget: _updateBudget,
      ),
    );
  }

  void _handleActionSelection(ActionType actionType) {
    switch (actionType) {
      case ActionType.addExpense:
        _showAddExpenseModal();
        break;
      case ActionType.setBudget:
        _showBudgetModal();
        break;
      case ActionType.updateIncome:
        _showIncomeModal();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        elevation: 0,
        actions: [
          PopupMenuButton<ActionType>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            itemBuilder: (context) => ActionType.values.map((actionType) {
              return PopupMenuItem<ActionType>(
                value: actionType,
                child: Row(
                  children: [
                    Icon(actionType.icon, size: 20),
                    const SizedBox(width: 12),
                    Text(actionType.name),
                  ],
                ),
              );
            }).toList(),
            onSelected: _handleActionSelection,
            color: Colors.white,
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(8),
            child: const Chip(
              label: Text('Premium', style: TextStyle(color: Colors.white, fontSize: 12)),
              backgroundColor: Colors.orange,
            ),
          ),
        ],
      ),
      body: _currentIndex == 0 ? _buildHomeTab() : _buildReportsTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'Reports',
          ),
        ],
      ),

    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Financial Summary Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Financial Summary',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Income: KSh ${_income.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Expenses: KSh ${_totalExpenses.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Balance: KSh ${_balance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_expenses.length} transactions',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Category Breakdown
          const Text(
            'Category Breakdown',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: _categoryTotals.entries.take(3).map((entry) {
              double budget = _budgets[entry.key] ?? 0.0;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        entry.key.name,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'KSh ${entry.value.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      if (budget > 0)
                        Text(
                          'Budget: KSh ${budget.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                        )
                      else
                        Text(
                          'No Budget set',
                          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24),
          
          // Expenses List
          const Text(
            'Expenses',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          
          ..._expenses.map((expense) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Card(
                elevation: 1,
                color: Colors.white,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: expense.category.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      expense.category.icon,
                      color: expense.category.color,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    expense.title,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${expense.category.name} • ${DateFormat('dd/MM/yyyy').format(expense.date)}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'KSh ${expense.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _deleteExpense(expense.id),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.delete,
                            color: Colors.red[600],
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildReportsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pie Chart
          Container(
            height: 300,
            child: Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Spending by Category',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: CustomPaint(
                        size: const Size(200, 200),
                        painter: PieChartPainter(_categoryTotals),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Monthly Summary
          const Text(
            'Monthly Summary',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          
          ..._categoryTotals.entries.map((entry) {
            double budget = _budgets[entry.key] ?? 0.0;
            double percentage = budget > 0 ? (entry.value / budget) : 0.0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key.name,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Container(
                        width: 50,
                        height: 4,
                        decoration: BoxDecoration(
                          color: entry.key.color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Spent: KSh ${entry.value.toStringAsFixed(2)}${budget > 0 ? ' / Budget: KSh ${budget.toStringAsFixed(2)}' : ''}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  if (budget > 0) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: percentage.clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[200],
                      color: percentage > 1.0 ? Colors.red : entry.key.color,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(percentage * 100).toStringAsFixed(1)}% of budget',
                      style: TextStyle(
                        color: percentage > 1.0 ? Colors.red : Colors.grey[600],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final Map<ExpenseCategory, double> categoryTotals;

  PieChartPainter(this.categoryTotals);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 3;
    
    double total = categoryTotals.values.fold(0, (sum, value) => sum + value);
    if (total == 0) return;
    
    double startAngle = -math.pi / 2;
    
    for (var entry in categoryTotals.entries) {
      double sweepAngle = (entry.value / total) * 2 * math.pi;
      
      final paint = Paint()
        ..color = entry.key.color
        ..style = PaintingStyle.fill;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      
      // Draw labels
      double labelAngle = startAngle + sweepAngle / 2;
      double labelRadius = radius * 0.7;
      double labelX = center.dx + labelRadius * math.cos(labelAngle);
      double labelY = center.dy + labelRadius * math.sin(labelAngle);
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'KSh ${entry.value.toStringAsFixed(0)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      
      textPainter.paint(
        canvas,
        Offset(
          labelX - textPainter.width / 2,
          labelY - textPainter.height / 2,
        ),
      );
      
      startAngle += sweepAngle;
    }
    
    // Draw center circle (donut hole)
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, radius * 0.4, centerPaint);
    
    // Draw category name in center
    final centerTextPainter = TextPainter(
      text: const TextSpan(
        text: 'Food\nKSh 100.00',
        style: TextStyle(
          color: Colors.blue,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    centerTextPainter.layout();
    centerTextPainter.paint(
      canvas,
      Offset(
        center.dx - centerTextPainter.width / 2,
        center.dy - centerTextPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AddExpenseModal extends StatefulWidget {
  final Function(Expense) onAddExpense;

  const AddExpenseModal({super.key, required this.onAddExpense});

  @override
  State<AddExpenseModal> createState() => _AddExpenseModalState();
}

class _AddExpenseModalState extends State<AddExpenseModal> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.other;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitData() {
    final enteredTitle = _titleController.text;
    final enteredAmount = double.tryParse(_amountController.text);

    if (enteredTitle.isEmpty || enteredAmount == null || enteredAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid title and amount!'),
        ),
      );
      return;
    }

    final expense = Expense(
      id: DateTime.now().toString(),
      title: enteredTitle,
      amount: enteredAmount,
      date: _selectedDate,
      category: _selectedCategory,
    );

    widget.onAddExpense(expense);
    Navigator.of(context).pop();
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    ).then((pickedDate) {
      if (pickedDate != null) {
        setState(() {
          _selectedDate = pickedDate;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Add New Expense',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: 'KSh ',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<ExpenseCategory>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: ExpenseCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(category.icon, size: 20),
                          const SizedBox(width: 8),
                          Text(category.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _presentDatePicker,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    DateFormat('dd/MM/yyyy').format(_selectedDate),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: _submitData,
                child: const Text('Add Expense'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class IncomeModal extends StatefulWidget {
  final double currentIncome;
  final Function(double) onUpdateIncome;

  const IncomeModal({
    super.key,
    required this.currentIncome,
    required this.onUpdateIncome,
  });

  @override
  State<IncomeModal> createState() => _IncomeModalState();
}

class _IncomeModalState extends State<IncomeModal> {
  late TextEditingController _incomeController;

  @override
  void initState() {
    super.initState();
    _incomeController = TextEditingController(
      text: widget.currentIncome.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _incomeController.dispose();
    super.dispose();
  }

  void _updateIncome() {
    final newIncome = double.tryParse(_incomeController.text);
    if (newIncome != null && newIncome >= 0) {
      widget.onUpdateIncome(newIncome);
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid income amount!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update Income'),
      content: TextField(
        controller: _incomeController,
        decoration: const InputDecoration(
          labelText: 'Monthly Income',
          prefixText: 'KSh ',
          border: OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _updateIncome,
          child: const Text('Update'),
        ),
      ],
    );
  }
}

class BudgetModal extends StatefulWidget {
  final Map<ExpenseCategory, double> budgets;
  final Function(ExpenseCategory, double) onUpdateBudget;

  const BudgetModal({
    super.key,
    required this.budgets,
    required this.onUpdateBudget,
  });

  @override
  State<BudgetModal> createState() => _BudgetModalState();
}

class _BudgetModalState extends State<BudgetModal> {
  late Map<ExpenseCategory, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = {};
    for (var category in ExpenseCategory.values) {
      _controllers[category] = TextEditingController(
        text: (widget.budgets[category] ?? 0.0).toStringAsFixed(2),
      );
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateBudgets() {
    for (var entry in _controllers.entries) {
      final budget = double.tryParse(entry.value.text) ?? 0.0;
      widget.onUpdateBudget(entry.key, budget);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Budgets'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: ExpenseCategory.values.length,
          itemBuilder: (context, index) {
            final category = ExpenseCategory.values[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: _controllers[category],
                decoration: InputDecoration(
                  labelText: '${category.name} Budget',
                  prefixText: 'KSh ',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(category.icon, color: category.color),
                ),
                keyboardType: TextInputType.number,
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _updateBudgets,
          child: const Text('Update'),
        ),
      ],
    );
  }
}