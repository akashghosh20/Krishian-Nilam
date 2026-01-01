import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/auction_models.dart';
import 'UpdateBidScreen.dart';
import '../Auction/auction_detail_screen.dart';

class BidDetailScreen extends StatefulWidget {
  final int bidId;
  final int auctionId;

  const BidDetailScreen({
    Key? key,
    required this.bidId,
    required this.auctionId,
  }) : super(key: key);

  @override
  State<BidDetailScreen> createState() => _BidDetailScreenState();
}

class _BidDetailScreenState extends State<BidDetailScreen> {
  final CustomerApi _customerApi = CustomerApi();
  bool _isLoading = true;
  String? _error;
  Bid? _bid;

  @override
  void initState() {
    super.initState();
    _loadBidDetail();
  }

  Future<void> _loadBidDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _customerApi.fetchBidDetail(
        auctionId: widget.auctionId,
        bidId: widget.bidId,
      );

      // Debug: Print bid data
      print('=== BID DETAIL DEBUG ===');
      print('Bid ID: ${response.bid.id}');
      print('Auction ID: ${response.bid.auctionId}');
      print('Price: ${response.bid.price}');
      print('Unit Price: ${response.bid.unitPrice}');
      print('Quantity: ${response.bid.quantity}');
      print('Status: ${response.bid.status}');
      print('StatusRaw: ${response.bid.statusRaw}');
      print('Has Auction: ${response.bid.auction != null}');
      if (response.bid.auction != null) {
        print('Auction Product Name: ${response.bid.auction!.productName}');
        print('Auction No: ${response.bid.auction!.auctionNo}');
      }
      print('======================');

