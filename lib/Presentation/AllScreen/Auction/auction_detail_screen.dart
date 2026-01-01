import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/auction_models.dart';
import '../../../Data/models/requisition_models.dart';
import '../Bid/CreateBidScreen.dart';
import '../Bid/UpdateBidScreen.dart';

class AuctionDetailScreen extends StatefulWidget {
  const AuctionDetailScreen({super.key, required this.auctionId});

  final int auctionId;

  @override
  State<AuctionDetailScreen> createState() => _AuctionDetailScreenState();
}

class _AuctionDetailScreenState extends State<AuctionDetailScreen> {
  final CustomerApi _customerApi = CustomerApi();
  final TextEditingController _bidAddressController = TextEditingController();
  final TextEditingController _bidUnitPriceController = TextEditingController();

  bool _isLoading = true;
  bool _isProcessing = false;
  Auction? _auction;
  List<Bid> _bids = const [];
  RequisitionFormResponse? _bidForm;
  SelectableItem? _selectedBidDistrict;
  SelectableItem? _selectedBidPoliceStation;
  SelectableItem? _selectedBidUnion;
  String? _error;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _bidAddressController.dispose();
    _bidUnitPriceController.dispose();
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

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detailFuture = _customerApi.fetchAuctionDetail(widget.auctionId);
      final formFuture = _customerApi.fetchRequisitionCreateForm();

      final detail = await detailFuture;
      final form = await formFuture;

      // Debug logging
      print('=== AUCTION DETAIL DEBUG ===');
      print('Auction ID: ${widget.auctionId}');
      print('Total Bidders from Auction: ${detail.auction.totalBidders}');
      print('Bids from auction.bids: ${detail.auction.bids.length}');
      print('Highest Bid Price: ${detail.auction.highestBidPrice}');
      if (detail.auction.bids.isNotEmpty) {
        print('First bid ID: ${detail.auction.bids.first.id}');
        print('First bid price: ${detail.auction.bids.first.price}');
        print('First bid unit price: ${detail.auction.bids.first.unitPrice}');
        print('First bid status: ${detail.auction.bids.first.statusRaw}');
      }
      print('===========================');

