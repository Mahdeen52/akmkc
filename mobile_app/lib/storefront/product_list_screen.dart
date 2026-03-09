import 'package:flutter/material.dart';
import 'package:dashboard/bnpl/bnpl_plans_screen.dart';
import 'package:dashboard/storefront/application/interfaces/product_item_repository.dart';
import 'package:dashboard/storefront/entities/product_item.dart';
import 'package:dashboard/notifications/notification_service.dart';
import 'package:dashboard/notifications/notification_model.dart';
import '../widgets/top_notification.dart';
import '../services/credit_service.dart';
import '../theme_provider.dart';

/// Categorized Product List Screen with navigation and BNPL checkout
/// Uses dependency injection for product repository - follows clean architecture
class ProductListScreen extends StatefulWidget {
  final IProductItemRepository productRepository;

  const ProductListScreen({
    super.key,
    required this.productRepository,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<ProductItem> _allProducts = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  String _selectedSubCategory = 'All';
  bool _isLoading = true;

  // Cart state
  final Map<int, ProductItem> _cartProducts = {};
  final Map<int, int> _cartQuantities = {};

  int get _cartItemCount => _cartQuantities.values.fold(0, (a, b) => a + b);
  int get _cartTotal => _cartProducts.entries.fold(0, (sum, e) => sum + e.value.price * (_cartQuantities[e.key] ?? 1));

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final products = await widget.productRepository.getProducts();
      final categories = await widget.productRepository.getCategories();
      setState(() {
        _allProducts = products;
        _categories = ['All', ...categories];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<String> get subCategories {
    if (_selectedCategory == 'All') return ['All'];
    final subs = _allProducts
        .where((p) => p.category == _selectedCategory)
        .map((p) => p.subCategory)
        .toSet()
        .toList();
    return ['All', ...subs];
  }

  List<ProductItem> get filteredProducts {
    return _allProducts.where((p) {
      if (_selectedCategory != 'All' && p.category != _selectedCategory) return false;
      if (_selectedSubCategory != 'All' && p.subCategory != _selectedSubCategory) return false;
      return true;
    }).toList();
  }

  void _addToCart(ProductItem product) {
    setState(() {
      if (_cartProducts.containsKey(product.id)) {
        _cartQuantities[product.id] = (_cartQuantities[product.id] ?? 1) + 1;
      } else {
        _cartProducts[product.id] = product;
        _cartQuantities[product.id] = 1;
      }
    });

    final total = _cartTotal;
    final limit = CreditService().getMaxLimit();
    final tier = CreditService().getTier();

    if (total > limit) {
      TopNotification.show(
        context, 
        'Caution: Cart total (৳$total) exceeds your $tier limit (৳$limit).',
        type: TopNotificationType.warning,
      );
    } else {
      TopNotification.show(
        context,
        '${product.name} added to cart',
        type: TopNotificationType.success,
      );
      // Add persistent notification
      NotificationService().addNotification(
        title: 'Item Added to Cart',
        message: '${product.name} has been added to your curated collection.',
        type: NotificationType.general,
      );
    }
  }

  void _openCart() {
    if (_cartProducts.isEmpty) {
      TopNotification.show(context, 'Your cart is empty', type: TopNotificationType.info);
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildCartSheet(),
    );
  }

  Widget _buildCartSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return StatefulBuilder(
      builder: (context, setSheetState) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('My Cart ($_cartItemCount items)', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _cartProducts.clear();
                            _cartQuantities.clear();
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Clear All', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                  const Divider(),
                  // Cart items
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: _cartProducts.entries.map((entry) {
                        final product = entry.value;
                        final qty = _cartQuantities[entry.key] ?? 1;
                        return ListTile(
                          leading: Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: _getPlanColor(product.price).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(_getProductIcon(product.category), color: _getPlanColor(product.price)),
                          ),
                          title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('৳${product.price} × $qty = ৳${product.price * qty}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, size: 20),
                                onPressed: () {
                                  setState(() {
                                    if (qty <= 1) {
                                      _cartProducts.remove(entry.key);
                                      _cartQuantities.remove(entry.key);
                                    } else {
                                      _cartQuantities[entry.key] = qty - 1;
                                    }
                                  });
                                  setSheetState(() {});
                                  if (_cartProducts.isEmpty) Navigator.pop(context);
                                },
                              ),
                              Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _cartQuantities[entry.key] = qty + 1;
                                  });
                                  setSheetState(() {});
                                },
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const Divider(),
                  // Total and Checkout
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('৳$_cartTotal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: () {
                        // Capture data before clearing
                        final total = _cartTotal;
                        final items = Map<int, int>.from(_cartQuantities);
                        final names = _cartProducts.values.map((p) => p.name).toList();

                        // Clear cart immediately
                        setState(() {
                          _cartProducts.clear();
                          _cartQuantities.clear();
                        });

                        Navigator.pop(context); // close sheet
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BnplPlansScreen(
                              cartTotal: total,
                              cartItems: items,
                              productNames: names,
                              onPlanSelected: () {
                                TopNotification.show(context, 'Order placed successfully!', type: TopNotificationType.success);
                              },
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Proceed to Checkout', style: TextStyle(fontSize: 16)),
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

  IconData _getProductIcon(String category) {
    switch (category) {
      case 'Groceries': return Icons.local_grocery_store;
      case 'Fashion': return Icons.checkroom;
      case 'Electronics': return Icons.devices;
      case 'Furniture': return Icons.weekend;
      default: return Icons.inventory_2;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Groceries':
        return Icons.shopping_basket;
      case 'Fashion':
        return Icons.checkroom;
      case 'Electronics':
        return Icons.devices;
      case 'Furniture':
        return Icons.chair;
      default:
        return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Groceries':
        return Colors.green;
      case 'Fashion':
        return Colors.pink;
      case 'Electronics':
        return Colors.blue;
      case 'Furniture':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }

  String _getPlanBadge(int price) {
    if (price <= 5000) return 'Plan A';
    if (price <= 15000) return 'Plan B';
    if (price <= 40000) return 'Plan C';
    return 'Plan D';
  }

  Color _getPlanColor(int price) {
    if (price <= 5000) return const Color(0xFF4CAF50); // Green
    if (price <= 15000) return const Color(0xFFFFC107); // Yellow
    if (price <= 40000) return const Color(0xFFFF9800); // Orange
    return const Color(0xFFF44336); // Red
  }

  @override
  Widget build(BuildContext context) {
    const charcoalHeader = Color(0xFF1A1A1A);
    const goldAccent = Color(0xFFD4AF37);
    const lightGrayBg = Color(0xFFF0F0F0);
    const pureBlack = Color(0xFF000000);

    return Scaffold(
      backgroundColor: lightGrayBg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: goldAccent))
          : Column(
              children: [
                // Header Block
                Container(
                  padding: const EdgeInsets.only(top: 40, bottom: 20),
                  decoration: const BoxDecoration(
                    color: charcoalHeader,
                  ),
                  child: Column(
                    children: [
                      // Top Row: Icons (Top Right)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ValueListenableBuilder<int>(
                              valueListenable: NotificationService().unreadCountNotifier,
                              builder: (context, unreadCount, _) {
                                return IconButton(
                                  icon: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      const Icon(Icons.notifications_outlined, color: goldAccent, size: 24),
                                      if (unreadCount > 0)
                                        Positioned(
                                          right: -4,
                                          top: -4,
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: charcoalHeader, width: 1.5),
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 16,
                                              minHeight: 16,
                                            ),
                                            child: Text(
                                              '$unreadCount',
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
                                  onPressed: () => Navigator.pushNamed(context, '/notifications'),
                                );
                              },
                            ),
                            IconButton(
                              icon: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Icon(Icons.shopping_cart_outlined, color: goldAccent, size: 24),
                                  if (_cartItemCount > 0)
                                    Positioned(
                                      right: -4,
                                      top: -4,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: charcoalHeader, width: 1.5),
                                        ),
                                        constraints: const BoxConstraints(
                                          minWidth: 16,
                                          minHeight: 16,
                                        ),
                                        child: Text(
                                          '$_cartItemCount',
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
                              onPressed: _openCart,
                            ),
                            IconButton(
                              icon: const Icon(Icons.person_outline, color: goldAccent, size: 24),
                              onPressed: () => Navigator.pushNamed(context, '/profile'),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Text(
                          'YouNeed',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                            color: goldAccent,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Main Navigation (Pill-shaped gold outlined)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 16),
                            ..._categories.map((cat) {
                              final isSelected = _selectedCategory == cat;
                              return GestureDetector(
                                onTap: () => setState(() {
                                  _selectedCategory = cat;
                                  _selectedSubCategory = 'All';
                                }),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? goldAccent.withOpacity(0.1) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(
                                      color: isSelected ? goldAccent : goldAccent.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    cat.toUpperCase(),
                                    style: TextStyle(
                                      color: isSelected ? goldAccent : goldAccent.withOpacity(0.6),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 16),
                          ],
                        ),
                      ),
                      // Sub Navigation (if a main category is selected)
                      if (_selectedCategory != 'All') ...[
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              const SizedBox(width: 16),
                              ...subCategories.map((sub) {
                                final isSelected = _selectedSubCategory == sub;
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    _selectedSubCategory = sub;
                                  }),
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 10),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected ? goldAccent.withOpacity(0.08) : Colors.transparent,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected ? goldAccent : goldAccent.withOpacity(0.2),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      sub,
                                      style: TextStyle(
                                        color: isSelected ? goldAccent : goldAccent.withOpacity(0.5),
                                        fontSize: 9,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Product Count
                // Product Count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filteredProducts.length} EXQUISITE ITEMS',
                        style: TextStyle(
                          color: goldAccent.withOpacity(0.6),
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                          letterSpacing: 2.0,
                        ),
                      ),
                      Text(
                        (_selectedCategory == 'All'
                                ? 'ALL COLLECTIONS'
                                : _selectedSubCategory == 'All'
                                    ? _selectedCategory
                                    : '$_selectedCategory > $_selectedSubCategory').toUpperCase(),
                        style: TextStyle(
                          color: goldAccent.withOpacity(0.8),
                          fontSize: 9,
                          fontFamily: 'serif',
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                // Product List
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final p = filteredProducts[index];
                      return _ProductCard(
                        product: p,
                        onAddToCart: () => _addToCart(p),
                        getPlanBadge: _getPlanBadge,
                        getPlanColor: _getPlanColor,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }


}

class _ProductCard extends StatefulWidget {
  final ProductItem product;
  final VoidCallback onAddToCart;
  final String Function(int) getPlanBadge;
  final Color Function(int) getPlanColor;

  const _ProductCard({
    required this.product,
    required this.onAddToCart,
    required this.getPlanBadge,
    required this.getPlanColor,
  });

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    const goldAccent = Color(0xFFD4AF37);
    const lightGrayBg = Color(0xFFF0F0F0);
    final p = widget.product;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.zero,
          border: Border.all(
            color: _isHovered ? goldAccent.withOpacity(0.6) : goldAccent.withOpacity(0.1),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered 
                  ? goldAccent.withOpacity(0.2) 
                  : Colors.black.withOpacity(0.03),
              blurRadius: _isHovered ? 12 : 4,
              offset: Offset(0, _isHovered ? 6 : 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image / Preview
              Expanded(
                flex: 6,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: lightGrayBg.withOpacity(0.5),
                    border: Border(
                      bottom: BorderSide(color: goldAccent.withOpacity(0.1), width: 0.5),
                    ),
                  ),
                  child: p.imageUrl != null
                      ? Image.asset(
                          p.imageUrl!,
                          fit: BoxFit.cover,
                        )
                      : Center(
                          child: Icon(
                            _getProductIcon(p.category),
                            size: 16,
                            color: goldAccent.withOpacity(0.3),
                          ),
                        ),
                ),
              ),
              // Details
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          color: goldAccent,
                          letterSpacing: -0.5,
                          height: 1.0,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '৳${p.price}',
                        style: const TextStyle(
                          fontFamily: 'serif',
                          color: goldAccent,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        p.company.toUpperCase(),
                        style: TextStyle(
                          color: goldAccent.withOpacity(0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: widget.onAddToCart,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: goldAccent,
                            borderRadius: BorderRadius.circular(2),
                            boxShadow: [
                              BoxShadow(
                                color: goldAccent.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'ADD TO CART',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getProductIcon(String category) {
    switch (category) {
      case 'Groceries':
        return Icons.local_grocery_store;
      case 'Fashion':
        return Icons.checkroom;
      case 'Electronics':
        return Icons.devices;
      case 'Furniture':
        return Icons.weekend;
      default:
        return Icons.inventory_2;
    }
  }
}
