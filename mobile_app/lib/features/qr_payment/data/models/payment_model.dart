import '../../domain/entities/payment_entity.dart';

class PaymentModel extends PaymentRequest {
  PaymentModel({
    required super.type,
    required super.merchant,
    required super.amount,
    required super.description,
  });

  factory PaymentModel.fromQRCode(String data) {
    // Assuming format: type:merchant:amount:description
    final parts = data.split(':');
    if (parts.length < 3) {
      throw FormatException('Invalid QR code format');
    }

    final typeStr = parts[0].toLowerCase();
    PaymentType type;
    if (typeStr == 'donation') {
      type = PaymentType.donation;
    } else if (typeStr == 'installment') {
      type = PaymentType.installment;
    } else {
      type = PaymentType.full;
    }

    return PaymentModel(
      type: type,
      merchant: parts[1],
      amount: double.tryParse(parts[2]) ?? 0.0,
      description: parts.length > 3 ? parts[3] : '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'merchant': merchant,
      'amount': amount,
      'description': description,
    };
  }
}
