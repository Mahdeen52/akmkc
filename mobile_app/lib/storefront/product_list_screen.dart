import 'package:flutter/material.dart';
import 'package:dashboard/bnpl/bnpl_plans_screen.dart';
import 'package:dashboard/storefront/application/interfaces/product_item_repository.dart';
import 'package:dashboard/storefront/entities/product_item.dart';
import 'package:dashboard/notifications/notification_service.dart';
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: Colors.white,
          onPressed: _openCart,
        ),
      ),
    );
  }

  void _openCart() {
    if (_cartProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty')),
      );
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
                        Navigator.pop(context); // close sheet
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BnplPlansScreen(
                              cartTotal: _cartTotal,
                              cartItems: Map.from(_cartQuantities),
                              productNames: _cartProducts.values.map((p) => p.name).toList(),
                              onPlanSelected: () {
                                setState(() {
                                  _cartProducts.clear();
                                  _cartQuantities.clear();
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Order placed successfully!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        centerTitle: false,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          // 1. Notification bell
          ValueListenableBuilder<int>(
            valueListenable: NotificationService().unreadCountNotifier,
            builder: (context, unreadCount, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Colors.amber),
                    tooltip: 'Notifications',
                    onPressed: () => Navigator.pushNamed(context, '/notifications'),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          // 2. Cart
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.green),
                tooltip: 'Cart',
                onPressed: _openCart,
              ),
              if (_cartItemCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '$_cartItemCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          // 4. Profile
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.deepPurple),
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [

                // Category Filter Chips
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main Categories
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((cat) {
                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                selected: isSelected,
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (cat != 'All')
                                      Icon(
                                        _getCategoryIcon(cat),
                                        size: 16,
                                        color: isSelected
                                            ? Colors.white
                                            : _getCategoryColor(cat),
                                      ),
                                    if (cat != 'All') const SizedBox(width: 6),
                                    Text(cat),
                                  ],
                                ),
                                selectedColor: cat == 'All'
                                    ? Colors.deepPurple
                                    : _getCategoryColor(cat),
                                checkmarkColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : null,
                                  fontWeight: isSelected ? FontWeight.bold : null,
                                ),
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = cat;
                                    _selectedSubCategory = 'All';
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      // Sub Categories (if a main category is selected)
                      if (_selectedCategory != 'All') ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: subCategories.map((sub) {
                              final isSelected = _selectedSubCategory == sub;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  selected: isSelected,
                                  label: Text(sub),
                                  selectedColor: _getCategoryColor(_selectedCategory)
                                      .withOpacity(0.7),
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : null,
                                    fontSize: 12,
                                  ),
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedSubCategory = sub;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Product Count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filteredProducts.length} products',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _selectedCategory == 'All'
                            ? 'All Categories'
                            : _selectedSubCategory == 'All'
                                ? _selectedCategory
                                : '$_selectedCategory > $_selectedSubCategory',
                        style: TextStyle(
                          color: isDark ? Colors.white54 : Colors.black45,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Product List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      return _ProductCard(
                        product: filteredProducts[index],
                        onAddToCart: () => _addToCart(filteredProducts[index]),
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
    final p = widget.product;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final planColor = widget.getPlanColor(p.price);

    final Color textColor = isDark ? Colors.white : Colors.black87;
    final Color subTextColor = isDark ? Colors.grey[500]! : Colors.grey[600]!;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0.0, _isHovered ? -4.0 : 0.0, 0.0),
        margin: const EdgeInsets.only(bottom: 12),
        child: Card(
          elevation: _isHovered ? 8 : 2,
          shadowColor: Theme.of(context).shadowColor,
          color: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: _isHovered
                ? BorderSide(color: planColor.withOpacity(0.4), width: 1.5)
                : BorderSide.none,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Icon/Image
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: planColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getProductIcon(p.category),
                    size: 28,
                    color: planColor,
                  ),
                ),
                const SizedBox(width: 14),
                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      Text(
                        p.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Brand/Company Name
                      Row(
                        children: [
                          Icon(
                            Icons.business,
                            size: 11,
                            color: subTextColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            p.company,
                            style: TextStyle(
                              color: subTextColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      // Vendor/Shop Name
                      Row(
                        children: [
                          Icon(
                            Icons.storefront,
                            size: 11,
                            color: Colors.teal.withOpacity(0.7),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              p.vendor,
                              style: TextStyle(
                                color: Colors.teal,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Category Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          p.subCategory,
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Price & Action Column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Plan Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: planColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: planColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        widget.getPlanBadge(p.price),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: planColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Price
                    Text(
                      'Tk ${p.price}',
                      style: TextStyle(
                        color: planColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        shadows: isDark
                            ? [Shadow(color: planColor.withOpacity(0.3), blurRadius: 6)]
                            : [],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Add to Cart Button
                    SizedBox(
                      height: 32,
                      child: ElevatedButton(
                        onPressed: widget.onAddToCart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: planColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Add to Cart',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
