import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];

  List<Expense> get expenses => _expenses;

  double get total {
    return _expenses.fold(0, (sum, e) => sum + e.amount);
  }

  Future<void> loadExpenses() async {
    final box = await Hive.openBox<Expense>('expenses');
    _expenses = box.values.toList();
    notifyListeners();
  }

  void addExpense(String title, double amount) {
    final expense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
    );
    _expenses.add(expense);
    _saveToHive();
    notifyListeners();
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    _saveToHive();
    notifyListeners();
  }

  void _saveToHive() async {
    final box = await Hive.openBox<Expense>('expenses');
    await box.clear();
    await box.addAll(_expenses);
  }
}