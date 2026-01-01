import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../AllWidgets/mainDrawer.dart';
import '../../../Core/appData.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/auction_models.dart';
import '../../../Data/models/requisition_models.dart';
import 'auction_detail_screen.dart';

class MyAuction extends StatefulWidget {
  @override
  State<MyAuction> createState() => _MyAuctionState();
}

class _MyAuctionState extends State<MyAuction>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CustomerApi _customerApi = CustomerApi();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _error;
  List<Auction> _auctions = const [];
  List<Auction> _allAuctions = const []; // Store all auctions for filtering
  RequisitionFormResponse? _filterForm;
  bool _isFilterLoading = false;
  bool _showFilters = false;
  SelectableItem? _filterProduct;
  SelectableItem? _filterDistrict;
  SelectableItem? _filterPoliceStation;
  SelectableItem? _filterUnion;

  // Tab controller
  late TabController _tabController;
  Timer? _countdownTimer;

  // Header button selection
  int _selectedHeaderButton =
      0; // 0 = Supplier Auction, 1 = Product Requisition Bidding

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        // Tab changed, just reapply filters to existing data
      });
    });
    _loadFilterForm();
    _loadAuctions();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          // Force rebuild to update countdown timers
        });
      }
    });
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

  Future<void> _loadAuctions({String? auctionNo}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _customerApi.fetchAuctions(
        productId: _filterProduct?.id,
        districtId: _filterDistrict?.id,
        policeStationId: _filterPoliceStation?.id,
        unionId: _filterUnion?.id,
      );
      if (!mounted) return;
      setState(() {
        _allAuctions = response.auctions;
        _applySearch();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'নিলাম তালিকা লোড করা যায়নি, পুনরায় চেষ্টা করুন।';
      });
      print('Error loading auctions: $error');
    }
  }

  void _applySearch() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _auctions = _allAuctions;
    } else {
      _auctions = _allAuctions.where((auction) {
        final productName = auction.productName.toLowerCase();
        final auctionNo =
            (auction.auctionNo ?? auction.id.toString()).toLowerCase();
        return productName.contains(query) || auctionNo.contains(query);
      }).toList();
    }
  }

  Future<void> _onRefresh() async {
    await _loadAuctions();
  }

  void _resetFilters() {
    setState(() {
      _filterProduct = null;
      _filterDistrict = null;
      _filterPoliceStation = null;
      _filterUnion = null;
    });
    _loadAuctions();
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

  void _openAuctionDetail(Auction auction) {
    Get.to(() => AuctionDetailScreen(auctionId: auction.id));
  }

  String _formatTimeRemaining(String deadline) {
    if (deadline.isEmpty) return "০০:০০:০০ বাকি";

    try {
      // Parse date string like "31/12/2025 03:15 AM"
      final parts = deadline.split(' ');
      if (parts.length < 2) return "০০:০০:০০ বাকি";

      final datePart = parts[0]; // "31/12/2025"
      final timePart = parts[1]; // "03:15"
      final amPm = parts.length > 2 ? parts[2] : '';

      final dateParts = datePart.split('/');
      if (dateParts.length != 3) return "০০:০০:০০ বাকি";

      final timeParts = timePart.split(':');
      if (timeParts.length != 2) return "০০:০০:০০ বাকি";

      int hour = int.tryParse(timeParts[0]) ?? 0;
      int minute = int.tryParse(timeParts[1]) ?? 0;

      if (amPm.toUpperCase() == 'PM' && hour != 12) hour += 12;
      if (amPm.toUpperCase() == 'AM' && hour == 12) hour = 0;

      final expiryDate = DateTime(
        int.tryParse(dateParts[2]) ?? DateTime.now().year,
        int.tryParse(dateParts[1]) ?? DateTime.now().month,
        int.tryParse(dateParts[0]) ?? DateTime.now().day,
        hour,
        minute,
      );

      final now = DateTime.now();
      final difference = expiryDate.difference(now);

      if (difference.isNegative) return "০০:০০:০০ বাকি";

      final hours = difference.inHours;
      final minutes = difference.inMinutes % 60;
      final seconds = difference.inSeconds % 60;

      return "${hours.toString().padLeft(2, '০')} : ${minutes.toString().padLeft(2, '০')} : ${seconds.toString().padLeft(2, '০')} বাকি";
    } catch (e) {
      return "০০:০০:০০ বাকি";
    }
  }

  Color _getStatusColor(String status) {
    if (status.contains('চলমান') || status.contains('active'))
      return Colors.green;
    if (status.contains('শেষ') || status.contains('completed'))
      return Colors.blue;
    if (status.contains('অপেক্ষমান') || status.contains('pending'))
      return Colors.orange;
    if (status.contains('মেয়াদ') || status.contains('expired'))
      return Colors.red;
    return Colors.grey;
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
        title: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: Image.asset(
                          "assets/sampleprofilepicture.png",
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "সাগতম,\nসাকিবুল হাসান",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Image.asset("assets/appbarmessageicon.png", height: 21),
                    const SizedBox(width: 20),
                    Image.asset("assets/appbarnotificationicon.png",
                        height: 21),
                    const SizedBox(width: 20),
                    Icon(Icons.shopping_cart, color: Colors.white, size: 21),
                    const SizedBox(width: 20),
                    InkWell(
                      onTap: _openDrawer,
                      child:
                          Image.asset("assets/appbarmenuicon.png", height: 21),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
      ),
      body: Column(
        children: [
          // Scrollable top section
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Buttons
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildHeaderButton(
                            text: "সাপ্লাইয়ার অকশন",
                            isSelected: _selectedHeaderButton == 0,
                            onTap: () =>
                                setState(() => _selectedHeaderButton = 0),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildHeaderButton(
                            text: "পণ্য রকুইজিশন বিডিং",
                            isSelected: _selectedHeaderButton == 1,
                            onTap: () =>
                                setState(() => _selectedHeaderButton = 1),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Filter Panel (Moved to top) - Made flexible to prevent overflow
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 200),
                    crossFadeState: _showFilters
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: _buildFilterPanel(),
                    ),
                  ),

                  // Filter Toggle Button
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Align(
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
                          _showFilters
                              ? Icons.filter_alt_off
                              : Icons.filter_alt,
                          color: primaryColor,
                        ),
                        label: Text(
                          _showFilters ? "ফিল্টার লুকান" : "ফিল্টার দেখুন",
                          style: TextStyle(color: primaryColor),
                        ),
                      ),
                    ),
                  ),

                  // Search Bar - Exact design from image
                  Padding(
                    padding: const EdgeInsets.all(16),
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
                                prefixIcon: Icon(Icons.search,
                                    color: primaryColor, size: 24),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _applySearch();
                                });
                              },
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
                            onPressed: () => setState(() => _applySearch()),
                            icon: Icon(Icons.search,
                                color: Colors.white, size: 24),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Tabs
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: primaryColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: fontColor,
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: const [
                        Tab(text: "চলতি বিডিং"),
                        Tab(text: "শেষ হয়েছে"),
                        Tab(text: "আপকামিং বিড"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Auction List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState()
                      : _buildAuctionList(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.toNamed(AppRoutes.PONNOREQUISITION);
        },
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "রিকুইজিশন তৈরি করুন",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeaderButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: primaryColor,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : primaryColor,
            ),
            textAlign: TextAlign.center,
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
                onPressed: () => _loadAuctions(
                  auctionNo: _searchController.text.trim().isEmpty
                      ? null
                      : _searchController.text.trim(),
                ),
                child: const Text("পুনরায় চেষ্টা করুন"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Auction> get _filteredAuctions {
    if (_auctions.isEmpty) return [];

    // Filter based on selected tab
    final statusFilter = _getStatusFilterForTab(_tabController.index);
    if (statusFilter == null) return _auctions;

    return _auctions.where((auction) {
      final statusRaw = auction.statusRaw.toLowerCase();
      return statusFilter.contains(statusRaw);
    }).toList();
  }

  List<String>? _getStatusFilterForTab(int tabIndex) {
    switch (tabIndex) {
      case 0: // চলতি বিডিং (Current Bidding) - Status 2 = ACTIVE
        return ['2', 'active'];
      case 1: // শেষ হয়েছে (Finished) - Status 3 = COMPLETED
        return ['3', 'completed'];
      case 2: // আপকামিং বিড (Upcoming Bid) - Status 1 = PENDING
        return ['1', 'pending'];
      default:
        return null;
    }
  }

  Widget _buildAuctionList() {
    final filteredAuctions = _filteredAuctions;

    if (filteredAuctions.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: Get.height * 0.15),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.gavel_outlined,
                  size: 64,
                  color: primaryColor.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  "কোন নিলাম পাওয়া যায়নি",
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: filteredAuctions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final auction = filteredAuctions[index];
        return _buildBidCard(auction);
      },
    );
  }

  Widget _buildBidCard(Auction auction) {
    final auctionNo = auction.auctionNo ?? auction.id.toString();

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Bid number + Product name on left, Timer on right
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "বিড - $auctionNo",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: fontColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        auction.productName.isEmpty
                            ? 'N/A'
                            : auction.productName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: fontColor,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                // Timer with red background
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time, size: 16, color: Colors.red),
                      SizedBox(width: 4),
                      Text(
                        _formatTimeRemaining(auction.deadline),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 8),

            // Product details in gray text
            Text(
              "পরিমাণ: ${auction.quantity} ${auction.unit}, ${auction.districtName ?? ''}, ${auction.policeStationName ?? ''}\n"
              "ডেলিভারি নগদী\n"
              "পরিমাণ: ${auction.quantity} ${auction.unit}\n"
              "ন্যূনতম অর্ডারের পরিমাণ: ${auction.quantity} ${auction.unit}",
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),

            SizedBox(height: 12),

            // Price info on right side
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "বেইস মূল্য: ৳ ${auction.minimumBidPrice}/ ${auction.unit}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fontColor,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "মোট বিডার: ${auction.totalBidders}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fontColor,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "সর্বোচ্চ বিড: ৳ ${auction.highestBidPrice.isEmpty ? '০' : auction.highestBidPrice}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fontColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 12),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _openAuctionDetail(auction),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primaryColor, width: 2),
                      foregroundColor: primaryColor,
                      padding: EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "বিস্তারিত",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _openAuctionDetail(auction),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "বিড করুন",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
        mainAxisSize: MainAxisSize.min,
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
                  onPressed: () => _loadAuctions(),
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
