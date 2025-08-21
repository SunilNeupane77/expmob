import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseChart extends StatelessWidget {
  final Map<ExpenseCategory, double> expensesByCategory;
  final double totalExpenses;

  const ExpenseChart({
    super.key,
    required this.expensesByCategory,
    required this.totalExpenses,
  });

  @override
  Widget build(BuildContext context) {
    // If there are no expenses, show a placeholder
    if (expensesByCategory.isEmpty || totalExpenses == 0) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: Text('No expense data to display'),
        ),
      );
    }

    // Create color map for categories
    final colorMap = {
      ExpenseCategory.food: Colors.red,
      ExpenseCategory.transportation: Colors.blue,
      ExpenseCategory.utilities: Colors.yellow,
      ExpenseCategory.entertainment: Colors.purple,
      ExpenseCategory.shopping: Colors.green,
      ExpenseCategory.health: Colors.orange,
      ExpenseCategory.other: Colors.grey,
    };

    // Create sections for pie chart
    final sections = expensesByCategory.entries.map(
      (entry) {
        final category = entry.key;
        final amount = entry.value;
        final percentage = (amount / totalExpenses * 100).toStringAsFixed(1);
        
        return PieChartSectionData(
          color: colorMap[category] ?? Colors.grey,
          value: amount,
          title: '$percentage%',
          radius: 100,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      },
    ).toList();

    return Column(
      children: [
        SizedBox(
          height: 300,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        // Legend
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: expensesByCategory.entries.map((entry) {
            final category = entry.key;
            final amount = entry.value;
            final percentage = (amount / totalExpenses * 100).toStringAsFixed(1);
            
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorMap[category],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${category.icon} ${category.name}: $percentage%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
