import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishianarot/AllWidgets/mainAppBar.dart';

import '../../../AllWidgets/mainDrawer.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/requisition_models.dart';
import 'PonnoRequisitionDetails.dart';
import 'PonnoRequisitionBid.dart';

class PonnoRequisition extends StatefulWidget {
  @override
  State<PonnoRequisition> createState() => _PonnoRequisitionState();
}

class _PonnoRequisitionState extends State<PonnoRequisition> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CustomerApi _customerApi = CustomerApi();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _error;
  List<Requisition> _requisitions = const [];
  RequisitionFormResponse? _filterForm;
  bool _isFilterLoading = false;
  bool _showFilters = false;
  SelectableItem? _filterProduct;
  SelectableItem? _filterDistrict;
  SelectableItem? _filterPoliceStation;
  SelectableItem? _filterUnion;

  @override
  void initState() {
    super.initState();
    _loadFilterForm();
    _loadRequisitions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Future<void> _loadFilterForm() async {
    setState(() {
      _isFilterLoading = true;
    });
    try {
      final form = await _customerApi.fetchRequisitionCreateForm();
      if (!mounted) return;
      setState(() {
        _filterForm = form;
        _isFilterLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isFilterLoading = false;
      });
    }
  }

  Future<void> _loadRequisitions({String? requisitionNo}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _customerApi.fetchRequisitions(
        productId: _filterProduct?.id,
        districtId: _filterDistrict?.id,
        policeStationId: _filterPoliceStation?.id,
        unionId: _filterUnion?.id,
        auctionNo: requisitionNo,
      );
      if (!mounted) return;
      setState(() {
        _requisitions = response.requisitions;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = "রিকুইজিশন লোড করা যায়নি, পুনরায় চেষ্টা করুন।";
      });
      // Debug: Print error for troubleshooting
      print('Error loading requisitions: $error');
    }
  }

  Future<void> _onRefresh() async {
    await _loadRequisitions(
      requisitionNo: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );
  }

  void _resetFilters() {
    setState(() {
      _filterProduct = null;
      _filterDistrict = null;
      _filterPoliceStation = null;
      _filterUnion = null;
    });
    _loadRequisitions(
      requisitionNo: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );
  }

  List<SelectableItem> get _filteredPoliceStations {
    if (_filterForm == null) return const [];
    if (_filterDistrict == null) {
      return _filterForm!.policeStations;
    }
    return _filterForm!.policeStations.where((station) {
      final districtId = station.metadataValue('district_id');
      if (districtId.isEmpty) return true;
      return districtId == _filterDistrict!.id;
    }).toList();
  }

  List<SelectableItem> get _filteredUnions {
    if (_filterForm == null) return const [];
    return _filterForm!.unions.where((union) {
      final districtId = union.metadataValue('district_id');
      final policeId = union.metadataValue('police_station_id');
      final matchesDistrict = districtId.isEmpty ||
          _filterDistrict == null ||
          districtId == _filterDistrict!.id;
      final matchesPolice = policeId.isEmpty ||
          _filterPoliceStation == null ||
          policeId == _filterPoliceStation!.id;
      return matchesDistrict && matchesPolice;
    }).toList();
  }

  void _openDetail(Requisition requisition) async {
    final updated = await Get.to<bool>(
      () => PonnoRequisitionDetails(requisitionId: requisition.id),
    );
    if (updated == true) {
      _onRefresh();
    }
  }

  void _openCreateForm() async {
    final created = await Get.to<bool>(
      () => PonnoRequisitionBid(),
    );
    if (created == true) {
      _onRefresh();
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("নতুন রিকুইজিশন"),
        onPressed: _openCreateForm,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: "রিকুইজিশন / অকশন নম্বর",
                          hintStyle: TextStyle(
                            color: fontColor.withOpacity(0.5),
                          ),
                          prefixIcon: Icon(Icons.search, color: primaryColor),
                          filled: true,
                          fillColor: backgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: primaryColor),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: primaryColor.withOpacity(0.3),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: primaryColor,
                              width: 2,
                            ),
                          ),
                        ),
                        style: TextStyle(color: fontColor),
                        onSubmitted: (value) => _loadRequisitions(
                          requisitionNo:
                              value.trim().isEmpty ? null : value.trim(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _loadRequisitions(
                        requisitionNo: _searchController.text.trim().isEmpty
                            ? null
                            : _searchController.text.trim(),
                      ),
                      child: const Text("অনুসন্ধান"),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _filterForm == null
                        ? null
                        : () {
                            setState(() {
                              _showFilters = !_showFilters;
                            });
                          },
                    icon: Icon(
                      _showFilters ? Icons.filter_alt_off : Icons.filter_alt,
                      color: primaryColor,
                    ),
                    label: Text(
                      _showFilters ? "ফিল্টার লুকান" : "ফিল্টার দেখুন",
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 200),
                  crossFadeState: _showFilters
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox.shrink(),
                  secondChild: _buildFilterPanel(),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState()
                      : _buildRequisitionList(),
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
                onPressed: _loadRequisitions,
                child: const Text("পুনরায় চেষ্টা করুন"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequisitionList() {
    if (_requisitions.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: Get.height * 0.15),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: primaryColor.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  "কোন রিকুইজিশন পাওয়া যায়নি",
                  style: TextStyle(
                    fontSize: 16,
                    color: fontColor.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "নতুন রিকুইজিশন তৈরি করুন",
                  style: TextStyle(
                    fontSize: 14,
                    color: fontColor.withOpacity(0.5),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _requisitions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final requisition = _requisitions[index];
        return InkWell(
          onTap: () => _openDetail(requisition),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: primaryColor.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with reference and status
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: primaryColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.description_outlined,
                                size: 20,
                                color: primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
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
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: fontColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (requisition.productName.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      requisition.productName,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: fontColor.withOpacity(0.7),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(requisition.status)
                              .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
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
                // Content
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Details Section
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            if (requisition.category.isNotEmpty ||
                                requisition.variant.isNotEmpty ||
                                requisition.grade.isNotEmpty)
                              Row(
                                children: [
                                  if (requisition.category.isNotEmpty)
                                    Expanded(
                                      child: _buildDetailChip(
                                        Icons.category,
                                        "ক্যাটাগরি",
                                        requisition.category,
                                      ),
                                    ),
                                  if (requisition.category.isNotEmpty &&
                                      requisition.variant.isNotEmpty)
                                    const SizedBox(width: 8),
                                  if (requisition.variant.isNotEmpty)
                                    Expanded(
                                      child: _buildDetailChip(
                                        Icons.style,
                                        "ভেরিয়েন্ট",
                                        requisition.variant,
                                      ),
                                    ),
                                  if (requisition.variant.isNotEmpty &&
                                      requisition.grade.isNotEmpty)
                                    const SizedBox(width: 8),
                                  if (requisition.grade.isNotEmpty)
                                    Expanded(
                                      child: _buildDetailChip(
                                        Icons.star,
                                        "গ্রেড",
                                        requisition.grade,
                                      ),
                                    ),
                                ],
                              ),
                            if (requisition.category.isNotEmpty ||
                                requisition.variant.isNotEmpty ||
                                requisition.grade.isNotEmpty)
                              const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoChip(
                                    icon: Icons.scale_outlined,
                                    label: "পরিমাণ",
                                    value: requisition.quantity.isEmpty
                                        ? '-'
                                        : "${requisition.quantity} ${requisition.unitLabel.isNotEmpty ? requisition.unitLabel : ''}",
                                  ),
                                ),
                                if (requisition.minimumQuantity.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildInfoChip(
                                      icon: Icons.trending_up_outlined,
                                      label: "মিনিমাম",
                                      value:
                                          "${requisition.minimumQuantity} ${requisition.unitLabel.isNotEmpty ? requisition.unitLabel : ''}",
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Description
                      if (requisition.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  requisition.description,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: fontColor.withOpacity(0.8),
                                    height: 1.5,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // Location Section
                      if (requisition.district.isNotEmpty ||
                          requisition.address.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.green.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 18,
                                    color: Colors.green,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "ডেলিভারি তথ্য",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: fontColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (requisition.district.isNotEmpty)
                                _buildLocationRow(
                                  Icons.location_city,
                                  requisition.district,
                                  requisition.policeStation,
                                  requisition.union,
                                ),
                              if (requisition.address.isNotEmpty) ...[
                                if (requisition.district.isNotEmpty)
                                  const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.home,
                                      size: 16,
                                      color: Colors.green.withOpacity(0.7),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        requisition.address,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: fontColor.withOpacity(0.8),
                                          height: 1.4,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      // Customer Info (if available)
                      if (requisition.customerName != null ||
                          requisition.customerCompany != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person_outline,
                                size: 18,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (requisition.customerName != null)
                                      Text(
                                        requisition.customerName!,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: fontColor,
                                        ),
                                      ),
                                    if (requisition.customerCompany !=
                                        null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        requisition.customerCompany!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: fontColor.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Bid info footer
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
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
                                  child: _buildBidInfo(
                                    icon: Icons.trending_down,
                                    label: "সর্বনিম্ন বিড",
                                    value: requisition.lowestOffer != null &&
                                            requisition.lowestOffer!.isNotEmpty
                                        ? "৳ ${requisition.lowestOffer}"
                                        : '-',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: primaryColor.withOpacity(0.3),
                                ),
                                Expanded(
                                  child: _buildBidInfo(
                                    icon: Icons.trending_up,
                                    label: "সর্বোচ্চ বিড",
                                    value: requisition.highestBid.isNotEmpty
                                        ? "৳ ${requisition.highestBid}"
                                        : '-',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: primaryColor.withOpacity(0.3),
                                ),
                                Expanded(
                                  child: _buildBidInfo(
                                    icon: Icons.people_outline,
                                    label: "মোট বিডার",
                                    value: requisition.totalBidders.toString(),
                                  ),
                                ),
                              ],
                            ),
                            if (requisition.deadline.isNotEmpty ||
                                requisition.expiryAt.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 16,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "শেষ সময়: ${requisition.expiryAt.isNotEmpty ? requisition.expiryAt : requisition.deadline}",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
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
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: primaryColor),
          const SizedBox(width: 4),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: fontColor.withOpacity(0.6),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fontColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: primaryColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: fontColor.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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

  Widget _buildDetailChip(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: primaryColor),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: fontColor.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: fontColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(
      IconData icon, String district, String policeStation, String union) {
    final locationParts = <String>[];

    // Helper to clean and validate location strings
    String cleanLocation(String? loc) {
      if (loc == null || loc.isEmpty) return '';
      // Remove any object-like strings
      if (loc.startsWith('{') ||
          loc.startsWith('[') ||
          loc.contains('Instance of')) {
        return '';
      }
      return loc.trim();
    }

    final cleanDistrict = cleanLocation(district);
    final cleanPoliceStation = cleanLocation(policeStation);
    final cleanUnion = cleanLocation(union);

    if (cleanDistrict.isNotEmpty) locationParts.add(cleanDistrict);
    if (cleanPoliceStation.isNotEmpty) locationParts.add(cleanPoliceStation);
    if (cleanUnion.isNotEmpty) locationParts.add(cleanUnion);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.green.withOpacity(0.7)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            locationParts.isEmpty ? '-' : locationParts.join(', '),
            style: TextStyle(
              fontSize: 12,
              color: fontColor.withOpacity(0.7),
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterPanel() {
    if (_isFilterLoading) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(
            color: primaryColor,
          ),
        ),
      );
    }
    if (_filterForm == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            "ফিল্টার ডাটা পাওয়া যায়নি",
            style: TextStyle(
              fontSize: 13,
              color: fontColor.withOpacity(0.7),
            ),
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildFilterDropdown(
            label: "পণ্য",
            items: _filterForm!.products,
            value: _filterProduct,
            onChanged: (value) => setState(() {
              _filterProduct = value;
            }),
          ),
          const SizedBox(height: 10),
          _buildFilterDropdown(
            label: "ডেলিভারি জেলা",
            items: _filterForm!.districts,
            value: _filterDistrict,
            onChanged: (value) => setState(() {
              _filterDistrict = value;
              _filterPoliceStation = null;
              _filterUnion = null;
            }),
          ),
          const SizedBox(height: 10),
          _buildFilterDropdown(
            label: "থানা",
            items: _filteredPoliceStations,
            value: _filterPoliceStation,
            onChanged: (value) => setState(() {
              _filterPoliceStation = value;
              _filterUnion = null;
            }),
          ),
          const SizedBox(height: 10),
          _buildFilterDropdown(
            label: "ইউনিয়ন",
            items: _filteredUnions,
            value: _filterUnion,
            onChanged: (value) => setState(() {
              _filterUnion = value;
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetFilters,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryColor),
                    foregroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("রিসেট"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _loadRequisitions(
                    requisitionNo: _searchController.text.trim().isEmpty
                        ? null
                        : _searchController.text.trim(),
                  ),
                  child: const Text("ফিল্টার প্রয়োগ করুন"),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required List<SelectableItem> items,
    required SelectableItem? value,
    required ValueChanged<SelectableItem?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: fontColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<SelectableItem>(
          value: value,
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item.label,
                    style: TextStyle(color: fontColor),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: backgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: primaryColor.withOpacity(0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
          ),
          dropdownColor: Colors.white,
          icon: Icon(Icons.arrow_drop_down, color: primaryColor),
        ),
      ],
    );
  }
}