      if (!mounted) return;
      setState(() {
        _bid = response.bid;
        _isLoading = false;
      });
    } catch (error) {
      print('Error loading bid detail: $error');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'বিড বিস্তারিত লোড করা যায়নি: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appbarColor,
        title: Text(
          "বিডের বিস্তারিত",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.3),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : _error != null
              ? _buildErrorState()
              : _buildContent(),
      // Add bottom navigation bar
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: 'assets/navbarhomeicon.png',
                label: 'হোম',
                onTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              _buildNavItem(
                icon: 'assets/navbarbidicon.png',
                label: 'পণ্য',
                onTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              _buildNavItem(
                icon: 'assets/navbarordericon.png',
                label: 'অর্ডার',
                onTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              _buildNavItem(
                icon: 'assets/navbarbidicon.png',
                label: 'নিলাম',
                onTap: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
              _buildNavItem(
                icon: 'assets/navbarmybidicon.png',
                label: 'আমার বিড',
                isSelected: true,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String icon,
    required String label,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              icon,
              height: 24,
              color: isSelected ? primaryColor : Colors.grey.shade600,
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? primaryColor : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text(
            _error ?? '',
            style: TextStyle(fontSize: 16, color: fontColor),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadBidDetail,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text("পুনরায় চেষ্টা করুন"),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_bid == null) return SizedBox.shrink();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Stepper
          _buildStatusStepper(),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Info Card
                _buildProductCard(),

                SizedBox(height: 16),

                // Bid Information
                _buildBidInfo(),

                SizedBox(height: 16),

                // Auction Information
                _buildAuctionInfo(),

                SizedBox(height: 16),

                // Location Information
                _buildLocationInfo(),

                SizedBox(height: 16),

                // Supplier/Agent Information (if available)
                _buildSupplierInfo(),

                SizedBox(height: 24),

                // Action Buttons
                _buildActionButtons(),

                SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusStepper() {
    final currentStep = _getCurrentStep(_bid!.statusRaw);

    final steps = [
      {'label': 'বিড জমা', 'icon': Icons.send},
      {'label': 'অপেক্ষমাণ', 'icon': Icons.hourglass_empty},
      {'label': 'চলমান', 'icon': Icons.play_circle},
      {'label': 'সম্পন্ন', 'icon': Icons.check_circle},
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Stepper Line
          Row(
            children: List.generate(steps.length, (index) {
              final isActive = index <= currentStep;
              final isLast = index == steps.length - 1;

              return Expanded(
                child: Row(
                  children: [
                    // Step Circle
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? primaryColor : Colors.grey.shade300,
                        border: Border.all(
                          color: isActive ? primaryColor : Colors.grey.shade400,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        steps[index]['icon'] as IconData,
                        color: isActive ? Colors.white : Colors.grey.shade600,
                        size: 20,
                      ),
                    ),
                    // Connecting Line
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < currentStep
                              ? primaryColor
                              : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),

          SizedBox(height: 12),

          // Step Labels
          Row(
            children: List.generate(steps.length, (index) {
              final isActive = index <= currentStep;

              return Expanded(
                child: Text(
                  steps[index]['label'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    color: isActive ? primaryColor : Colors.grey.shade600,
                  ),
                ),
              );
            }),
          ),

          SizedBox(height: 16),

          // Current Status Message
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getStatusColor(_bid!.statusRaw).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _getStatusColor(_bid!.statusRaw).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getStatusIcon(_bid!.statusRaw),
                  color: _getStatusColor(_bid!.statusRaw),
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  _getStatusLabel(_bid!.statusRaw),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(_bid!.statusRaw),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getCurrentStep(String statusRaw) {
    final normalized = statusRaw.trim().toLowerCase();

    if (normalized == '1' || normalized == 'pending') {
      return 1; // Pending
    } else if (normalized == '2' ||
        normalized == 'active' ||
        normalized == 'in_progress') {
      return 2; // Active
    } else if (normalized == '3' ||
        normalized == 'approved' ||
        normalized == 'completed') {
      return 3; // Completed
    } else if (normalized == '4' || normalized == 'rejected') {
      return 1; // Show as pending but with rejected status
    } else if (normalized == '5' ||
        normalized == 'cancelled' ||
        normalized == 'canceled') {
      return 0; // Show as submitted but cancelled
    }

    return 0; // Default to first step
  }

  Color _getStatusColor(String statusRaw) {
    final normalized = statusRaw.trim().toLowerCase();

    if (normalized == '1' || normalized == 'pending') {
      return Colors.orange;
    } else if (normalized == '2' ||
        normalized == 'active' ||
        normalized == 'in_progress') {
      return Colors.blue;
    } else if (normalized == '3' ||
        normalized == 'approved' ||
        normalized == 'completed') {
      return Colors.green;
    } else if (normalized == '4' || normalized == 'rejected') {
      return Colors.red;
    } else if (normalized == '5' ||
        normalized == 'cancelled' ||
        normalized == 'canceled') {
      return Colors.grey;
    }

    return Colors.grey;
  }

  IconData _getStatusIcon(String statusRaw) {
    final normalized = statusRaw.trim().toLowerCase();

    if (normalized == '1' || normalized == 'pending') {
      return Icons.hourglass_empty;
    } else if (normalized == '2' ||
        normalized == 'active' ||
        normalized == 'in_progress') {
      return Icons.play_circle;
    } else if (normalized == '3' ||
        normalized == 'approved' ||
        normalized == 'completed') {
      return Icons.check_circle;
    } else if (normalized == '4' || normalized == 'rejected') {
      return Icons.cancel;
    } else if (normalized == '5' ||
        normalized == 'cancelled' ||
        normalized == 'canceled') {
      return Icons.block;
    }

    return Icons.help;
  }

  String _getStatusLabel(String statusRaw) {
    final normalized = statusRaw.trim().toLowerCase();

    if (normalized == '1' || normalized == 'pending') {
      return 'অপেক্ষমাণ - অনুমোদনের জন্য অপেক্ষা করছে';
    } else if (normalized == '2' ||
        normalized == 'active' ||
        normalized == 'in_progress') {
      return 'চলমান - নিলাম চলছে';
    } else if (normalized == '3' ||
        normalized == 'approved' ||
        normalized == 'completed') {
      return 'গৃহীত হয়েছে - বিড সফল';
    } else if (normalized == '4' || normalized == 'rejected') {
      return 'গৃহীত হয়নি - বিড প্রত্যাখ্যাত';
    } else if (normalized == '5' ||
        normalized == 'cancelled' ||
        normalized == 'canceled') {
      return 'বাতিল - বিড বাতিল করা হয়েছে';
    }

    return _bid!.status.isNotEmpty ? _bid!.status : 'অজানা অবস্থা';
  }

  Widget _buildProductCard() {
    final auction = _bid!.auction;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withValues(alpha: 0.1),
            primaryColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: primaryColor.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.inventory_2,
              color: primaryColor,
              size: 36,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auction?.productName ?? 'পণ্য',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: fontColor,
                  ),
                ),
                if (auction?.auctionNo != null) ...[
                  SizedBox(height: 6),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "নিলাম #${auction!.auctionNo}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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

  Widget _buildBidInfo() {
    final items = <_InfoItem>[
      _InfoItem(
        label: "বিড আইডি",
        value: _bid!.id.toString(),
        icon: Icons.tag,
      ),
    ];

    if (_bid!.unitPrice != null && _bid!.unitPrice!.isNotEmpty) {
      items.add(_InfoItem(
        label: "একক মূল্য",
        value:
            "৳${_bid!.unitPrice}${_bid!.unitLabel != null ? ' / ${_bid!.unitLabel}' : ''}",
        icon: Icons.attach_money,
        valueColor: primaryColor,
      ));
    } else {
      items.add(_InfoItem(
        label: "মূল্য",
        value: "৳${_bid!.price}",
        icon: Icons.attach_money,
        valueColor: primaryColor,
      ));
    }

    items.add(_InfoItem(
      label: "পরিমাণ",
      value:
          "${_bid!.quantity}${_bid!.unitLabel != null ? ' ${_bid!.unitLabel}' : ''}",
      icon: Icons.shopping_basket,
    ));

    if (_bid!.total != null && _bid!.total!.isNotEmpty) {
      items.add(_InfoItem(
        label: "মোট মূল্য",
        value: "৳${_bid!.total}",
        icon: Icons.calculate,
        valueColor: primaryColor,
      ));
    }

    if (_bid!.advance != null && _bid!.advance!.isNotEmpty) {
      items.add(_InfoItem(
        label: "অগ্রিম",
        value: "৳${_bid!.advance}",
        icon: Icons.payment,
      ));
    }

    if (_bid!.createdAt.isNotEmpty) {
      items.add(_InfoItem(
        label: "তারিখ",
        value: _bid!.createdAt,
        icon: Icons.calendar_today,
      ));
    }

    if (_bid!.remarks.isNotEmpty) {
      items.add(_InfoItem(
        label: "নির্দেশনা",
        value: _bid!.remarks,
        icon: Icons.note,
      ));
    }

    return _buildInfoCard(
      title: "বিডের তথ্য",
      icon: Icons.gavel,
      items: items,
    );
  }

  Widget _buildAuctionInfo() {
    final auction = _bid!.auction;
    if (auction == null) return SizedBox.shrink();

    final items = <_InfoItem>[];

    if (auction.auctionNo != null && auction.auctionNo!.isNotEmpty) {
      items.add(_InfoItem(
        label: "নিলাম নং",
        value: auction.auctionNo!,
        icon: Icons.numbers,
      ));
    }

    if (auction.quantity.isNotEmpty) {
      items.add(_InfoItem(
        label: "মোট পরিমাণ",
        value: "${auction.quantity} ${auction.unit}",
        icon: Icons.inventory,
      ));
    }

    if (auction.minimumBidPrice.isNotEmpty) {
      items.add(_InfoItem(
        label: "ন্যূনতম বিড মূল্য",
        value:
            "৳${auction.minimumBidPrice}${auction.unit.isNotEmpty ? ' / ${auction.unit}' : ''}",
        icon: Icons.price_check,
      ));
    }

    if (auction.highestBidPrice.isNotEmpty) {
      items.add(_InfoItem(
        label: "সর্বোচ্চ বিড",
        value: "৳${auction.highestBidPrice}",
        icon: Icons.trending_up,
        valueColor: Colors.green,
      ));
    }

    items.add(_InfoItem(
      label: "মোট বিডার",
      value: "${auction.totalBidders}",
      icon: Icons.people,
    ));

    if (auction.startAt != null && auction.startAt!.isNotEmpty) {
      items.add(_InfoItem(
        label: "শুরু",
        value: auction.startAt!,
        icon: Icons.play_arrow,
      ));
    }

    if (auction.deadline.isNotEmpty) {
      items.add(_InfoItem(
        label: "শেষ",
        value: auction.deadline,
        icon: Icons.stop,
      ));
    }

    if (auction.description != null && auction.description!.isNotEmpty) {
      items.add(_InfoItem(
        label: "বিবরণ",
        value: auction.description!,
        icon: Icons.description,
      ));
    }

    if (items.isEmpty) return SizedBox.shrink();

    return _buildInfoCard(
      title: "নিলামের তথ্য",
      icon: Icons.store,
      items: items,
    );
  }

  Widget _buildLocationInfo() {
    final auction = _bid!.auction;
    final items = <_InfoItem>[];

    // Try to get address from bid first, then from auction
    final address = _bid!.address ?? auction?.address ?? '';
    if (address.isNotEmpty) {
      items.add(_InfoItem(
        label: "ঠিকানা",
        value: address,
        icon: Icons.home,
      ));
    }

    // Get location details from auction
    if (auction != null) {
      if (auction.districtName != null && auction.districtName!.isNotEmpty) {
        items.add(_InfoItem(
          label: "জেলা",
          value: auction.districtName!,
          icon: Icons.location_city,
        ));
      }

      if (auction.policeStationName != null &&
          auction.policeStationName!.isNotEmpty) {
        items.add(_InfoItem(
          label: "থানা",
          value: auction.policeStationName!,
          icon: Icons.local_police,
        ));
      }

      if (auction.unionName != null && auction.unionName!.isNotEmpty) {
        items.add(_InfoItem(
          label: "ইউনিয়ন",
          value: auction.unionName!,
          icon: Icons.place,
        ));
      }

      if (auction.location.isNotEmpty && items.isEmpty) {
        items.add(_InfoItem(
          label: "অবস্থান",
          value: auction.location,
          icon: Icons.location_on,
        ));
      }
    }

    if (items.isEmpty) return SizedBox.shrink();

    return _buildInfoCard(
      title: "ঠিকানা",
      icon: Icons.location_on,
      items: items,
    );
  }

  Widget _buildSupplierInfo() {
    final auction = _bid!.auction;
    if (auction == null ||
        auction.customerName == null ||
        auction.customerName!.isEmpty) {
      return SizedBox.shrink();
    }

    return _buildInfoCard(
      title: "সরবরাহকারীর তথ্য",
      icon: Icons.person,
      items: [
        _InfoItem(
          label: "নাম",
          value: auction.customerName!,
          icon: Icons.person_outline,
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<_InfoItem> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: fontColor,
                  ),
                ),
              ],
            ),
          ),
          // Items
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == items.length - 1;

            return Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    item.icon,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          item.value,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: item.valueColor ?? fontColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    // Check status using statusRaw string
    final canEdit = _bid!.statusRaw == '1' || _bid!.statusRaw == 'pending';
    final canCancel = _bid!.statusRaw == '1' ||
        _bid!.statusRaw == 'pending' ||
        _bid!.statusRaw == '2' ||
        _bid!.statusRaw == 'active';

    return Column(
      children: [
        // View Auction Details Button
        Container(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AuctionDetailScreen(auctionId: widget.auctionId),
                ),
              );
            },
            icon: Icon(Icons.store, color: primaryColor),
            label: Text(
              "নিলাম বিস্তারিত দেখুন",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: primaryColor, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(height: 12),
        if (canEdit) ...[
          Container(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () async {
                if (_bid!.auction == null) {
                  Get.snackbar(
                    "ত্রুটি",
                    "নিলামের তথ্য পাওয়া যায়নি",
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }

                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UpdateBidScreen(
                      auctionId: widget.auctionId,
                      bid: _bid!,
                      auction: _bid!.auction!,
                    ),
                  ),
                );

                if (result == true) {
                  _loadBidDetail(); // Reload bid details after update
                }
              },
              icon: Icon(Icons.edit, color: Colors.white),
              label: Text(
                "বিড সম্পাদনা করুন",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SizedBox(height: 12),
        ],
        if (canCancel) ...[
          Container(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                _showCancelDialog();
              },
              icon: Icon(Icons.cancel, color: Colors.red),
              label: Text(
                "বিড বাতিল করুন",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.red, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showCancelDialog() {
    Get.dialog(
      AlertDialog(
        title: Text("বিড বাতিল করুন"),
        content: Text("আপনি কি নিশ্চিত যে আপনি এই বিডটি বাতিল করতে চান?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text("না"),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await _cancelBid();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text("হ্যাঁ, বাতিল করুন"),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelBid() async {
    try {
      await _customerApi.cancelBid(
        auctionId: widget.auctionId,
        bidId: widget.bidId,
      );
      Get.snackbar(
        "সফল",
        "বিড বাতিল করা হয়েছে",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.back(); // Go back to bid list
    } catch (error) {
      Get.snackbar(
        "ত্রুটি",
        "বিড বাতিল করা যায়নি",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _InfoItem {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });
}
