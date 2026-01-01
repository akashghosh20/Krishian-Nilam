import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../AllWidgets/mainDrawer.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/auction_models.dart';
import '../../../Data/models/requisition_models.dart';

class BiddingPageScreen extends StatefulWidget {
  const BiddingPageScreen({
    super.key,
    required this.auctionId,
    this.bid,
  });

  final int auctionId;
  final Bid? bid;

  @override
  State<BiddingPageScreen> createState() => _BiddingPageScreenState();
}

class _BiddingPageScreenState extends State<BiddingPageScreen> {
  final CustomerApi _customerApi = CustomerApi();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  bool _isLoading = true;
  bool _isProcessing = false;
  Auction? _auction;
  RequisitionFormResponse? _bidForm;
  SelectableItem? _selectedDistrict;
  SelectableItem? _selectedPoliceStation;
  SelectableItem? _selectedUnion;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _addressController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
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
      if (!mounted) return;
      setState(() {
        _auction = detail.auction;
        _bidForm = form;
        _selectedDistrict =
            _findSelectable(form.districts, detail.auction.districtId);
        _selectedPoliceStation = _findSelectable(
          form.policeStations,
          detail.auction.policeStationId,
        );
        _selectedUnion =
            _findSelectable(form.unions, detail.auction.unionId);
        if (_addressController.text.isEmpty &&
            detail.auction.address.isNotEmpty) {
          _addressController.text = detail.auction.address;
        }
        if (widget.bid != null) {
          _priceController.text = widget.bid!.price;
          _quantityController.text = widget.bid!.quantity;
          _unitPriceController.text = widget.bid!.unitPrice ?? '';
          _addressController.text = widget.bid!.address ?? widget.bid!.remarks;
          _remarksController.text = widget.bid!.remarks;
          // Load location data from bid if available
          if (widget.bid!.districtId != null && widget.bid!.districtId!.isNotEmpty) {
            _selectedDistrict = _findSelectable(form.districts, widget.bid!.districtId!);
          }
          if (widget.bid!.policeStationId != null && widget.bid!.policeStationId!.isNotEmpty) {
            _selectedPoliceStation = _findSelectable(form.policeStations, widget.bid!.policeStationId!);
          }
          if (widget.bid!.unionId != null && widget.bid!.unionId!.isNotEmpty) {
            _selectedUnion = _findSelectable(form.unions, widget.bid!.unionId!);
          }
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

  SelectableItem? _findSelectable(List<SelectableItem> items, String id) {
    if (id.isEmpty) return null;
    try {
      return items.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  List<SelectableItem> _filterPoliceStations(SelectableItem? district) {
    if (district == null || _bidForm == null) return [];
    return _bidForm!.policeStations.where((police) {
      final districtId = police.metadataValue('district_id');
      return districtId.isEmpty || districtId == district.id;
    }).toList();
  }

  List<SelectableItem> _filterUnions(
      SelectableItem? district, SelectableItem? police) {
    if (_bidForm == null) return [];
    return _bidForm!.unions.where((union) {
      final districtId = union.metadataValue('district_id');
      final policeId = union.metadataValue('police_station_id');
      final matchesDistrict = districtId.isEmpty ||
          district == null ||
          districtId == district.id;
      final matchesPolice =
          policeId.isEmpty || police == null || policeId == police.id;
      return matchesDistrict && matchesPolice;
    }).toList();
  }

  Future<void> _submitBid() async {
    if (_bidForm == null) {
      _showSnack("লোকেশন ডাটা লোড করা যায়নি", isError: true);
      return;
    }

    final price = _priceController.text.trim();
    final quantity = _quantityController.text.trim();
    final unitPrice = _unitPriceController.text.trim();
    final address = _addressController.text.trim();

    if (price.isEmpty ||
        quantity.isEmpty ||
        unitPrice.isEmpty ||
        address.isEmpty ||
        _selectedDistrict == null ||
        _selectedPoliceStation == null ||
        _selectedUnion == null) {
      _showSnack("সব তথ্য সঠিকভাবে প্রদান করুন", isError: true);
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final request = BidSubmitRequest(
        price: price,
        quantity: quantity,
        districtId: _selectedDistrict!.id,
        policeStationId: _selectedPoliceStation!.id,
        unionId: _selectedUnion!.id,
        address: address,
        unitPrice: unitPrice,
        remarks: _remarksController.text.trim().isEmpty
            ? null
            : _remarksController.text.trim(),
      );
      if (widget.bid == null) {
        await _customerApi.createBid(
          auctionId: widget.auctionId,
          request: request,
        );
      } else {
        await _customerApi.updateBid(
          auctionId: widget.auctionId,
          bidId: widget.bid!.id,
          request: request,
        );
      }
      if (!mounted) return;
      _showSnack(widget.bid == null
          ? "বিড সফলভাবে জমা হয়েছে"
          : "বিড আপডেট হয়েছে");
      Get.back(result: true);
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

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: primaryColor),
        const SizedBox(width: 10),
        Text(
          "$label: ",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: fontColor.withOpacity(0.7),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: fontColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: primaryColor),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fontColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: TextStyle(color: fontColor, fontSize: 15),
            decoration: InputDecoration(
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor.withOpacity(0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required List<SelectableItem> items,
    required SelectableItem? value,
    required void Function(SelectableItem?) onChanged,
    IconData? icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: primaryColor),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fontColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<SelectableItem>(
            value: value,
            decoration: InputDecoration(
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor.withOpacity(0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: primaryColor, width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            items: items.map((item) {
              return DropdownMenuItem<SelectableItem>(
                value: item,
                child: Text(
                  item.label,
                  style: TextStyle(color: fontColor, fontSize: 15),
                ),
              );
            }).toList(),
            onChanged: onChanged,
            style: TextStyle(color: fontColor, fontSize: 15),
            dropdownColor: Colors.white,
            icon: Icon(Icons.arrow_drop_down, color: primaryColor),
          ),
        ],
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
                    Image.asset("assets/appbarnotificationicon.png", height: 21),
                    const SizedBox(width: 20),
                    Icon(Icons.shopping_cart, color: Colors.white, size: 21),
                    const SizedBox(width: 20),
                    InkWell(
                      onTap: _openDrawer,
                      child: Image.asset("assets/appbarmenuicon.png", height: 21),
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
              : _auction == null || _bidForm == null
                  ? const Center(child: Text("ডাটা পাওয়া যায়নি"))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Product Card
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: primaryColor.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withOpacity(0.15),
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
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.gavel,
                                            size: 18,
                                            color: primaryColor,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            "বিড- ${_auction!.id}",
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: primaryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _auction!.productName.isEmpty
                                      ? 'N/A'
                                      : _auction!.productName,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: fontColor,
                                  ),
                                ),
                                if (_auction!.location.isNotEmpty ||
                                    _auction!.quantity.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: backgroundColor,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Column(
                                      children: [
                                        if (_auction!.location.isNotEmpty)
                                          _buildInfoRow(
                                            Icons.location_on,
                                            "অরিজিন",
                                            _auction!.location,
                                          ),
                                        if (_auction!.location.isNotEmpty &&
                                            _auction!.quantity.isNotEmpty)
                                          const SizedBox(height: 10),
                                        if (_auction!.quantity.isNotEmpty)
                                          _buildInfoRow(
                                            Icons.inventory_2,
                                            "পরিমাণ",
                                            "${_auction!.quantity} ${_auction!.unit}",
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Bid Information Section
                          Text(
                            "বিড তথ্য",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: fontColor,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Bid Price, Quantity, Unit Price in a row
                          Row(
                            children: [
                              Expanded(
                                child: _buildFormField(
                                  label: "বিড মূল্য",
                                  icon: Icons.monetization_on,
                                  controller: _priceController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildFormField(
                                  label: "পরিমাণ",
                                  icon: Icons.scale,
                                  controller: _quantityController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildFormField(
                            label: "একক মূল্য",
                            icon: Icons.attach_money,
                            controller: _unitPriceController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 24),

                          // Location Information Section
                          Text(
                            "ডেলিভারি তথ্য",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: fontColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDropdownField(
                            label: "জেলা",
                            icon: Icons.location_city,
                            items: _bidForm!.districts,
                            value: _selectedDistrict,
                            onChanged: (value) {
                              setState(() {
                                _selectedDistrict = value;
                                _selectedPoliceStation = null;
                                _selectedUnion = null;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildDropdownField(
                            label: "থানা",
                            icon: Icons.business,
                            items: _filterPoliceStations(_selectedDistrict),
                            value: _selectedPoliceStation,
                            onChanged: (value) {
                              setState(() {
                                _selectedPoliceStation = value;
                                _selectedUnion = null;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildDropdownField(
                            label: "ইউনিয়ন",
                            icon: Icons.apartment,
                            items: _filterUnions(
                                _selectedDistrict, _selectedPoliceStation),
                            value: _selectedUnion,
                            onChanged: (value) {
                              setState(() {
                                _selectedUnion = value;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildFormField(
                            label: "ডেলিভারি ঠিকানা",
                            icon: Icons.home,
                            controller: _addressController,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 24),

                          // Comments Section
                          _buildFormField(
                            label: "মন্তব্য (ঐচ্ছিক)",
                            icon: Icons.comment,
                            controller: _remarksController,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 32),

                          // Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isProcessing
                                      ? null
                                      : () => Get.back(),
                                  icon: const Icon(Icons.arrow_back),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                        color: primaryColor, width: 1.5),
                                    foregroundColor: primaryColor,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  label: const Text(
                                    "ফিরে যান",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton.icon(
                                  onPressed:
                                      _isProcessing ? null : _submitBid,
                                  icon: _isProcessing
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        )
                                      : const Icon(Icons.check_circle),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 2,
                                  ),
                                  label: Text(
                                    widget.bid == null
                                        ? "বিড জমা দিন"
                                        : "আপডেট করুন",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
    );
  }
}

