import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishianarot/Presentation/AllScreen/Bid/BidDetailScreen.dart';

import '../../../AllWidgets/mainAppBar.dart';
import '../../../Core/appData.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Core/responsive.dart';
import '../../../Core/token_storage.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/auction_models.dart';
import '../../../Data/models/requisition_models.dart';

class MyBid extends StatefulWidget {
  @override
  State<MyBid> createState() => _MyBidState();
}

class _MyBidState extends State<MyBid> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final CustomerApi _customerApi = CustomerApi();

  bool _isLoading = true;
  String? _error;
  List<Bid> _bids = const [];
  RequisitionFormResponse? _bidForm;

  // Tab controller
  TabController? _tabController;
  Timer? _countdownTimer;

  // Header button selection
  int _selectedHeaderButton =
      0; // 0 = Supplier Auction, 1 = Product Requisition Bidding

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBidForm();
    _loadBids();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _tabController?.dispose();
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

  Future<void> _loadBidForm() async {
    try {
      final form = await _customerApi.fetchRequisitionCreateForm();
      if (!mounted) return;
      setState(() {
        _bidForm = form;
      });
    } catch (_) {
      // Ignore error
    }
  }

  Future<void> _loadBids() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _customerApi.fetchMyBids();
      if (!mounted) return;
      setState(() {
        _bids = response.bids;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = "আমার বিড লোড করা যায়নি, পুনরায় চেষ্টা করুন।";
      });
    }
  }

  Future<void> _onRefresh() async {
    await _loadBids();
  }

  String _formatTimeRemaining(String? expiryAt) {
    if (expiryAt == null || expiryAt.isEmpty) return "০০:০০:০০ বাকি";

    try {
      // Parse date string like "31/12/2025 03:15 AM"
      final parts = expiryAt.split(' ');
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

  List<Bid> get _filteredBids {
    if (_tabController == null) return _bids;
    switch (_tabController!.index) {
      case 0: // চলতি বিডিং (Current Bidding) - Status 1 (PENDING) or 2 (ACTIVE)
        return _bids
            .where((bid) =>
                bid.statusRaw == '1' ||
                bid.statusRaw == '2' ||
                bid.statusRaw == 'pending' ||
                bid.statusRaw == 'active')
            .toList();
      case 1: // জয়ী বিডসমূহ (Won Bids) - Status 3 (APPROVED) only
        return _bids
            .where((bid) => bid.statusRaw == '3' || bid.statusRaw == 'approved')
            .toList();
      case 2: // হিস্টরি (History) - Status 4 (REJECTED) and 5 (CANCELLED)
        return _bids
            .where((bid) =>
                bid.statusRaw == '4' ||
                bid.statusRaw == '5' ||
                bid.statusRaw == 'rejected' ||
                bid.statusRaw == 'cancelled')
            .toList();
      default:
        return _bids;
    }
  }

  Future<void> _updateBidPrice(Bid bid) async {
    if (_bidForm == null) {
      _showSnack("লোকেশন ডাটা লোড করা যায়নি", isError: true);
      return;
    }

    final priceController = TextEditingController(text: bid.price);
    final quantityController = TextEditingController(text: bid.quantity);
    final remarksController = TextEditingController(text: bid.remarks);
    final unitPriceController = TextEditingController();

    // Fetch auction detail to get address info
    Auction? auction;
    try {
      final auctionDetail =
          await _customerApi.fetchAuctionDetail(bid.auctionId);
      auction = auctionDetail.auction;
    } catch (_) {}

    final addressController = TextEditingController(
      text: auction?.address ?? '',
    );

    SelectableItem? selectedDistrict;
    SelectableItem? selectedPolice;
    SelectableItem? selectedUnion;

    if (auction != null) {
      selectedDistrict =
          _findSelectable(_bidForm!.districts, auction.districtId);
      selectedPolice =
          _findSelectable(_bidForm!.policeStations, auction.policeStationId);
      selectedUnion = _findSelectable(_bidForm!.unions, auction.unionId);
    }

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredPolice = _filterBidPoliceStations(selectedDistrict);
            final filteredUnions =
                _filterBidUnions(selectedDistrict, selectedPolice);
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.red, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          "বিড মুল্য আপডেট করুন",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: fontColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildFormField(
                      label: "বিডিং মূল্য",
                      controller: priceController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: "পরিমাণ",
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: "একক মূল্য",
                      controller: unitPriceController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField(
                      label: "জেলা",
                      items: _bidForm!.districts,
                      value: selectedDistrict,
                      onChanged: (value) {
                        setModalState(() {
                          selectedDistrict = value;
                          selectedPolice = null;
                          selectedUnion = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField(
                      label: "থানা",
                      items: filteredPolice,
                      value: selectedPolice,
                      onChanged: (value) {
                        setModalState(() {
                          selectedPolice = value;
                          selectedUnion = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildDropdownField(
                      label: "ইউনিয়ন",
                      items: filteredUnions,
                      value: selectedUnion,
                      onChanged: (value) {
                        setModalState(() {
                          selectedUnion = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: "ডেলিভারি ঠিকানা",
                      controller: addressController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: "নির্দেশনা (ঐচ্ছিক)",
                      controller: remarksController,
                      keyboardType: TextInputType.text,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: primaryColor, width: 1.5),
                              foregroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "বাতিল",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              final price = priceController.text.trim();
                              final quantity = quantityController.text.trim();
                              final unitPrice = unitPriceController.text.trim();
                              final address = addressController.text.trim();
                              if (price.isEmpty ||
                                  quantity.isEmpty ||
                                  unitPrice.isEmpty ||
                                  address.isEmpty ||
                                  selectedDistrict == null ||
                                  selectedPolice == null ||
                                  selectedUnion == null) {
                                _showSnack(
                                  "সব তথ্য সঠিকভাবে প্রদান করুন",
                                  isError: true,
                                );
                                return;
                              }
                              Navigator.pop(context, true);
                            },
                            child: const Text(
                              "আপডেট করুন",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result != true) return;

    try {
      final request = BidSubmitRequest(
        price: priceController.text.trim(),
        quantity: quantityController.text.trim(),
        districtId: selectedDistrict!.id,
        policeStationId: selectedPolice!.id,
        unionId: selectedUnion!.id,
        address: addressController.text.trim(),
        unitPrice: unitPriceController.text.trim(),
        remarks: remarksController.text.trim().isEmpty
            ? null
            : remarksController.text.trim(),
      );
      await _customerApi.updateBid(
        auctionId: bid.auctionId,
        bidId: bid.id,
        request: request,
      );
      if (!mounted) return;
      _showSnack("বিড আপডেট হয়েছে");
      await _loadBids();
    } catch (error) {
      if (!mounted) return;
      _showSnack("অপারেশন সফল হয়নি, পুনরায় চেষ্টা করুন।", isError: true);
    }
  }

  Future<void> _cancelBid(Bid bid) async {
    try {
      await _customerApi.cancelBid(
        auctionId: bid.auctionId,
        bidId: bid.id,
      );
      if (!mounted) return;
      _showSnack("বিড বাতিল হয়েছে");
      await _loadBids();
    } catch (error) {
      if (!mounted) return;
      _showSnack("বিড বাতিল করতে ব্যর্থ", isError: true);
    }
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
          // Header Buttons
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: _buildHeaderButton(
                    text: "সাপ্লাইয়ার অকশন",
                    isSelected: _selectedHeaderButton == 0,
                    onTap: () => setState(() => _selectedHeaderButton = 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildHeaderButton(
                    text: "পণ্য রকুইজিশন বিডিং",
                    isSelected: _selectedHeaderButton == 1,
                    onTap: () => setState(() => _selectedHeaderButton = 1),
                  ),
                ),
              ],
            ),
          ),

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
              controller: _tabController!,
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
                Tab(text: "জয়ী বিডসমূহ"),
                Tab(text: "হিস্টরি"),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Bid List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorState()
                      : _buildBidList(),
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
                    // Already on Bid page, just close drawer
                    Navigator.pop(context);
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.gavel,
              size: 18,
              color: isSelected ? Colors.white : primaryColor,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : primaryColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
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
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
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
                onPressed: _loadBids,
                child: const Text("পুনরায় চেষ্টা করুন"),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBidList() {
    final filteredBids = _filteredBids;

    if (filteredBids.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(
            child: Text(
              "আপনার কোনো বিড নেই",
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: filteredBids.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final bid = filteredBids[index];
        return _buildBidCard(bid);
      },
    );
  }

  Widget _buildBidCard(Bid bid) {
    return GestureDetector(
      onTap: () {
        // Navigate to bid detail screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BidDetailScreen(
              bidId: bid.id,
              auctionId: bid.auctionId,
            ),
          ),
        );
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
              // Header
              Row(
                children: [
                  Text(
                    "বিড- ${bid.id}",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: fontColor,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time, size: 16, color: Colors.red),
                        const SizedBox(width: 6),
                        Text(
                          _formatTimeRemaining(bid.auction?.deadline),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Product name
              Text(
                bid.auction?.productName ?? 'N/A',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fontColor,
                ),
              ),
              const SizedBox(height: 16),

              // Bid Details Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "বিড মূল্যঃ",
                          style: TextStyle(
                            fontSize: 12,
                            color: fontColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "৳ ${bid.unitPrice ?? bid.price} ${bid.unitLabel ?? ''}",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "পরিমাণঃ",
                          style: TextStyle(
                            fontSize: 12,
                            color: fontColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${bid.quantity} ${bid.unitLabel ?? ''}",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: fontColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Update Bid Alert
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.warning_amber_rounded,
                                  size: 16, color: Colors.red),
                              const SizedBox(width: 6),
                              Text(
                                "বিড মুল্য আপডেট করুন",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "বেইজ মূল্যঃ",
                          style: TextStyle(
                            fontSize: 12,
                            color: fontColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (bid.auction?.minimumBidPrice != null &&
                                  bid.auction!.minimumBidPrice.isNotEmpty)
                              ? "৳ ${bid.auction!.minimumBidPrice}/${bid.auction?.unit ?? ''}"
                              : '-',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: fontColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "মোট বিডারঃ",
                          style: TextStyle(
                            fontSize: 12,
                            color: fontColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${bid.auction?.totalBidders ?? 0}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: fontColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "সর্বোচ্চ বিডঃ",
                          style: TextStyle(
                            fontSize: 12,
                            color: fontColor.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bid.auction?.highestBidPrice != null &&
                                  bid.auction!.highestBidPrice.isNotEmpty
                              ? "৳ ${bid.auction!.highestBidPrice}"
                              : '-',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: fontColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => _cancelBid(bid),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red, width: 1.5),
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "ক্যান্সেল",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _updateBidPrice(bid),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "আপডেট",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: fontColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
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
        ),
      ],
    );
  }

  Widget _buildDropdownField({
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
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: fontColor,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<SelectableItem>(
          value: value != null && items.contains(value) ? value : null,
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item.label),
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

  SelectableItem? _findSelectable(List<SelectableItem> items, String id) {
    if (id.isEmpty) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<SelectableItem> _filterBidPoliceStations(SelectableItem? district) {
    if (_bidForm == null) return const <SelectableItem>[];
    final stations = _bidForm!.policeStations;
    if (district == null) return stations;
    return stations.where((station) {
      final districtId = station.metadataValue('district_id');
      return districtId.isEmpty || districtId == district.id;
    }).toList();
  }

  List<SelectableItem> _filterBidUnions(
    SelectableItem? district,
    SelectableItem? policeStation,
  ) {
    if (_bidForm == null) return const <SelectableItem>[];
    final unions = _bidForm!.unions;
    return unions.where((union) {
      final districtId = union.metadataValue('district_id');
      final policeId = union.metadataValue('police_station_id');
      final matchesDistrict =
          district == null || districtId.isEmpty || districtId == district.id;
      final matchesPolice = policeStation == null ||
          policeId.isEmpty ||
          policeId == policeStation.id;
      return matchesDistrict && matchesPolice;
    }).toList();
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
