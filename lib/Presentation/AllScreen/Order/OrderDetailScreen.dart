import 'package:flutter/material.dart';

import '../../../AllWidgets/mainAppBar.dart';
import '../../../AllWidgets/mainDrawer.dart';
import '../../../AllWidgets/PersistentBottomNavBar.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/order_models.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CustomerApi _customerApi = CustomerApi();

  bool _isLoading = true;
  bool _isProcessing = false;
  String? _error;
  Order? _order;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _customerApi.fetchOrderDetail(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = response.order;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = "অর্ডার ডাটা লোড করা যায়নি।";
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadDetail();
  }

  Future<void> _cancelOrder() async {
    if (_order == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("অর্ডার বাতিল নিশ্চিত করুন"),
        content: const Text("আপনি কি এই অর্ডারটি বাতিল করতে চান?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("না"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text("হ্যাঁ, বাতিল করুন"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isProcessing = true);
    try {
      await _customerApi.cancelOrder(_order!.id);
      if (!mounted) return;
      _showSnack("অর্ডার বাতিল হয়েছে");
      await _loadDetail();
    } catch (error) {
      if (!mounted) return;
      _showSnack("অর্ডার বাতিল করতে ব্যর্থ", isError: true);
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      drawer: buildDrawer(context),
      appBar: AppBar(
        backgroundColor: appbarColor,
        centerTitle: true,
        title: MainAppBar(onMenuPressed: _openDrawer),
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadDetail,
                        child: const Text("পুনরায় চেষ্টা করুন"),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 20),
                      _buildActionButtons(),
                    ],
                  ),
                ),
      bottomNavigationBar: PersistentBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildSummaryCard() {
    final order = _order!;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(
                bottom: BorderSide(
                  color: primaryColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    size: 24,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "অর্ডার #${order.orderNo}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: fontColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              _getStatusColor(order.status).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                _getStatusColor(order.status).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          order.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(order.status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Information
                _buildSectionHeader(Icons.inventory_2, "পণ্যের তথ্য"),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        Icons.shopping_bag,
                        "পণ্যের নাম",
                        order.productName.isEmpty ? '-' : order.productName,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        Icons.scale_outlined,
                        "পরিমাণ",
                        order.quantity.isEmpty
                            ? '-'
                            : "${order.quantity} ${order.unitLabel}",
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        Icons.attach_money,
                        "ইউনিট মূল্য",
                        order.price.isEmpty ? '-' : "৳ ${order.price}",
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        Icons.calculate,
                        "মোট মূল্য",
                        order.totalPrice.isEmpty
                            ? '-'
                            : "৳ ${order.totalPrice}",
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Location Information
                _buildSectionHeader(Icons.location_on, "ডেলিভারি তথ্য"),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      if (order.district.isNotEmpty)
                        _buildInfoRow(
                          Icons.location_city,
                          "জেলা",
                          order.district,
                        ),
                      if (order.policeStation.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.business,
                          "থানা",
                          order.policeStation,
                        ),
                      ],
                      if (order.union.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.apartment,
                          "ইউনিয়ন",
                          order.union,
                        ),
                      ],
                      if (order.address.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.home, size: 18, color: primaryColor),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "ঠিকানা",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: fontColor.withOpacity(0.7),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.address,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: fontColor,
                                      height: 1.4,
                                    ),
                                    maxLines: null,
                                    softWrap: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Customer Information (if available)
                if (order.customerName != null ||
                    order.customerPhone != null) ...[
                  _buildSectionHeader(Icons.person, "গ্রাহকের তথ্য"),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        if (order.customerName != null)
                          _buildInfoRow(
                            Icons.person_outline,
                            "নাম",
                            order.customerName!,
                          ),
                        if (order.customerPhone != null) ...[
                          const SizedBox(height: 12),
                          _buildInfoRow(
                            Icons.phone,
                            "ফোন",
                            order.customerPhone!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Date Information
                _buildSectionHeader(Icons.calendar_today, "তারিখ তথ্য"),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      if (order.createdAt.isNotEmpty)
                        _buildInfoRow(
                          Icons.add_circle_outline,
                          "তৈরি হয়েছে",
                          order.createdAt,
                        ),
                      if (order.updatedAt.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.update,
                          "আপডেট হয়েছে",
                          order.updatedAt,
                        ),
                      ],
                      if (order.deliveryDate != null &&
                          order.deliveryDate!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.local_shipping,
                          "ডেলিভারি তারিখ",
                          order.deliveryDate!,
                        ),
                      ],
                    ],
                  ),
                ),

                // Description (if available)
                if (order.description != null &&
                    order.description!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _buildSectionHeader(Icons.description, "বর্ণনা"),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.blue.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      order.description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: fontColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: fontColor,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: fontColor.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value.isEmpty ? "-" : value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: fontColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final order = _order!;
    final canCancel = order.statusRaw == '1' || // pending
        order.statusRaw == '2'; // confirmed

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          if (canCancel)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _cancelOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        "অর্ডার বাতিল করুন",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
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
