import 'package:flutter/material.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/usecases/process_qr_payment.dart';
import '../../data/models/payment_model.dart';
import '../../data/repositories/qr_payment_repository_impl.dart';

class QRPaymentNotifier extends ChangeNotifier {
  final ProcessQRPayment _processQRPayment = ProcessQRPayment(QRPaymentRepositoryImpl());

  PaymentRequest? _currentPayment;
  bool _isProcessing = false;
  String? _error;

  PaymentRequest? get currentPayment => _currentPayment;
  bool get isProcessing => _isProcessing;
  String? get error => _error;

  void parseQRCode(String data) {
    try {
      _currentPayment = PaymentModel.fromQRCode(data);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Invalid QR code format';
      notifyListeners();
    }
  }

  Future<bool> confirmPayment() async {
    if (_currentPayment == null) return false;

    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _processQRPayment.execute(_currentPayment!);
      _isProcessing = false;
      if (success) {
        _currentPayment = null;
      }
      notifyListeners();
      return success;
    } catch (e) {
      _isProcessing = false;
      _error = 'Payment failed: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _currentPayment = null;
    _isProcessing = false;
    _error = null;
    notifyListeners();
  }
}
