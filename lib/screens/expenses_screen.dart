import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/expenses_manager.dart';
import '../widgets/expense_chart.dart';
import '../widgets/expense_form.dart';
import '../widgets/expense_item.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> with SingleTickerProviderStateMixin {
  final ExpensesManager _expensesManager = ExpensesManager();
  late TabController _tabController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadExpenses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoading = true;
    });
    
    await _expensesManager.loadExpenses();
    
    setState(() {
      _isLoading = false;
    });
  }

  void _openAddExpenseOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ExpenseForm(onSubmit: _addExpense),
    );
  }

  void _openEditExpenseOverlay(Expense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ExpenseForm(
        onSubmit: _editExpense,
        expense: expense,
      ),
    );
  }

  void _addExpense(Expense expense) async {
    await _expensesManager.addExpense(expense);
    setState(() {}); // Refresh UI
  }

  void _editExpense(Expense expense) async {
    await _expensesManager.editExpense(expense);
    setState(() {}); // Refresh UI
  }

  void _deleteExpense(String id) async {
    // Get index for undo functionality
    final expenseIndex = _expensesManager.expenses
        .indexWhere((expense) => expense.id == id);
    final expense = _expensesManager.expenses[expenseIndex];

    // Delete the expense
    await _expensesManager.removeExpense(id);
    setState(() {}); // Refresh UI

    // Show snackbar with undo option
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Expense deleted'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await _expensesManager.addExpense(expense);
            setState(() {}); // Refresh UI
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Tracker'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Expenses', icon: Icon(Icons.list)),
            Tab(text: 'Chart', icon: Icon(Icons.pie_chart)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Expenses list tab
                _buildExpensesList(),
                
                // Chart tab
                _buildExpensesChart(),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddExpenseOverlay,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildExpensesList() {
    final expenses = _expensesManager.expenses;
    
    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No expenses found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _openAddExpenseOverlay,
              child: const Text('Add Expense'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Summary card
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Expenses:'),
                Text(
                  '\$${_expensesManager.totalExpenses.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Expenses list
        Expanded(
          child: ListView.builder(
            itemCount: expenses.length,
            itemBuilder: (context, index) => ExpenseItem(
              expense: expenses[index],
              onEdit: _openEditExpenseOverlay,
              onDelete: _deleteExpense,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesChart() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Summary card
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Expenses:'),
                    Text(
                      '\$${_expensesManager.totalExpenses.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Chart
            ExpenseChart(
              expensesByCategory: _expensesManager.expensesByCategory,
              totalExpenses: _expensesManager.totalExpenses,
            ),
          ],
        ),
      ),
    );
  }
}
