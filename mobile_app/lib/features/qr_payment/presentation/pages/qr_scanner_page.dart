import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../notifier/qr_payment_notifier.dart';
import '../../domain/entities/payment_entity.dart';
import '../../../../widgets/top_notification.dart';
import '../../../../notifications/notification_service.dart';
import '../../../../notifications/notification_model.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  final TextEditingController _manualController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR to Pay'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Consumer<QRPaymentNotifier>(
        builder: (context, notifier, child) {
          if (notifier.currentPayment != null) {
            return _buildPaymentConfirmation(context, notifier);
          }

          // On web, show manual QR data entry (camera not available)
          if (kIsWeb) {
            return _buildWebFallback(context, notifier);
          }

          // On mobile, use native QR scanner
          return _buildMobileScanner(context, notifier);
        },
      ),
    );
  }

  /// Web fallback: manual QR data entry field
  Widget _buildWebFallback(BuildContext context, QRPaymentNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 100, color: Colors.deepPurple.withOpacity(0.3)),
          const SizedBox(height: 24),
          const Text(
            'QR Scanner',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Camera scanning is not available on web.\nEnter QR data manually to test:',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _manualController,
            decoration: InputDecoration(
              labelText: 'QR Data',
              hintText: 'e.g. donation:CharityName:50:ReliefFund',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.qr_code),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_manualController.text.isNotEmpty) {
                  notifier.parseQRCode(_manualController.text);
                }
              },
              icon: const Icon(Icons.send),
              label: const Text('Process QR Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          if (notifier.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Text(
                notifier.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  /// Mobile: native QR camera scanner (lazy-imported to avoid web compilation error)
  Widget _buildMobileScanner(BuildContext context, QRPaymentNotifier notifier) {
    // This will never run on web, so qr_code_scanner won't cause issues
    return FutureBuilder(
      future: _loadMobileScanner(),
      builder: (context, snapshot) {
        return Column(
          children: [
            Expanded(
              flex: 4,
              child: Container(
                color: Colors.black,
                child: const Center(
                  child: Text(
                    'Camera scanner loading...\nPoint camera at a QR code',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Scan merchant QR code to proceed',
                        style: TextStyle(fontSize: 16),
                      ),
                      if (notifier.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            notifier.error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadMobileScanner() async {
    // Placeholder for native camera initialization
  }

  Widget _buildPaymentConfirmation(BuildContext context, QRPaymentNotifier notifier) {
    final payment = notifier.currentPayment!;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            payment.type == PaymentType.donation ? Icons.favorite : Icons.payment,
            size: 80,
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 24),
          Text(
            'Confirm ${payment.type.name} Payment',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          _buildInfoRow('Merchant', payment.merchant),
          _buildInfoRow('Amount', '৳${payment.amount.toStringAsFixed(2)}'),
          _buildInfoRow('Description', payment.description),
          const Spacer(),
          if (notifier.isProcessing)
            const Center(child: CircularProgressIndicator())
          else ...[
            ElevatedButton(
              onPressed: () async {
                final success = await notifier.confirmPayment();
                if (success && mounted) {
                  TopNotification.show(context, 'Payment Successful!', type: TopNotificationType.success);
                  
                  // Add persistent notification
                  NotificationService().addNotification(
                    title: 'Payment Successful',
                    message: 'Your payment of ৳${payment.amount.toStringAsFixed(2)} to ${payment.merchant} was successful.',
                    type: NotificationType.orderUpdate,
                  );
                  
                  // Stop periodic reminders
                  NotificationService().stopReminders();
                  
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Confirm & Pay Now', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: notifier.reset,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }
}
