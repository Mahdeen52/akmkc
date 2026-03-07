
import 'transaction_model.dart';

// Helper to create data with correct cumulative math
final List<Transaction> mockTransactions = _generateTransactions();

List<Transaction> _generateTransactions() {
  double currentDue = 0.0; // Start with 0 debt

  final rawData = [];

  List<Transaction> list = [];
  for (var data in rawData) {
    // Capture state BEFORE transaction
    double dueBefore = currentDue;

    if (data.type == TransactionType.debit) {
      currentDue += data.amount; // Debt increases
    } else {
      currentDue -= data.amount; // Debt decreases
    }
    
    // Capture state AFTER transaction
    double dueAfter = currentDue;
    
    list.add(Transaction(
      id: data.id,
      title: data.title,
      quantity: data.qty,
      amount: data.amount,
      date: DateTime.now().subtract(data.age),
      type: data.type,
      balanceBefore: dueBefore, // New field assigned
      balanceAfter: dueAfter,
      shopName: data.shop,
      shopAddress: data.addr,
      paymentMethod: data.method,
      merchantId: data.mId,
      shopOwnerBkashId: data.oId,
      reference: data.ref,
    ));
  }
  return list;
}

class _TxnData {
  final String id, title, qty, shop, addr;
  final double amount;
  final Duration age;
  final TransactionType type;
  final String? method, mId, oId, ref;

  _TxnData(this.id, this.title, this.qty, this.amount, this.age, this.type, this.shop, this.addr, {this.method, this.mId, this.oId, this.ref});
}
