import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../AllWidgets/mainAppBar.dart';
import '../../../AllWidgets/mainDrawer.dart';
import '../../../Core/appData.dart';
import '../../../Core/responsive.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Core/token_storage.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/order_models.dart';
import '../../../Data/models/catalog_models.dart';
import 'OrderDetailScreen.dart';
import 'OrderCreateScreen.dart';

class MyOrder extends StatefulWidget {
  @override
  State<MyOrder> createState() => _MyOrderState();
}

class _MyOrderState extends State<MyOrder> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CustomerApi _customerApi = CustomerApi();

  bool _isLoading = true;
  String? _error;
  List<Order> _orders = const [];
  Map<String, String> _productNames = {}; // Map of product_id -> product_name
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Future<void> _loadOrders({String? status}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Fetch both orders and products in parallel
      print('Fetching orders and products...');
      final results = await Future.wait([
        _customerApi.fetchOrders(status: status),
        // Fetch all products without any filters
        _customerApi.fetchProducts(),
      ]);

      final orderResponse = results[0] as OrderListResponse;
      final productResponse = results[1] as ProductListResponse;

      print('Received ${orderResponse.orders.length} orders');
      print('Received ${productResponse.products.length} products');

      // Build product name map
      final productMap = <String, String>{};
      for (var product in productResponse.products) {
        productMap[product.id] = product.name;
        print('Product mapped: ${product.id} -> ${product.name}');
      }

      print('Total products mapped: ${productMap.length}');
      print('Total orders: ${orderResponse.orders.length}');

      // Debug: Print detailed order information
      for (var order in orderResponse.orders) {
        print('Order ${order.orderNo}:');
        print('  - productId: ${order.productId}');
        print('  - productName: ${order.productName}');
        print('  - products list length: ${order.products?.length ?? 0}');
        if (order.products != null && order.products!.isNotEmpty) {
          final firstProduct = order.products!.first;
          print('  - first product id: ${firstProduct.productId}');
          print(
              '  - first product has product object: ${firstProduct.product != null}');
          if (firstProduct.product != null) {
            print('  - first product title: ${firstProduct.product!.title}');
          }
        }

        // Also check if the product ID exists in our map
        if (order.productId.isNotEmpty) {
          print(
              '  - product ID ${order.productId} in map: ${productMap.containsKey(order.productId)}');
          if (productMap.containsKey(order.productId)) {
            print('  - mapped product name: ${productMap[order.productId]}');
          } else {
            print('  - product ID ${order.productId} NOT FOUND in map');
            // This might indicate that the product is not in our product list
            // which could happen if the product was deleted or if we have pagination issues
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _orders = orderResponse.orders;
        _productNames = productMap;
        _isLoading = false;
      });

      // Print summary after state update
      print('=== ORDER LIST SUMMARY ===');
      for (var order in orderResponse.orders) {
        final displayName = _getProductNameForOrder(order);
        print('Order #${order.orderNo}: $displayName');
      }
      print('========================');
    } catch (error, stackTrace) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'অর্ডার তালিকা লোড করা যায়নি, পুনরায় চেষ্টা করুন।';
      });
      print('Error loading orders: $error');
      print('Stack trace: $stackTrace');
    }
  }

  String _getProductNameForOrder(Order order) {
    print('Getting product name for order ${order.orderNo}');
    print('  - order.productName: "${order.productName}"');
    print('  - order.productId: "${order.productId}"');
    print('  - order.products list length: ${order.products?.length ?? 0}');

    // If order has product name from the enhanced model, use it
    if (order.productName.isNotEmpty) {
      print('  -> Using order.productName: ${order.productName}');
      return order.productName;
    }

    // If we have products list with detailed product info, use the first product's title
    if (order.products != null && order.products!.isNotEmpty) {
      final firstProduct = order.products!.first;
      print('  - firstProduct.productId: ${firstProduct.productId}');
      print(
          '  - firstProduct.product is null: ${firstProduct.product == null}');
      if (firstProduct.product != null &&
          firstProduct.product!.title.isNotEmpty) {
        final name = firstProduct.product!.title;
        print('  -> Using product from products list: $name');
        return name;
      } else {
        print('  -> First product missing title or product object');
      }
    }

    // If order has product ID, look it up in the map
    if (order.productId.isNotEmpty) {
      print('  - Looking up productId "${order.productId}" in product map');
      print(
          '  - Product map contains key: ${_productNames.containsKey(order.productId)}');
      if (_productNames.containsKey(order.productId)) {
        final name = _productNames[order.productId]!;
        print('  -> Found in map: $name');
        return name;
      } else {
        print('  - Product ID "${order.productId}" not found in map');
        print(
            '  - Available product IDs in map: ${_productNames.keys.toList()}');

        // If we can't find the product in our map, let's try to get more information
        // This might happen if the product was created after our last product fetch
        // or if there are pagination issues
        return 'পণ্য #${order.productId}'; // Show product ID as fallback
      }
    }

    // Fallback to order number
    print('  -> Using fallback: অর্ডার #${order.orderNo}');
    return 'অর্ডার #${order.orderNo}';
  }

  Future<void> _onRefresh() async {
    // Refresh both orders and products to ensure we have the latest data
    await _loadOrders(status: _selectedStatus);
  }

  List<Order> get _filteredOrders {
    if (_selectedStatus == null || _selectedStatus!.isEmpty) {
      return _orders;
    }
    return _orders
        .where((order) => order.statusRaw == _selectedStatus)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      appBar: AppBar(
        backgroundColor: appbarColor,
        centerTitle: true,
        title: MainAppBar(onMenuPressed: _openDrawer),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Status Filter Tabs
          Container(
            padding: EdgeInsets.symmetric(vertical: Responsive.smallSpacing),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SizedBox(
              height: Responsive.hp(4.5),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    EdgeInsets.symmetric(horizontal: Responsive.smallSpacing),
                children: [
                  _buildStatusChip(
                    label: "সকল",
                    isSelected: _selectedStatus == null,
                    onTap: () {
                      setState(() => _selectedStatus = null);
                      _loadOrders();
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    label: "অপেক্ষমান",
                    status: '1',
                    isSelected: _selectedStatus == '1',
                    onTap: () {
                      setState(() => _selectedStatus = '1');
                      _loadOrders(status: '1');
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    label: "নিশ্চিত",
                    status: '2',
                    isSelected: _selectedStatus == '2',
                    onTap: () {
                      setState(() => _selectedStatus = '2');
                      _loadOrders(status: '2');
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    label: "প্রক্রিয়াধীন",
                    status: '3',
                    isSelected: _selectedStatus == '3',
                    onTap: () {
                      setState(() => _selectedStatus = '3');
                      _loadOrders(status: '3');
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    label: "ডেলিভারি",
                    status: '4',
                    isSelected: _selectedStatus == '4',
                    onTap: () {
                      setState(() => _selectedStatus = '4');
                      _loadOrders(status: '4');
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(
                    label: "সম্পন্ন",
                    status: '5',
                    isSelected: _selectedStatus == '5',
                    onTap: () {
                      setState(() => _selectedStatus = '5');
                      _loadOrders(status: '5');
                    },
                  ),
                ],
              ),
            ),
          ),

          // Order List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState()
                      : _buildOrderList(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Get.to<bool>(
            () => OrderCreateScreen(),
          );
          if (created == true) {
            _loadOrders(status: _selectedStatus);
          }
        },
        backgroundColor: primaryColor,
        icon: Icon(Icons.add,
            color: Colors.white, size: Responsive.mediumIconSize),
        label: Text(
          "নতুন অর্ডার",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: Responsive.bodyFontSize,
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: backgroundColor,
        child: FutureBuilder<Map<String, String?>>(
          future: _getUserData(),
          builder: (context, snapshot) {
            final userData = snapshot.data ?? {};
            final userName = userData['name'] ?? "ব্যবহারকারী";
            final userPhoto = userData['photo'];

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(color: appbarColor),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 60,
                        width: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: userPhoto != null && userPhoto.isNotEmpty
                              ? Image.network(
                                  userPhoto,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    // Fallback to asset image if network image fails
                                    return Image.asset(
                                      "assets/sampleprofilepicture.png",
                                      fit: BoxFit.cover,
                                    );
                                  },
                                )
                              : Image.asset(
                                  "assets/sampleprofilepicture.png",
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        userName,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.home, color: primaryColor),
                  title: Text('হোম'),
                  onTap: () {
                    Navigator.pop(context);
                    Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
                  },
                ),
                // ListTile(
                //   leading: Icon(Icons.shopping_bag, color: primaryColor),
                //   title: Text('পণ্য'),
                //   onTap: () {
                //     Navigator.pop(context);
                //     Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
                //   },
                // ),
                // ListTile(
                //   leading: Icon(Icons.receipt, color: primaryColor),
                //   title: Text('অর্ডার'),
                //   onTap: () {
                //     Navigator.pop(context);
                //     // Already on Order page, just close drawer
                //     Navigator.pop(context);
                //   },
                // ),
                ListTile(
                  leading: Icon(Icons.gavel, color: primaryColor),
                  title: Text('নিলাম'),
                  onTap: () {
                    Navigator.pop(context);
                    Get.toNamed(AppRoutes.MYAUCTION);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.list_alt, color: primaryColor),
                  title: Text('বিড'),
                  onTap: () {
                    Navigator.pop(context);
                    Get.toNamed(AppRoutes.MYBID);
                  },
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text('লগ আউট'),
                  onTap: () {
                    Navigator.pop(context);
                    _handleLogout();
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<Map<String, String?>> _getUserData() async {
    final name = await TokenStorage.getUserName();
    final photo = await TokenStorage.getUserPhoto();
    return {
      'name': name,
      'photo': photo,
    };
  }

  Future<void> _handleLogout() async {
    try {
      // Clear all stored tokens
      await TokenStorage.clearAll();

      // Navigate to login screen and remove all previous routes
      Get.offAllNamed(AppRoutes.LOGINSCREEN);
    } catch (e) {
      // Even if logout fails, we should still navigate to login
      Get.offAllNamed(AppRoutes.LOGINSCREEN);
    }
  }

  Widget _buildStatusChip({
    required String label,
    String? status,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.wp(4.5),
          vertical: Responsive.hp(0.8),
        ),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(Responsive.sp(22)),
          border: Border.all(color: primaryColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : primaryColor,
            fontWeight: FontWeight.w500,
            fontSize: Responsive.captionFontSize,
          ),
        ),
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
              Icon(
                Icons.error_outline,
                color: primaryColor.withOpacity(0.7),
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _error ?? '',
                style: TextStyle(
                  fontSize: 14,
                  color: fontColor,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => _loadOrders(status: _selectedStatus),
                child: const Text("পুনরায় চেষ্টা করুন"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderList() {
    final filteredOrders = _filteredOrders;

    if (filteredOrders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: Get.height * 0.25),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 64,
                  color: primaryColor.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  "কোন অর্ডার পাওয়া যায়নি",
                  style: TextStyle(
                    fontSize: 16,
                    color: fontColor.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: filteredOrders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = filteredOrders[index];
        return _buildOrderCard(order);
      },
    );
  }

  Widget _buildOrderCard(Order order) {
    return InkWell(
      onTap: () {
        Get.to(() => OrderDetailScreen(orderId: order.id));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: primaryColor.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row with Order No and Status
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "অর্ডার #${order.orderNo}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _getStatusColor(order.status),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Order Title - Show quantity and unit if product name not available
              Text(
                _getProductNameForOrder(order).startsWith('অর্ডার #')
                    ? '${order.quantity} ${order.unitLabel.isNotEmpty ? order.unitLabel : order.unit} - ৳${order.totalPrice}'
                    : _getProductNameForOrder(order),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: fontColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),

              // Location Info
              if (order.district.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 14, color: fontColor.withOpacity(0.6)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _buildLocationString(order),
                        style: TextStyle(
                          fontSize: 12,
                          color: fontColor.withOpacity(0.8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              if (order.district.isNotEmpty) const SizedBox(height: 8),

              // Quantity and Price
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 14, color: fontColor.withOpacity(0.6)),
                  const SizedBox(width: 4),
                  Text(
                    "পরিমাণ: ${order.quantity} ${order.unitLabel}",
                    style: TextStyle(
                      fontSize: 12,
                      color: fontColor.withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Price and Date Row
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "মোট মূল্য",
                          style: TextStyle(
                            fontSize: 10,
                            color: fontColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.totalPrice.isNotEmpty
                              ? "৳ ${order.totalPrice}"
                              : (order.price.isNotEmpty
                                  ? "৳ ${order.price}"
                                  : '-'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    if (order.createdAt.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "তারিখ",
                            style: TextStyle(
                              fontSize: 10,
                              color: fontColor.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            order.createdAt,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: fontColor,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Action Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Get.to(() => OrderDetailScreen(orderId: order.id));
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryColor, width: 1.5),
                    foregroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "বিস্তারিত দেখুন",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _buildLocationString(Order order) {
    final parts = <String>[];
    if (order.district.isNotEmpty) parts.add(order.district);
    if (order.policeStation.isNotEmpty) parts.add(order.policeStation);
    if (order.union.isNotEmpty) parts.add(order.union);
    return parts.join(', ');
  }

  Color _getStatusColor(String status) {
    if (status.contains('অপেক্ষমান') || status.contains('pending')) {
      return Colors.orange;
    } else if (status.contains('নিশ্চিত') || status.contains('confirmed')) {
      return Colors.blue;
    } else if (status.contains('প্রক্রিয়াধীন') ||
        status.contains('processing')) {
      return Colors.purple;
    } else if (status.contains('ডেলিভারি') || status.contains('delivered')) {
      return Colors.teal;
    } else if (status.contains('সম্পন্ন') || status.contains('completed')) {
      return Colors.green;
    } else if (status.contains('বাতিল') || status.contains('cancelled')) {
      return Colors.red;
    }
    return Colors.grey;
  }
}