      if (!mounted) return;
      setState(() {
        _auction = detail.auction;
        _bids = detail.auction.bids; // Use bids from auction detail response
        _bidForm = form;
        _selectedBidDistrict =
            _findSelectable(form.districts, detail.auction.districtId);
        _selectedBidPoliceStation = _findSelectable(
          form.policeStations,
          detail.auction.policeStationId,
        );
        _selectedBidUnion =
            _findSelectable(form.unions, detail.auction.unionId);
        if (_bidAddressController.text.isEmpty &&
            detail.auction.address.isNotEmpty) {
          _bidAddressController.text = detail.auction.address;
        }
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = "ডাটা লোড করা যায়নি, পুনরায় চেষ্টা করুন।";
      });
    }
  }

  Future<void> _refresh() async {
    await _loadData();
  }

  Future<void> _createOrUpdateBid({Bid? bid}) async {
    if (_bidForm == null) {
      _showSnack("লোকেশন ডাটা লোড করা যায়নি", isError: true);
      return;
    }
    final priceController = TextEditingController(text: bid?.price ?? '');
    final quantityController = TextEditingController(text: bid?.quantity ?? '');
    final remarksController = TextEditingController(text: bid?.remarks ?? '');
    final addressController =
        TextEditingController(text: _bidAddressController.text);
    final unitPriceController =
        TextEditingController(text: _bidUnitPriceController.text);
    SelectableItem? selectedDistrict = _selectedBidDistrict;
    SelectableItem? selectedPolice = _selectedBidPoliceStation;
    SelectableItem? selectedUnion = _selectedBidUnion;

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
                    Text(
                      bid == null ? "নতুন বিড করুন" : "বিড আপডেট করুন",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: fontColor,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildFormField(
                      label: "বিড মূল্য",
                      controller: priceController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: "পরিমান",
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
                      label: "ইউনিয়ন",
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
                      label: "ঠিকানা",
                      controller: addressController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      label: "মন্তব্য (ঐচ্ছিক)",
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
                              setState(() {
                                _selectedBidDistrict = selectedDistrict;
                                _selectedBidPoliceStation = selectedPolice;
                                _selectedBidUnion = selectedUnion;
                                _bidAddressController.text = address;
                                _bidUnitPriceController.text = unitPrice;
                              });
                              Navigator.pop(context, true);
                            },
                            child: const Text(
                              "সংরক্ষণ করুন",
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

    setState(() {
      _isProcessing = true;
    });

    try {
      final request = BidSubmitRequest(
        price: priceController.text.trim(),
        quantity: quantityController.text.trim(),
        districtId: _selectedBidDistrict!.id,
        policeStationId: _selectedBidPoliceStation!.id,
        unionId: _selectedBidUnion!.id,
        address: _bidAddressController.text.trim(),
        unitPrice: _bidUnitPriceController.text.trim(),
        remarks: remarksController.text.trim().isEmpty
            ? null
            : remarksController.text.trim(),
      );
      if (bid == null) {
        await _customerApi.createBid(
          auctionId: widget.auctionId,
          request: request,
        );
      } else {
        await _customerApi.updateBid(
          auctionId: widget.auctionId,
          bidId: bid.id,
          request: request,
        );
      }
      if (!mounted) return;
      _showSnack(bid == null ? "বিড সফলভাবে জমা হয়েছে" : "বিড আপডেট হয়েছে");
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      _showSnack("অপারেশন সফল হয়নি, পুনরায় চেষ্টা করুন।", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _cancelBid(Bid bid) async {
    setState(() => _isProcessing = true);
    try {
      await _customerApi.cancelBid(
        auctionId: widget.auctionId,
        bidId: bid.id,
      );
      if (!mounted) return;
      _showSnack("বিড বাতিল হয়েছে");
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      _showSnack("বিড বাতিল করতে ব্যর্থ", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _deleteBid(Bid bid) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("মুছে ফেলতে চান?"),
        content: const Text("এই বিড স্থায়ীভাবে মুছে যাবে।"),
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
            child: const Text("মুছে ফেলুন"),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isProcessing = true);
    try {
      await _customerApi.deleteBid(
        auctionId: widget.auctionId,
        bidId: bid.id,
      );
      if (!mounted) return;
      _showSnack("বিড মুছে ফেলা হয়েছে");
      await _loadData();
    } catch (error) {
      if (!mounted) return;
      _showSnack("বিড মুছতে ব্যর্থ", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("বিডিং ডিটেইল"),
        backgroundColor: appbarColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: _auction == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _isProcessing || _bidForm == null
                  ? null
                  : () async {
                      final result = await Get.to(() => CreateBidScreen(
                            auctionId: widget.auctionId,
                            auction: _auction!,
                          ));
                      if (result == true) {
                        _loadData(); // Reload data after bid creation
                      }
                    },
              icon: const Icon(Icons.add),
              backgroundColor: primaryColor,
              label: const Text("নতুন বিড"),
            ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 64, color: Colors.red.shade300),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                        ),
                        child: const Text("পুনরায় চেষ্টা করুন"),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildAuctionSummary(),
                      const SizedBox(height: 20),
                      _buildBidsSection(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildAuctionSummary() {
    final auction = _auction!;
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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Bid Number
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "বিড- ${auction.id}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: primaryColor,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(auction.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  auction.status,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(auction.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Product Name
          Text(
            "নামঃ ${auction.productName.isEmpty ? 'N/A' : auction.productName}",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: fontColor,
            ),
          ),
          const SizedBox(height: 16),

          // Product Details Grid (only show fields from API)
          _buildDetailGrid(
            items: [
              if (auction.location.isNotEmpty)
                _DetailItem(
                  icon: Icons.location_on_outlined,
                  label: "অরিজিন",
                  value: auction.location,
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Quantity Section (only show fields from API)
          if (auction.quantity.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildInfoRow(
                      "পরিমাণঃ", "${auction.quantity} ${auction.unit}".trim()),
                ],
              ),
            ),
          if (auction.quantity.isNotEmpty) const SizedBox(height: 16),

          // Location Info (only if available)
          if (auction.location.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow("লোকেশনঃ", auction.location),
                ],
              ),
            ),
          if (auction.location.isNotEmpty) const SizedBox(height: 16),
          const SizedBox(height: 16),

          // Timer and Price Section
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
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time, size: 18, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      _formatTimeRemaining(auction.deadline),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPriceInfo(
                        "বেইজ মূল্যঃ",
                        auction.minimumBidPrice.isEmpty
                            ? '-'
                            : "৳ ${auction.minimumBidPrice}/ মণ"),
                    Container(
                        width: 1, height: 40, color: Colors.grey.shade300),
                    _buildPriceInfo("মোট বিডারঃ", "${_bids.length}"),
                    Container(
                        width: 1, height: 40, color: Colors.grey.shade300),
                    _buildPriceInfo("সর্বোচ্চ বিডঃ", _getHighestBidPrice()),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final result = await Get.to(() => CreateBidScreen(
                      auctionId: widget.auctionId,
                      auction: _auction!,
                    ));
                if (result == true) {
                  _loadData(); // Reload data after bid creation
                }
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
                "বিড করুন",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailGrid({required List<_DetailItem> items}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 16, color: primaryColor),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: fontColor.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      item.value,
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
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: fontColor.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: fontColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceInfo(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: fontColor.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: fontColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    if (status.contains('চলমান')) return Colors.green;
    if (status.contains('শেষ')) return Colors.blue;
    if (status.contains('অপেক্ষমান')) return Colors.orange;
    return Colors.grey;
  }

  String _formatTimeRemaining(String deadline) {
    if (deadline.isEmpty) return "০০:০০:০০ বাকি";
    // Placeholder - implement actual time calculation
    return "১২:৩৫:০০ বাকি";
  }

  String _getHighestBidPrice() {
    if (_bids.isEmpty) return '-';

    try {
      final highestBid = _bids.reduce((current, next) {
        final currentPrice =
            double.tryParse(current.unitPrice ?? current.price) ?? 0;
        final nextPrice = double.tryParse(next.unitPrice ?? next.price) ?? 0;
        return currentPrice > nextPrice ? current : next;
      });

      final price = highestBid.unitPrice ?? highestBid.price;
      return price.isNotEmpty ? "৳ $price" : '-';
    } catch (e) {
      return '-';
    }
  }

  Widget _buildBidsSection() {
    // Debug logging
    print('=== BIDS SECTION DEBUG ===');
    print('Total bids: ${_bids.length}');
    for (var bid in _bids) {
      print(
          'Bid ${bid.id}: status="${bid.statusRaw}", price=${bid.price}, unitPrice=${bid.unitPrice}');
    }

    // Show all bids for now (we'll add filtering back once we confirm it works)
    final activeBids = _bids;

    print('Active bids to display: ${activeBids.length}');
    print('========================');

    // Find the highest bid
    Bid? highestBid;
    if (activeBids.isNotEmpty) {
      highestBid = activeBids.reduce((current, next) {
        final currentPrice =
            double.tryParse(current.unitPrice ?? current.price) ?? 0;
        final nextPrice = double.tryParse(next.unitPrice ?? next.price) ?? 0;
        return currentPrice > nextPrice ? current : next;
      });
    }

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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "বিড তালিকা",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: fontColor,
                ),
              ),
              if (_isProcessing)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (activeBids.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.gavel_outlined,
                        size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      "এই নিলামে এখনও কোন বিড নেই",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...activeBids.map((bid) =>
                _buildBidTile(bid, isHighest: bid.id == highestBid?.id)),
        ],
      ),
    );
  }

  Widget _buildBidTile(Bid bid, {bool isHighest = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHighest ? primaryColor.withOpacity(0.05) : backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighest ? primaryColor : primaryColor.withOpacity(0.2),
          width: isHighest ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Highest Bid Badge
          if (isHighest)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.emoji_events, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    "সর্বোচ্চ বিড",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "বিড মূল্য: ৳ ${bid.unitPrice ?? bid.price}",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isHighest ? primaryColor : fontColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "পরিমান: ${bid.quantity} ${bid.unitLabel ?? ''}",
                      style: TextStyle(
                        fontSize: 13,
                        color: fontColor.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: fontColor),
                onSelected: (value) async {
                  switch (value) {
                    case 'edit':
                      final result = await Get.to(() => UpdateBidScreen(
                            auctionId: widget.auctionId,
                            bid: bid,
                            auction: _auction!,
                          ));
                      if (result == true) {
                        _loadData(); // Reload data after bid update
                      }
                      break;
                    case 'cancel':
                      _cancelBid(bid);
                      break;
                    case 'delete':
                      _deleteBid(bid);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 8),
                        Text('এডিট'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'cancel',
                    child: Row(
                      children: [
                        Icon(Icons.cancel_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('বাতিল করুন'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        SizedBox(width: 8),
                        Text('ডিলিট করুন', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (bid.remarks.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              bid.remarks,
              style: TextStyle(
                fontSize: 12,
                color: fontColor.withOpacity(0.6),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(bid.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "অবস্থা: ${bid.status}",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(bid.status),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                "সময়: ${bid.createdAt}",
                style: TextStyle(
                  fontSize: 11,
                  color: fontColor.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ],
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

class _DetailItem {
  final IconData icon;
  final String label;
  final String value;

  _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}
