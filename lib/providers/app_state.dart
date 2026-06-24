import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  double _totalNetWorth = 0;
  double _totalSavings = 0;
  double _monthlyIncome = 0;
  double _monthlyExpense = 0;

  double get totalNetWorth => _totalNetWorth;
  double get totalSavings => _totalSavings;
  double get monthlyIncome => _monthlyIncome;
  double get monthlyExpense => _monthlyExpense;

  void updateTotals({
    required double netWorth,
    required double savings,
    required double income,
    required double expense,
  }) {
    _totalNetWorth = netWorth;
    _totalSavings = savings;
    _monthlyIncome = income;
    _monthlyExpense = expense;
    notifyListeners();
  }
}
