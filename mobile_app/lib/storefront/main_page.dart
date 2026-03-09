import 'dart:convert';
import 'dart:math';
import 'package:dashboard/storefront/application/dto/order_dto.dart';
import 'package:dashboard/storefront/application/interfaces/order_repository.dart';
import 'package:dashboard/storefront/application/interfaces/product_repository.dart';
import 'package:dashboard/storefront/entities/product.dart';
import 'package:dashboard/storefront/entities/user_context.dart';
import 'package:dashboard/bnpl/bnpl_plans_screen.dart';
import 'package:dashboard/notifications/notification_service.dart';
import 'package:dashboard/notifications/notification_model.dart';
import 'package:dashboard/services/cart_service.dart';
import 'package:dashboard/services/credit_service.dart';
import 'package:dashboard/widgets/top_notification.dart';
import 'package:flutter/material.dart';
import '../features/qr_payment/presentation/pages/qr_scanner_page.dart';
import '../services/order_service.dart';
import '../models/payment.dart';

class ShopMainPage extends StatefulWidget {
  final IProductRepository productRepository;
  final IOrderRepository orderRepository;

  const ShopMainPage({
    super.key,
    required this.productRepository,
    required this.orderRepository,
  });

  @override
  State<ShopMainPage> createState() => _ShopMainPageState();
}

class _ShopMainPageState extends State<ShopMainPage> {
  List<Product> _products = [];
  bool _isLoading = true;
  bool _isOrdering = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await widget.productRepository.getProducts();
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      // Handle error cleanly
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addToCart(int productId) {
    CartService().addToCart(productId);
    
    final total = _cartTotalPrice;
    final limit = CreditService().getMaxLimit();
    final tier = CreditService().getTier();

    if (total > limit) {
      TopNotification.show(
        context, 
        'Caution: Cart total (৳$total) exceeds your $tier limit (৳$limit).',
        type: TopNotificationType.warning,
      );
    } else {
      TopNotification.show(context, 'Added to cart', type: TopNotificationType.success);
      NotificationService().addNotification(
        title: 'Item Added to Cart',
        message: 'A new item has been added to your vault cart.',
        type: NotificationType.general,
      );
    }
  }

  void _removeFromCart(int productId) {
    CartService().removeFromCart(productId);
  }

  int get _cartItemCount {
    return CartService().itemCount;
  }

