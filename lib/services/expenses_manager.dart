import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/expense.dart';

class ExpensesManager extends ChangeNotifier {
  List<Expense> _expenses = [];
  
  // Key for storing expenses in SharedPreferences
  static const String _storageKey = 'expenses';

  // Getter for expenses
  List<Expense> get expenses => List.unmodifiable(_expenses);

  // Calculate total expenses
  double get totalExpenses => _expenses.fold(
      0, (previousValue, expense) => previousValue + expense.amount);

  // Get expenses by category
  Map<ExpenseCategory, double> get expensesByCategory {
    final Map<ExpenseCategory, double> categoryMap = <ExpenseCategory, double>{};
    
    for (final expense in _expenses) {
      if (categoryMap.containsKey(expense.category)) {
        categoryMap[expense.category] = 
            (categoryMap[expense.category] ?? 0) + expense.amount;
      } else {
        categoryMap[expense.category] = expense.amount;
      }
    }
    
    return categoryMap;
  }

  // Initialize from storage
  Future<void> loadExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesJson = prefs.getStringList(_storageKey) ?? [];
      
      _expenses = expensesJson
          .map((json) => Expense.fromJson(jsonDecode(json)))
          .toList();
          
      // Sort by date (newest first)
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading expenses: $e');
      }
    }
  }

  // Save to storage
  Future<void> _saveExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesJson = _expenses
          .map((expense) => jsonEncode(expense.toJson()))
          .toList();
          
      await prefs.setStringList(_storageKey, expensesJson);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving expenses: $e');
      }
    }
  }

  // Add a new expense
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    // Sort by date (newest first)
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _saveExpenses();
  }

  // Remove an expense
  Future<void> removeExpense(String id) async {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
    await _saveExpenses();
  }

  // Edit an expense
  Future<void> editExpense(Expense updatedExpense) async {
    final index = _expenses.indexWhere(
        (expense) => expense.id == updatedExpense.id);
        
    if (index != -1) {
      _expenses[index] = updatedExpense;
      // Sort by date (newest first)
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
      await _saveExpenses();
    }
  }
}
