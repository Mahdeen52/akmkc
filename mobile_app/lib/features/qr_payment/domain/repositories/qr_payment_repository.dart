import '../entities/payment_entity.dart';

abstract class QRPaymentRepository {
  Future<bool> processPayment(PaymentRequest request);
}
