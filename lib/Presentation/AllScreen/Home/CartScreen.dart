import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/appData.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Core/token_storage.dart';
import 'cart_controller.dart';

class CartScreen extends StatelessWidget {
  CartScreen({super.key});

  final CartController _cartController = Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController(), permanent: true);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      drawer: _buildDrawer(),
      appBar: _buildAppBar(),
      body: GetBuilder<CartController>(
        builder: (controller) {
          if (controller.isEmpty) {
            return _buildEmptyState();
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ...controller.items.map((item) => _buildCartItem(item)),
                    const SizedBox(height: 12),
                    _buildAddMoreButton(),
                    const SizedBox(height: 20),
                    _buildOrderSummary(controller),
                  ],
                ),
              ),
              _buildBottomButtons(),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: appbarColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.mail_outline, color: Colors.white),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: () => Get.toNamed(AppRoutes.NOTIFICATIONSCREEN),
              ),
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined,
                    color: Colors.white),
                onPressed: () {},
              ),
            ],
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
                //     Get.toNamed(AppRoutes.MYORDER);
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 72,
            color: primaryColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            "কার্টে কোন পণ্য নেই",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: fontColor,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: Get.back,
            child: const Text("পণ্য বাছাই করুন"),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    final product = item.product;
    final price = double.tryParse(product.price) ?? 0;
    final totalPrice = price * item.quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Product Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: product.imageUrl.isEmpty
                ? Container(
                    width: 60,
                    height: 60,
                    color: primaryColor.withOpacity(0.1),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: primaryColor,
                      size: 30,
                    ),
                  )
                : Image.network(
                    product.imageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 60,
                      color: primaryColor.withOpacity(0.1),
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: primaryColor,
                        size: 30,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: fontColor,
                  ),
                ),
                const SizedBox(height: 4),
                if (product.summary.isNotEmpty)
                  Text(
                    "ভেরিয়েন্টঃ ${product.summary}",
                    style: TextStyle(
                      fontSize: 12,
                      color: fontColor.withOpacity(0.7),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  "পরিমাণঃ ${item.quantity} ${product.unitLabel}",
                  style: TextStyle(
                    fontSize: 12,
                    color: fontColor.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          // Quantity Selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => _cartController.decrement(product.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.remove,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    item.quantity.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: fontColor,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _cartController.increment(product.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatPrice(totalPrice),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 4),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                onPressed: () => _cartController.remove(product.id),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddMoreButton() {
    return ElevatedButton.icon(
      onPressed: Get.back,
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      icon: const Icon(Icons.add, size: 18),
      label: const Text(
        "আরো পণ্য যোগ করুন",
        style: TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildOrderSummary(CartController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "অর্ডার সুমারি",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: fontColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow("মোট", controller.subtotal),
          const SizedBox(height: 8),
          _buildSummaryRow("ডেলিভারী চার্য", controller.deliveryCharge),
          const SizedBox(height: 8),
          _buildSummaryRow("ডিস্কাউন্ট", -controller.discount),
          const Divider(height: 24),
          _buildSummaryRow(
            "সর্বমোট",
            controller.grandTotal,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: fontColor,
          ),
        ),
        Text(
          _formatPrice(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isBold ? primaryColor : fontColor,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: Get.back,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text(
                "পেছনে যান",
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                Get.toNamed(AppRoutes.CHECKOUTSCREEN);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "চেক আউট করুন",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double value) {
    final hasDecimal = value % 1 != 0;
    final formatted =
        hasDecimal ? value.toStringAsFixed(2) : value.toStringAsFixed(0);
    return "৳ $formatted";
  }
}
