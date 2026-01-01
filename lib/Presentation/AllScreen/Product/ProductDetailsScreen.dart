import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Core/appData.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Data/models/catalog_models.dart';
import '../Home/cart_controller.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({Key? key, required this.product})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appbarColor,
        title: Text(
          "পণ্যের বিস্তারিত",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            _buildProductImage(),

            // Product Details
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: fontColor,
                    ),
                  ),

                  SizedBox(height: 16),

                  // Price Card
                  _buildPriceCard(),

                  SizedBox(height: 20),

                  // Product Information
                  _buildProductInfo(),

                  SizedBox(height: 20),

                  // Description
                  if (product.summary.isNotEmpty) ...[
                    _buildSectionTitle("পণ্যের বিবরণ"),
                    SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: primaryColor.withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        product.summary,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],

                  // Action Buttons
                  _buildActionButtons(),

                  SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: product.imageUrl.isNotEmpty
          ? Image.network(
              product.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildPlaceholderImage(),
            )
          : _buildPlaceholderImage(),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: backgroundColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: primaryColor.withValues(alpha: 0.4),
            ),
            SizedBox(height: 12),
            Text(
              product.name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: fontColor.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor,
            primaryColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "মূল্য",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "৳${product.price}",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "প্রতি ${_formatUnitLabel(product)}",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    final infoItems = <Map<String, dynamic>>[];

    // Unit
    if (product.unitLabel.isNotEmpty || product.unit.isNotEmpty) {
      infoItems.add({
        'icon': Icons.straighten,
        'label': 'একক',
        'value': _formatUnitLabel(product),
      });
    }

    // Minimum Order
    if (product.minOrder.isNotEmpty &&
        product.minOrder != '0' &&
        product.minOrder != '0.00') {
      infoItems.add({
        'icon': Icons.shopping_basket_outlined,
        'label': 'ন্যূনতম অর্ডার',
        'value': '${product.minOrder} ${_formatUnitLabel(product)}',
      });
    }

    // Maximum Order
    if (product.maxOrder.isNotEmpty &&
        product.maxOrder != '0' &&
        product.maxOrder != '0.00') {
      infoItems.add({
        'icon': Icons.inventory_outlined,
        'label': 'সর্বোচ্চ অর্ডার',
        'value': '${product.maxOrder} ${_formatUnitLabel(product)}',
      });
    }

    // Product ID
    if (product.id.isNotEmpty) {
      infoItems.add({
        'icon': Icons.tag,
        'label': 'পণ্য আইডি',
        'value': product.id,
      });
    }

    if (infoItems.isEmpty) return SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("পণ্যের তথ্য"),
        SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: infoItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == infoItems.length - 1;

              return Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        size: 20,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['label'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            item['value'] as String,
                            style: TextStyle(
                              fontSize: 16,
                              color: fontColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: fontColor,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Add to Cart Button
        Container(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              if (Get.isRegistered<CartController>()) {
                final cartController = Get.find<CartController>();
                cartController.addProduct(product);
                Get.snackbar(
                  "সফল",
                  "${product.name} কার্টে যোগ করা হয়েছে",
                  backgroundColor: primaryColor,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                  margin: EdgeInsets.all(16),
                  borderRadius: 8,
                  icon: Icon(Icons.check_circle, color: Colors.white),
                  duration: Duration(seconds: 2),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart, color: Colors.white, size: 22),
                SizedBox(width: 12),
                Text(
                  "কার্টে যোগ করুন",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 12),

        // View Cart Button
        Container(
          width: double.infinity,
          height: 54,
          child: OutlinedButton(
            onPressed: () {
              Get.toNamed(AppRoutes.CARTSCREEN);
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: primaryColor, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined,
                    color: primaryColor, size: 22),
                SizedBox(width: 12),
                Text(
                  "কার্ট দেখুন",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatUnitLabel(Product product) {
    if (product.unitLabel.isNotEmpty) {
      return product.unitLabel;
    }
    if (product.unit.isNotEmpty) {
      return product.unit;
    }
    return 'কেজি';
  }
}