  int get _cartTotalPrice {
    int total = 0;
    CartService().items.forEach((pid, qty) {
      final product = _products.firstWhere(
        (p) => p.id == pid,
        orElse: () => Product("", "", 0, 0, ""),
      );
      total += (product.price ?? 0) * qty;
    });
    return total;
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Your Cart",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: CartService().items.isEmpty
                        ? const Center(child: Text("Cart is empty"))
                        : ListView.builder(
                            itemCount: CartService().items.length,
                            itemBuilder: (context, index) {
                              final pid = CartService().items.keys.elementAt(index);
                              final qty = CartService().items[pid]!;
                              final product = _products.firstWhere(
                                (p) => p.id == pid,
                              );

                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: product.image != null
                                      ? Image.memory(
                                          base64Decode(product.image!),
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(Icons.image, size: 50),
                                  title: Text(product.title ?? "Unknown"),
                                  subtitle: Text("\$${product.price} x $qty"),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                        ),
                                        onPressed: () {
                                          _removeFromCart(pid);
                                          setSheetState(() {}); // Update sheet
                                        },
                                      ),
                                      Text(
                                        "$qty",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                        ),
                                        onPressed: () {
                                          _addToCart(pid);
                                          setSheetState(() {}); // Update sheet
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total:",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        "\$${_cartTotalPrice}",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Original Checkout Button
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: CartService().items.isEmpty || _isOrdering
                                ? null
                                : () {
                                    Navigator.pop(context); // Close cart
                                    _processOrder();
                                  },
                            child: const Text("Pay Now"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // BNPL Button
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: CartService().items.isEmpty || _isOrdering
                                ? null
                                : () {
                                    Navigator.pop(context); // Close cart
                                    _navigateToBnplPlans();
                                  },
                            child: const Text("Pay Later"),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _navigateToBnplPlans() {
    final total = _cartTotalPrice;
    final items = Map<int, int>.from(CartService().items);
    
    // Clear global cart immediately
    CartService().clearCart();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BnplPlansScreen(
          cartTotal: total,
          cartItems: items,
          onPlanSelected: () {
            // Already cleared above
          },
        ),
      ),
    );
  }

  Future<void> _processOrder() async {
    setState(() {
      _isOrdering = true;
    });

    final orderDto = OrderDTO();
    orderDto.quantities = Map.from(CartService().items);
    orderDto.userContext = UserContext(); // Dummy user context

    try {
      final response = await widget.orderRepository.makeOrder(orderDto);

      if (mounted) {
        setState(() {
          _isOrdering = false;
        });

        if (response.successful == true) {
          // Capture total before clearing cart
          final orderTotal = _cartTotalPrice;
          CartService().clearCart();
          // Dynamic order data
          final deliveryDays = 3 + Random().nextInt(5);
          final paymentDeadline = DateTime.now().add(Duration(days: deliveryDays));
          final deadlineStr = '${paymentDeadline.day}/${paymentDeadline.month}/${paymentDeadline.year}';

          // Notification 1: Order placed
          NotificationService().addNotification(
            title: 'Order #${response.orderId} Placed Successfully',
            message: 'Your order has been confirmed! Estimated delivery within $deliveryDays days. Pay ৳$orderTotal by $deadlineStr.',
            type: NotificationType.orderPlaced,
          );

          // Add to OrderService as 'paid' since this was a "Pay Now" flow
          OrderService().addOrder(Payment(
            id: response.orderId.toString(),
            title: 'Order #${response.orderId}',
            description: 'Immediate payment of ৳$orderTotal completed.',
            amount: orderTotal.toDouble(),
            date: DateTime.now(),
            status: 'paid',
            productNames: CartService().items.keys.map((pid) => 
              _products.firstWhere((p) => p.id == pid).title ?? "Product"
            ).toList(),
          ));

          _showOrderDialog(
            "Success",
            "Order placed successfully! ID: ${response.orderId}",
            true,
          );
        } else {
          _showOrderDialog(
            "Failed",
            response.errorMessage ?? "Unknown error",
            false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isOrdering = false;
        });
        _showOrderDialog("Error", e.toString(), false);
      }
    }
  }

  void _showOrderDialog(String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: TextStyle(color: isSuccess ? Colors.green : Colors.red),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const obsidian = Color(0xFF0A0A0A);

    return Scaffold(
      backgroundColor: obsidian,
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: obsidian,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              'VAULT',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: gold,
                letterSpacing: 8.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ELITE SHOP',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white.withOpacity(0.9),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: gold),
            tooltip: 'Pay via QR',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const QRScannerPage()),
              );
            },
          ),
          ValueListenableBuilder<int>(
            valueListenable: NotificationService().unreadCountNotifier,
            builder: (context, unreadCount, _) {
              return ValueListenableBuilder<int>(
                valueListenable: CartService().itemCountNotifier,
                builder: (context, cartCount, _) {
                  final totalDisplayCount = unreadCount + cartCount;
                  return IconButton(
                    onPressed: () => Navigator.pushNamed(context, '/notifications'),
                    tooltip: 'Notifications',
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_outlined, color: Colors.amber),
                        if (totalDisplayCount > 0)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: obsidian, width: 1.5),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                '$totalDisplayCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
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
          ValueListenableBuilder<int>(
            valueListenable: CartService().itemCountNotifier,
            builder: (context, cartCount, _) {
              return IconButton(
                onPressed: _showCart,
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.shopping_cart),
                    if (cartCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: obsidian, width: 1.5),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$cartCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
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
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: gold))
          : Stack(
              children: [
                GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: obsidian,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: gold.withOpacity(0.15),
                          width: 0.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: gold.withOpacity(0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 3,
                              child: product.image != null
                                  ? Image.memory(
                                      base64Decode(product.image!),
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: gold.withOpacity(0.05),
                                      child: Icon(
                                        Icons.image_outlined,
                                        size: 30,
                                        color: gold.withOpacity(0.3),
                                      ),
                                    ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.title?.toUpperCase() ?? "CURATED ITEM",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'serif',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "৳${product.price}",
                                    style: const TextStyle(
                                      fontFamily: 'serif',
                                      color: gold,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 26,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: gold, width: 0.5),
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      onPressed: () => _addToCart(product.id!),
                                      child: const Text(
                                        "ADD",
                                        style: TextStyle(
                                          color: gold,
                                          fontSize: 8,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (_isOrdering)
                  Container(
                    color: Colors.black54,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
    );
  }
}
