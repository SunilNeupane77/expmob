import 'package:uuid/uuid.dart';

const uuid = Uuid();

enum ExpenseCategory {
  food,
  transportation,
  utilities,
  entertainment,
  shopping,
  health,
  other
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;

  Expense({
    String? id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  }) : id = id ?? uuid.v4();

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category.index,
    };
  }

  // Create from JSON
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      title: json['title'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      category: ExpenseCategory.values[json['category']],
    );
  }
}

// Helper extension to get category icons and colors
extension CategoryExtension on ExpenseCategory {
  String get name {
    return toString().split('.').last;
  }

  String get icon {
    switch (this) {
      case ExpenseCategory.food:
        return '🍕';
      case ExpenseCategory.transportation:
        return '🚗';
      case ExpenseCategory.utilities:
        return '💡';
      case ExpenseCategory.entertainment:
        return '🎬';
      case ExpenseCategory.shopping:
        return '🛒';
      case ExpenseCategory.health:
        return '💊';
      case ExpenseCategory.other:
        return '📦';
    }
  }
}
