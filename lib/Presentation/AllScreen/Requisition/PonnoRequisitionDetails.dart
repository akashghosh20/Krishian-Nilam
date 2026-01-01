import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishianarot/AllWidgets/mainAppBar.dart';

import '../../../AllWidgets/mainDrawer.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/requisition_models.dart';
import 'PonnoRequisitionBid.dart';

class PonnoRequisitionDetails extends StatefulWidget {
  const PonnoRequisitionDetails({super.key, required this.requisitionId});

  final int requisitionId;

  @override
  State<PonnoRequisitionDetails> createState() =>
      _PonnoRequisitionDetailsState();
}

class _PonnoRequisitionDetailsState extends State<PonnoRequisitionDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CustomerApi _customerApi = CustomerApi();

  bool _isLoading = true;
  bool _isProcessing = false;
  String? _error;
  Requisition? _requisition;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response =
          await _customerApi.fetchRequisitionDetail(widget.requisitionId);
      if (!mounted) return;
      setState(() {
        _requisition = response.requisition;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = "রিকুইজিশন ডাটা লোড করা যায়নি।";
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadDetail();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Future<void> _editRequisition() async {
    if (_requisition == null) return;
    final updated = await Get.to<bool>(
      () => PonnoRequisitionBid(requisition: _requisition),
    );
    if (updated == true) {
      await _loadDetail();
      Navigator.pop(context, true);
    }
  }

  Future<void> _cancelRequisition() async {
    if (_requisition == null) return;
    setState(() => _isProcessing = true);
    try {
      await _customerApi.cancelRequisition(_requisition!.id);
      if (!mounted) return;
      _showSnack("রিকুইজিশন বাতিল হয়েছে");
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      _showSnack("রিকুইজিশন বাতিল করতে ব্যর্থ", isError: true);
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _deleteRequisition() async {
    if (_requisition == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ডিলিট নিশ্চিত করুন"),
        content: const Text("রিকুইজিশনটি স্থায়ীভাবে ডিলিট হবে।"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("বাতিল"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("ডিলিট"),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isProcessing = true);
    try {
      await _customerApi.deleteRequisition(_requisition!.id);
      if (!mounted) return;
      _showSnack("রিকুইজিশন ডিলিট হয়েছে");
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      _showSnack("ডিলিট করতে ব্যর্থ", isError: true);
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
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
                  child: Text(
                    _error!,
                    style: const TextStyle(fontSize: 14, color: Colors.red),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 20),
                      _buildActionButtons(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummaryCard() {
    final requisition = _requisition!;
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
                    Icons.description_outlined,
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
                        requisition.auctionNo != null
                            ? "রিকুইজিশন #${requisition.auctionNo}"
                            : (requisition.reference.isNotEmpty
                                ? requisition.reference
                                : "রিকুইজিশন #${requisition.id}"),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: fontColor,
                        ),
                      ),
                      if (requisition.customerName != null ||
                          requisition.customerCompany != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              size: 16,
                              color: fontColor.withOpacity(0.7),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                requisition.customerName != null
                                    ? requisition.customerName!
                                    : (requisition.customerCompany ?? ''),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: fontColor.withOpacity(0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (requisition.customerCompany != null &&
                                requisition.customerName != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                requisition.customerCompany!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: fontColor.withOpacity(0.6),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(requisition.status)
                              .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getStatusColor(requisition.status)
                                .withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          requisition.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(requisition.status),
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
                // Product Information Section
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
                        requisition.productName.isEmpty
                            ? '-'
                            : requisition.productName,
                      ),
                      if (requisition.category.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.category,
                          "ক্যাটাগরি",
                          requisition.category,
                        ),
                      ],
                      if (requisition.variant.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.style,
                          "ভেরিয়েন্ট",
                          requisition.variant,
                        ),
                      ],
                      if (requisition.grade.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.star,
                          "গ্রেড",
                          requisition.grade,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Quantity Information
                _buildSectionHeader(Icons.scale, "পরিমাণ তথ্য"),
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
                        Icons.scale_outlined,
                        "পরিমাণ",
                        requisition.quantity.isEmpty
                            ? '-'
                            : "${requisition.quantity}${requisition.unitLabel.isNotEmpty ? ' ${requisition.unitLabel}' : ''}",
                      ),
                      if (requisition.minimumQuantity.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.trending_up,
                          "ন্যূনতম পরিমাণ",
                          "${requisition.minimumQuantity} ${requisition.unitLabel.isNotEmpty ? requisition.unitLabel : ''}",
                        ),
                      ],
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
                      if (requisition.district.isNotEmpty)
                        _buildInfoRow(
                          Icons.location_city,
                          "জেলা",
                          requisition.district,
                        ),
                      if (requisition.policeStation.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.business,
                          "থানা",
                          requisition.policeStation,
                        ),
                      ],
                      if (requisition.union.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          Icons.apartment,
                          "ইউনিয়ন",
                          requisition.union,
                        ),
                      ],
                      if (requisition.address.isNotEmpty) ...[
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
                                    requisition.address,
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
                // Bid Information
                _buildSectionHeader(Icons.gavel, "বিড তথ্য"),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: _buildBidInfoCard(
                              Icons.trending_down,
                              "সর্বনিম্ন বিড",
                              requisition.lowestOffer != null &&
                                      requisition.lowestOffer!.isNotEmpty
                                  ? "৳ ${requisition.lowestOffer}"
                                  : '-',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: primaryColor.withOpacity(0.3),
                          ),
                          Expanded(
                            child: _buildBidInfoCard(
                              Icons.trending_up,
                              "সর্বোচ্চ বিড",
                              requisition.highestBid.isEmpty
                                  ? '-'
                                  : "৳ ${requisition.highestBid}",
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: primaryColor.withOpacity(0.3),
                          ),
                          Expanded(
                            child: _buildBidInfoCard(
                              Icons.people_outline,
                              "মোট বিডার",
                              requisition.totalBidders.toString(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (requisition.deadline.isNotEmpty ||
                    requisition.expiryAt.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _buildSectionHeader(Icons.access_time, "সময়সীমা"),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.access_time, color: Colors.red, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            requisition.deadline,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (requisition.description.isNotEmpty) ...[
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
                      requisition.description,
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
        const SizedBox(width: 10),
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

  Widget _buildBidInfoCard(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 24, color: primaryColor),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: fontColor.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: primaryColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    if (status.contains('অপেক্ষমান') || status.contains('pending')) {
      return Colors.orange;
    } else if (status.contains('চলমান') || status.contains('active')) {
      return Colors.green;
    } else if (status.contains('শেষ') || status.contains('completed')) {
      return Colors.blue;
    } else if (status.contains('বাতিল') || status.contains('cancelled')) {
      return Colors.red;
    }
    return primaryColor;
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: _isProcessing ? null : _editRequisition,
          child: const Text("এডিট করুন"),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: _isProcessing ? null : _cancelRequisition,
          child: const Text("বাতিল করুন"),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: _isProcessing ? null : _deleteRequisition,
          child: const Text("ডিলিট করুন"),
        ),
      ],
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryColor,
      ),
    );
  }
}
