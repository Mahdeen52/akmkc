import 'package:flutter/material.dart';
import '../models/payment.dart';
import 'package:intl/intl.dart';
import '../widgets/payment_card.dart';
import '../widgets/stat_card.dart';
import '../theme_provider.dart';
import '../services/order_service.dart';
import '../services/cart_service.dart';
import '../notifications/notification_service.dart';
import '../notifications/notification_model.dart';
import '../widgets/top_notification.dart';


class DuePaymentDashboard extends StatefulWidget {
  const DuePaymentDashboard({super.key});

  @override
  State<DuePaymentDashboard> createState() => _DuePaymentDashboardState();
}

class _DuePaymentDashboardState extends State<DuePaymentDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLogoHovered = false;

  List<Payment> get _allPayments => [...OrderService().orders];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Listen for new orders to refresh UI
    OrderService().orderCountNotifier.addListener(_onOrdersChanged);
  }

  void _onOrdersChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    OrderService().orderCountNotifier.removeListener(_onOrdersChanged);
    _tabController.dispose();
    super.dispose();
  }

  List<Payment> get _duePayments => _allPayments.where((p) => p.status == 'due').toList();
  List<Payment> get _paidPayments => _allPayments.where((p) => p.status == 'paid').toList();

  double get _totalDue => _duePayments.fold(0, (sum, item) => sum + item.amount);
  double get _totalPaid => _paidPayments.fold(0, (sum, item) => sum + item.amount);

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const lightBg = Color(0xFFF8F8F8);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: lightBg,
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: const Color(0xFF1A1A1A), // Charcoal Black
        elevation: 0,
        leadingWidth: 120,
        leading: Center(
          child: MouseRegion(
            onEnter: (_) => setState(() => _isLogoHovered = true),
            onExit: (_) => setState(() => _isLogoHovered = false),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/products'),
              child: AnimatedScale(
                scale: _isLogoHovered ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: const Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: Text(
                    'YouNeed',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                      color: gold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        centerTitle: true,
        title: const Text(
          'Due Payment',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white, // High contrast white
          ),
        ),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: NotificationService().unreadCountNotifier,
            builder: (context, unreadCount, _) {
              return ValueListenableBuilder<int>(
                valueListenable: CartService().itemCountNotifier,
                builder: (context, cartCount, _) {
                  final totalDisplayCount = unreadCount + cartCount;
                  return IconButton(
                    onPressed: () => Navigator.pushNamed(context, '/notifications'),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_outlined, color: gold, size: 20),
                        if (totalDisplayCount > 0)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFF1A1A1A), width: 1.5),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 14,
                                minHeight: 14,
                              ),
                              child: Text(
                                '$totalDisplayCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            icon: const Icon(Icons.person_outline, color: gold, size: 20),
          ),
          const SizedBox(width: 10),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.black.withOpacity(0.05), height: 1),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          // Total Summary Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Total Amount Due',
                    value: '৳${_totalDue.toStringAsFixed(0)}',
                    color: const Color(0xFFFF5252), // Urgent Red
                    onTap: _duePayments.isNotEmpty ? _showPayAllDialog : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatCard(
                    title: 'Total Amount Paid',
                    value: '৳${_totalPaid.toStringAsFixed(0)}',
                    color: const Color(0xFF4CAF50), // Success Green
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Modern Pill-style Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 52,
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0x1AD4AF37), width: 1),
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      labelColor: gold,
                      unselectedLabelColor: gold.withOpacity(0.3),
                      indicator: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: gold, width: 2),
                        ),
                      ),
                      indicatorSize: TabBarIndicatorSize.label,
                      dividerColor: Colors.transparent,
                      labelStyle: const TextStyle(
                        fontFamily: 'serif',
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 2.0,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontFamily: 'serif',
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        letterSpacing: 2.0,
                      ),
                      tabs: const [
                        Tab(text: 'ALL'),
                        Tab(text: 'DUE'),
                        Tab(text: 'PAID'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Hidden debug button for sample data
                IconButton(
                  onPressed: _generateSamples,
                  icon: const Icon(Icons.add_shopping_cart, size: 20),
                  color: isDark ? Colors.white24 : Colors.grey[300],
                  tooltip: 'Add Sample Items (Test)',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPaymentList(_allPayments),
                _buildPaymentList(_duePayments),
                _buildPaymentList(_paidPayments),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPayAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pay All Due'),
        content: Text('Are you sure you want to pay the total amount of ৳${_totalDue.toStringAsFixed(0)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _payAll();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), foregroundColor: Colors.white),
            child: const Text('Confirm Payment'),
          ),
        ],
      ),
    );
  }

  void _payAll() {
    for (var payment in _duePayments) {
      OrderService().markAsPaid(payment.id);
    }
    NotificationService().addNotification(
      title: 'Bulk Payment Completed',
      message: 'Total payment of ৳${_totalDue.toStringAsFixed(0)} has been completed successfully.',
      type: NotificationType.general,
    );
    setState(() {});
    TopNotification.show(
      context,
      'Total ৳${_totalDue.toStringAsFixed(0)} paid successfully!',
      type: TopNotificationType.success,
    );
  }

  void _generateSamples() {
    final now = DateTime.now();
    final items = [
      Payment(id: 'S1', title: 'Rice 10kg', description: 'Fresh Miniket Rice', amount: 750, date: now.subtract(const Duration(days: 2)), status: 'due', productNames: ['Rice 10kg']),
      Payment(id: 'S2', title: 'Cooking Oil 5L', description: 'Rupchanda Soyabean Oil', amount: 920, date: now.subtract(const Duration(days: 1)), status: 'due', productNames: ['Soyabean Oil 5L']),
      Payment(id: 'S3', title: 'Sugar 2kg', description: 'Fresh Refined Sugar', amount: 280, date: now, status: 'due', productNames: ['Sugar 2kg']),
    ];
    for (var item in items) {
      OrderService().addOrder(item);
    }
    TopNotification.show(context, 'Sample items added for testing!', type: TopNotificationType.info);
  }

  Widget _buildPaymentList(List<Payment> payments) {
    if (payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            Text(
              'No items found',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    const gold = Color(0xFFD4AF37);
    final dateFormat = DateFormat('MMM d, yyyy');

    return Column(
      children: [
        // Table Headers
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: gold.withOpacity(0.2), width: 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(flex: 2, child: _headerText('DATE')),
              Expanded(flex: 4, child: _headerText('DESCRIPTION')),
              Expanded(flex: 2, child: _headerText('STATUS')),
              Expanded(flex: 2, child: _headerText('AMOUNT', align: TextAlign.right)),
            ],
          ),
        ),
        // Table Rows
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 0),
            itemCount: payments.length,
            separatorBuilder: (context, index) => Divider(height: 1, color: gold.withOpacity(0.1), indent: 24, endIndent: 24),
            itemBuilder: (context, index) {
              final p = payments[index];
              final isDue = p.status == 'due';
              return InkWell(
                onTap: () => _showPaymentDetails(p),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          dateFormat.format(p.date),
                          style: TextStyle(color: Colors.black.withOpacity(0.6), fontSize: 13),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          p.title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          isDue ? 'Due' : 'Paid',
                          style: TextStyle(
                            color: isDue ? const Color(0xFFFF5252) : const Color(0xFF4CAF50),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '৳${p.amount.toStringAsFixed(0)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, fontFamily: 'serif'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _headerText(String text, {TextAlign align = TextAlign.left}) {
    return Text(
      text,
      textAlign: align,
      style: const TextStyle(
        color: Color(0xFFD4AF37),
        fontWeight: FontWeight.bold,
        fontSize: 11,
        letterSpacing: 1.0,
      ),
    );
  }

  void _showPaymentDetails(Payment payment) {
    const gold = Color(0xFFD4AF37);
    final isDue = payment.status == 'due';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: gold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    payment.title,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    payment.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: gold.withOpacity(0.7),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AMOUNT',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: gold.withOpacity(0.5),
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '৳${payment.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDue ? const Color(0xFFFF5252).withOpacity(0.05) : const Color(0xFF4CAF50).withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isDue ? const Color(0xFFFF5252).withOpacity(0.2) : const Color(0xFF4CAF50).withOpacity(0.2),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          isDue ? 'PENDING' : 'COMPLETED',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDue ? const Color(0xFFFF5252) : const Color(0xFF4CAF50),
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'DETAILS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: gold.withOpacity(0.5),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (payment.productNames != null)
                    ...payment.productNames!.map((name) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: gold, size: 16),
                          const SizedBox(width: 12),
                          Text(name, style: const TextStyle(fontSize: 14, color: Colors.black54)),
                        ],
                      ),
                    )),
                  const SizedBox(height: 48),
                  if (isDue)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _paySingle(payment);
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: gold, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text(
                          'PAY NOW',
                          style: TextStyle(color: gold, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: gold.withOpacity(0.3), width: 1),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        'DOWNLOAD INVOICE',
                        style: TextStyle(color: gold.withOpacity(0.8), fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _paySingle(Payment payment) {
    OrderService().markAsPaid(payment.id);
    NotificationService().addNotification(
      title: 'Payment Completed',
      message: 'Payment of ৳${payment.amount.toStringAsFixed(0)} for ${payment.title} has been completed.',
      type: NotificationType.general,
    );
    setState(() {});
    TopNotification.show(
      context,
      '৳${payment.amount.toStringAsFixed(0)} paid for ${payment.title}',
      type: TopNotificationType.success,
    );
  }
}
