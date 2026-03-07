enum PaymentType { donation, installment, full }

class PaymentRequest {
  final PaymentType type;
  final String merchant;
  final double amount;
  final String description;

  PaymentRequest({
    required this.type,
    required this.merchant,
    required this.amount,
    required this.description,
  });

  @override
  String toString() {
    return 'PaymentRequest(type: $type, merchant: $merchant, amount: $amount, description: $description)';
  }
}
