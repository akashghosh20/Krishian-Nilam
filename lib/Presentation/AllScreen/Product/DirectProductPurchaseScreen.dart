import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/appData.dart';
import '../../../Core/responsive.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/catalog_models.dart';
import '../Home/cart_controller.dart';
import 'ProductDetailsScreen.dart';

class DirectProductPurchaseScreen extends StatefulWidget {
  @override
  State<DirectProductPurchaseScreen> createState() =>
      _DirectProductPurchaseScreenState();
}

class _DirectProductPurchaseScreenState
    extends State<DirectProductPurchaseScreen> {
  final CustomerApi _customerApi = CustomerApi();
  late final CartController _cartController;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _error;
  List<Product> _products = const [];
  List<Product> _filteredProducts = const [];
  String _selectedCategory = 'সব পণ্য';
  String _searchQuery = '';

  final List<String> _categories = [
    'সব পণ্য',
    'শাক-সবজি',
    'চাল-ডাল',
    'মসলা',
    'ফল-ফলাদি',
  ];

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CartController>()) {
      Get.put(CartController(), permanent: true);
    }
    _cartController = Get.find<CartController>();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final productResponse = await _customerApi.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = productResponse.products;
        _filteredProducts = productResponse.products;
        _isLoading = false;
      });
      _applyFilters();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'পণ্য লোড করা যায়নি';
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadProducts();
  }

  void _applyFilters() {
    setState(() {
      _filteredProducts = _products.where((product) {
        // Apply search filter
        final matchesSearch = _searchQuery.isEmpty ||
            product.name.toLowerCase().contains(_searchQuery.toLowerCase());

        // Apply category filter based on product name keywords
        bool matchesCategory = true;
        if (_selectedCategory != 'সব পণ্য') {
          final productNameLower = product.name.toLowerCase();

          switch (_selectedCategory) {
            case 'শাক-সবজি':
              // Vegetables keywords
              matchesCategory = productNameLower.contains('শাক') ||
                  productNameLower.contains('সবজি') ||
                  productNameLower.contains('আলু') ||
                  productNameLower.contains('টমেটো') ||
                  productNameLower.contains('পেঁয়াজ') ||
                  productNameLower.contains('মরিচ') ||
                  productNameLower.contains('বেগুন') ||
                  productNameLower.contains('লাউ') ||
                  productNameLower.contains('কুমড়া') ||
                  productNameLower.contains('গাজর') ||
                  productNameLower.contains('মূলা');
              break;
            case 'চাল-ডাল':
              // Rice and lentils keywords
              matchesCategory = productNameLower.contains('চাল') ||
                  productNameLower.contains('ডাল') ||
                  productNameLower.contains('মসুর') ||
                  productNameLower.contains('মুগ') ||
                  productNameLower.contains('ছোলা') ||
                  productNameLower.contains('খেসারি');
              break;
            case 'মসলা':
              // Spices keywords
              matchesCategory = productNameLower.contains('মসলা') ||
                  productNameLower.contains('হলুদ') ||
                  productNameLower.contains('জিরা') ||
                  productNameLower.contains('ধনিয়া') ||
                  productNameLower.contains('এলাচ') ||
                  productNameLower.contains('দারুচিনি') ||
                  productNameLower.contains('লবঙ্গ') ||
                  productNameLower.contains('গোলমরিচ');
              break;
            case 'ফল-ফলাদি':
              // Fruits keywords
              matchesCategory = productNameLower.contains('ফল') ||
                  productNameLower.contains('আম') ||
                  productNameLower.contains('কলা') ||
                  productNameLower.contains('আপেল') ||
                  productNameLower.contains('কমলা') ||
                  productNameLower.contains('আঙুর') ||
                  productNameLower.contains('পেয়ারা') ||
                  productNameLower.contains('লিচু') ||
                  productNameLower.contains('তরমুজ');
              break;
          }
        }

        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    print('Search query: "$query"'); // Debug
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
    print('Filtered products: ${_filteredProducts.length}'); // Debug
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Container(
      color: backgroundColor,
      child: Column(
        children: [
          // Search Bar - Exact design from image
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: primaryColor, width: 2),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'পণ্য খুঁজুন',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                        prefixIcon:
                            Icon(Icons.search, color: primaryColor, size: 24),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: () => _applyFilters(),
                    icon: Icon(Icons.search, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),

          // Category Tabs - Simple text with underline
          Container(
            height: 50,
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: EdgeInsets.only(right: 24),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                        _applyFilters();
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          category,
                          style: TextStyle(
                            color:
                                isSelected ? fontColor : Colors.grey.shade600,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          height: 3,
                          width: 40,
                          decoration: BoxDecoration(
                            color:
                                isSelected ? primaryColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: Responsive.smallSpacing),

          // Product Grid
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState()
                      : _buildProductGrid(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: Get.height * 0.25),
        Center(
          child: Column(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(
                _error ?? '',
                style: const TextStyle(fontSize: 14, color: Colors.black),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: _loadProducts,
                child: const Text("পুনরায় চেষ্টা করুন"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductGrid() {
    if (_filteredProducts.isEmpty && _searchQuery.isNotEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: Responsive.hp(15)),
          Center(
            child: Column(
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                SizedBox(height: 16),
                Text(
                  "কোন পণ্য খুঁজে পাওয়া যায়নি",
                  style: TextStyle(
                      fontSize: Responsive.bodyFontSize, color: Colors.black54),
                ),
                SizedBox(height: 8),
                Text(
                  '"$_searchQuery" এর জন্য কোন ফলাফল নেই',
                  style: TextStyle(
                      fontSize: Responsive.captionFontSize,
                      color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_filteredProducts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: Responsive.hp(15)),
          Center(
            child: Text(
              "কোন পণ্য পাওয়া যায়নি",
              style: TextStyle(
                  fontSize: Responsive.bodyFontSize, color: Colors.black54),
            ),
          ),
        ],
      );
    }

    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(Responsive.smallSpacing),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.gridColumns,
        mainAxisSpacing: Responsive.smallSpacing,
        crossAxisSpacing: Responsive.smallSpacing,
        childAspectRatio: Responsive.isMobile ? 0.68 : 0.75,
      ),
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        final product = _filteredProducts[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Product Image
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: product.imageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      child: Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildDemoIcon(),
                      ),
                    )
                  : _buildDemoIcon(),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Name
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 3),

                    // Unit info
                    Text(
                      "প্রতি ${_formatUnitLabel(product)}",
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Price - Large and green
                    Text(
                      "৳${product.price}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 3),

                    // Min Order
                    Text(
                      "ন্যূনতম অর্ডার ${product.minOrder.isNotEmpty ? product.minOrder : '1.00'} ${_formatUnitLabel(product)}",
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),

                    // Add to Cart Button
                    GetBuilder<CartController>(
                      builder: (controller) {
                        final cartItem = controller.items.firstWhereOrNull(
                          (item) => item.product.id == product.id,
                        );

                        if (cartItem != null) {
                          return Container(
                            height: 32,
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove, size: 16),
                                  color: Colors.white,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  onPressed: () {
                                    _cartController.decrement(product.id);
                                  },
                                ),
                                Text(
                                  '${cartItem.quantity}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add, size: 16),
                                  color: Colors.white,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  onPressed: () {
                                    _cartController.increment(product.id);
                                  },
                                ),
                              ],
                            ),
                          );
                        }

                        return SizedBox(
                          width: double.infinity,
                          height: 32,
                          child: ElevatedButton(
                            onPressed: () {
                              _cartController.addProduct(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('${product.name} কার্টে যোগ হয়েছে'),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: primaryColor,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.zero,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.add, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'কার্টে যোগ করুন',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatUnitLabel(Product product) {
    if (product.unitLabel.isNotEmpty) {
      return product.unitLabel;
    }
    return 'একক';
  }

  Widget _buildDemoIcon() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_basket,
            size: 48,
            color: primaryColor.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 4),
          Text(
            'পণ্য',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
