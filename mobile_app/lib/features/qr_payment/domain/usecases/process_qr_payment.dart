import '../entities/payment_entity.dart';
import '../repositories/qr_payment_repository.dart';

class ProcessQRPayment {
  final QRPaymentRepository repository;

  ProcessQRPayment(this.repository);

  Future<bool> execute(PaymentRequest request) async {
    return await repository.processPayment(request);
  }
}
