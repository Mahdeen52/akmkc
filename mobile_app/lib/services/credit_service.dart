import 'package:flutter/material.dart';

class CreditService {
  static final CreditService _instance = CreditService._internal();
  factory CreditService() => _instance;
  CreditService._internal();

  /// Baseline credit score
  final ValueNotifier<int> creditScoreNotifier = ValueNotifier<int>(300);

  /// Active loans count
  final ValueNotifier<int> activeLoanCountNotifier = ValueNotifier<int>(0);

  /// Increment credit score by specified amount (default 25)
  void incrementScore([int amount = 25]) {
    creditScoreNotifier.value += amount;
  }

  /// Update active loan count
  void updateActiveLoans(int count) {
    activeLoanCountNotifier.value = count;
  }

  /// Get Tier name based on score
  String getTier() {
    final score = creditScoreNotifier.value;
    if (score >= 1500) return 'Platinum';
    if (score >= 900) return 'Gold';
    if (score >= 500) return 'Silver';
    return 'Bronze';
  }

  /// Get Discount percentage based on score
  double getDiscount() {
    final score = creditScoreNotifier.value;
    if (score >= 1500) return 0.20;
    if (score >= 900) return 0.15;
    if (score >= 500) return 0.10;
    return 0.05;
  }

  /// Get Maximum spending limit based on score
  int getMaxLimit() {
    final score = creditScoreNotifier.value;
    if (score >= 1500) return 80000;
    if (score >= 900) return 40000;
    if (score >= 500) return 15000;
    return 5000;
  }

  /// Get next tier threshold and label
  Map<String, dynamic> getNextTierInfo() {
    final score = creditScoreNotifier.value;
    if (score >= 1500) return {'threshold': 1500, 'label': 'Platinum', 'max': true};
    if (score >= 900) return {'threshold': 1500, 'label': 'Platinum', 'max': false};
    if (score >= 500) return {'threshold': 900, 'label': 'Gold', 'max': false};
    return {'threshold': 500, 'label': 'Silver', 'max': false};
  }
}
