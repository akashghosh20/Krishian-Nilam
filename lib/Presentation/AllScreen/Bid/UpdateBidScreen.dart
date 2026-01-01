import 'package:flutter/material.dart';

import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/auction_models.dart';
import '../../../Data/models/requisition_models.dart';

class UpdateBidScreen extends StatefulWidget {
  final int auctionId;
  final Bid bid;
  final Auction auction;

  const UpdateBidScreen({
    Key? key,
    required this.auctionId,
    required this.bid,
    required this.auction,
  }) : super(key: key);

  @override
  State<UpdateBidScreen> createState() => _UpdateBidScreenState();
}

class _UpdateBidScreenState extends State<UpdateBidScreen> {
  final CustomerApi _customerApi = CustomerApi();
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late final TextEditingController _quantityController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _totalPriceController;
  late final TextEditingController _advanceController;
  late final TextEditingController _addressController;
  late final TextEditingController _remarksController;

  // Form data
  RequisitionFormResponse? _formData;
  SelectableItem? _selectedDistrict;
  SelectableItem? _selectedPoliceStation;
  SelectableItem? _selectedUnion;

  bool _isLoading = true;
  bool _isSubmitting = false;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with existing bid data
    _quantityController = TextEditingController(text: widget.bid.quantity);
    _unitPriceController =
        TextEditingController(text: widget.bid.unitPrice ?? widget.bid.price);
    _totalPriceController = TextEditingController(text: widget.bid.price);
    _advanceController = TextEditingController();
    _addressController = TextEditingController(text: widget.bid.address);
    _remarksController = TextEditingController(text: widget.bid.remarks);

    _loadFormData();
  }

  Future<void> _loadFormData() async {
    setState(() => _isLoading = true);
    try {
      final form = await _customerApi.fetchRequisitionCreateForm();
      if (!mounted) return;

      setState(() {
        _formData = form;
        _selectedDistrict =
            _findSelectable(form.districts, widget.bid.districtId);
        _selectedPoliceStation =
            _findSelectable(form.policeStations, widget.bid.policeStationId);
        _selectedUnion = _findSelectable(form.unions, widget.bid.unionId);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ফর্ম লোড করা যায়নি'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  SelectableItem? _findSelectable(List<SelectableItem> items, String? id) {
    if (id == null || id.isEmpty) return null;
    try {
      return items.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  void _calculateTotal() {
    final quantity = double.tryParse(_quantityController.text) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    final total = quantity * unitPrice;
    _totalPriceController.text = total.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    _totalPriceController.dispose();
    _advanceController.dispose();
    _addressController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        margin: EdgeInsets.only(top: 40),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            // Modal Header with close button
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'বিড মূল্য আপডেট করুন',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: fontColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: Colors.grey.shade700),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      shape: CircleBorder(),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: primaryColor))
                  : Column(
                      children: [
                        _buildStepper(),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: _buildCurrentStepContent(),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            // Navigation Buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepper() {
    final steps = ['নিলাম তথ্য', 'বিড তথ্য', 'ঠিকানা', 'নিশ্চিতকরণ'];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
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
          Row(
            children: List.generate(steps.length, (index) {
              final isActive = index <= _currentStep;
              final isLast = index == steps.length - 1;

              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? primaryColor : Colors.grey.shade300,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: index < _currentStep
                              ? primaryColor
                              : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          SizedBox(height: 8),
          Row(
            children: List.generate(steps.length, (index) {
              final isActive = index <= _currentStep;
              return Expanded(
                child: Text(
                  steps[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                    color: isActive ? primaryColor : Colors.grey.shade600,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildAuctionInfoStep();
      case 1:
        return _buildBidInfoStep();
      case 2:
        return _buildAddressStep();
      case 3:
        return _buildConfirmationStep();
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildAuctionInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('নিলামের বিস্তারিত'),
        SizedBox(height: 16),
        _buildInfoCard([
          _InfoRow(
              'নিলাম নং', widget.auction.auctionNo ?? 'N/A', Icons.numbers),
          _InfoRow('পণ্য', widget.auction.productName, Icons.inventory_2),
          _InfoRow(
              'পরিমাণ',
              '${widget.auction.quantity} ${widget.auction.unit}',
              Icons.shopping_basket),
          _InfoRow(
              'ন্যূনতম বিড মূল্য',
              '৳${widget.auction.minimumBidPrice}/${widget.auction.unit}',
              Icons.price_check),
          _InfoRow('সর্বোচ্চ বিড', '৳${widget.auction.highestBidPrice}',
              Icons.trending_up),
          _InfoRow('মোট বিডার', '${widget.auction.totalBidders}', Icons.people),
          _InfoRow('শেষ সময়', widget.auction.deadline, Icons.access_time),
        ]),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.orange),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'আপনি বিড #${widget.bid.id} আপডেট করছেন',
                  style: TextStyle(
                      fontSize: 14,
                      color: fontColor,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBidInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('বিডের তথ্য'),
        SizedBox(height: 16),
        _buildTextField(
          controller: _quantityController,
          label: 'পরিমাণ (${widget.auction.unit})',
          hint: 'পরিমাণ লিখুন',
          keyboardType: TextInputType.number,
          icon: Icons.shopping_basket,
          validator: (value) {
            if (value == null || value.isEmpty) return 'পরিমাণ প্রয়োজন';
            final qty = double.tryParse(value);
            if (qty == null || qty <= 0) return 'সঠিক পরিমাণ লিখুন';
            return null;
          },
          onChanged: (_) => _calculateTotal(),
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _unitPriceController,
          label: 'একক মূল্য (৳/${widget.auction.unit})',
          hint: 'একক মূল্য লিখুন',
          keyboardType: TextInputType.number,
          icon: Icons.attach_money,
          validator: (value) {
            if (value == null || value.isEmpty) return 'একক মূল্য প্রয়োজন';
            final price = double.tryParse(value);
            if (price == null || price <= 0) return 'সঠিক মূল্য লিখুন';
            final minPrice =
                double.tryParse(widget.auction.minimumBidPrice) ?? 0;
            if (price < minPrice) return 'ন্যূনতম মূল্য ৳$minPrice';
            return null;
          },
          onChanged: (_) => _calculateTotal(),
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _totalPriceController,
          label: 'মোট মূল্য (৳)',
          hint: 'স্বয়ংক্রিয়ভাবে গণনা করা হবে',
          keyboardType: TextInputType.number,
          icon: Icons.calculate,
          readOnly: true,
          enabled: false,
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _advanceController,
          label: 'অগ্রিম (৳) - ঐচ্ছিক',
          hint: 'অগ্রিম পরিমাণ লিখুন',
          keyboardType: TextInputType.number,
          icon: Icons.payment,
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _remarksController,
          label: 'মন্তব্য - ঐচ্ছিক',
          hint: 'কোন মন্তব্য থাকলে লিখুন',
          icon: Icons.note,
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildAddressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('ঠিকানার তথ্য'),
        SizedBox(height: 16),
        _buildDropdown(
          label: 'জেলা',
          value: _selectedDistrict,
          items: _formData?.districts ?? [],
          onChanged: (value) {
            setState(() {
              _selectedDistrict = value;
              _selectedPoliceStation = null;
              _selectedUnion = null;
            });
          },
          icon: Icons.location_city,
        ),
        SizedBox(height: 16),
        _buildDropdown(
          label: 'থানা',
          value: _selectedPoliceStation,
          items: _formData?.policeStations ?? [],
          onChanged: (value) {
            setState(() {
              _selectedPoliceStation = value;
              _selectedUnion = null;
            });
          },
          icon: Icons.local_police,
        ),
        SizedBox(height: 16),
        _buildDropdown(
          label: 'ইউনিয়ন',
          value: _selectedUnion,
          items: _formData?.unions ?? [],
          onChanged: (value) => setState(() => _selectedUnion = value),
          icon: Icons.place,
        ),
        SizedBox(height: 16),
        _buildTextField(
          controller: _addressController,
          label: 'বিস্তারিত ঠিকানা',
          hint: 'সম্পূর্ণ ঠিকানা লিখুন',
          icon: Icons.home,
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) return 'ঠিকানা প্রয়োজন';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildConfirmationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('বিড আপডেট নিশ্চিতকরণ'),
        SizedBox(height: 16),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: primaryColor),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'অনুগ্রহ করে আপনার আপডেট করা বিডের তথ্য যাচাই করুন',
                  style: TextStyle(fontSize: 14, color: fontColor),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        _buildSectionTitle('নিলাম'),
        SizedBox(height: 8),
        _buildInfoCard([
          _InfoRow('পণ্য', widget.auction.productName, Icons.inventory_2),
          _InfoRow(
              'নিলাম নং', widget.auction.auctionNo ?? 'N/A', Icons.numbers),
        ]),
        SizedBox(height: 16),
        _buildSectionTitle('বিডের তথ্য'),
        SizedBox(height: 8),
        _buildInfoCard([
          _InfoRow(
              'পরিমাণ',
              '${_quantityController.text} ${widget.auction.unit}',
              Icons.shopping_basket),
          _InfoRow(
              'একক মূল্য',
              '৳${_unitPriceController.text}/${widget.auction.unit}',
              Icons.attach_money),
          _InfoRow(
              'মোট মূল্য', '৳${_totalPriceController.text}', Icons.calculate),
          if (_advanceController.text.isNotEmpty)
            _InfoRow('অগ্রিম', '৳${_advanceController.text}', Icons.payment),
          if (_remarksController.text.isNotEmpty)
            _InfoRow('মন্তব্য', _remarksController.text, Icons.note),
        ]),
        SizedBox(height: 16),
        _buildSectionTitle('ঠিকানা'),
        SizedBox(height: 8),
        _buildInfoCard([
          if (_selectedDistrict != null)
            _InfoRow('জেলা', _selectedDistrict!.label, Icons.location_city),
          if (_selectedPoliceStation != null)
            _InfoRow('থানা', _selectedPoliceStation!.label, Icons.local_police),
          if (_selectedUnion != null)
            _InfoRow('ইউনিয়ন', _selectedUnion!.label, Icons.place),
          _InfoRow('ঠিকানা', _addressController.text, Icons.home),
        ]),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: primaryColor, width: 2),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(
                  'পূর্ববর্তী',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primaryColor),
                ),
              ),
            ),
          if (_currentStep > 0) SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: _isSubmitting
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      _currentStep == 3 ? 'বিড আপডেট করুন' : 'পরবর্তী',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleNext() {
    if (_currentStep < 3) {
      if (_formKey.currentState!.validate()) {
        setState(() => _currentStep++);
      }
    } else {
      _submitBid();
    }
  }

  Future<void> _submitBid() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final request = BidSubmitRequest(
        price: _totalPriceController.text,
        unitPrice: _unitPriceController.text,
        quantity: _quantityController.text,
        districtId: _selectedDistrict?.id ?? '',
        policeStationId: _selectedPoliceStation?.id ?? '',
        unionId: _selectedUnion?.id ?? '',
        address: _addressController.text,
        remarks:
            _remarksController.text.isEmpty ? null : _remarksController.text,
      );

      await _customerApi.updateBid(
        auctionId: widget.auctionId,
        bidId: widget.bid.id,
        request: request,
      );

      if (!mounted) return;

      Navigator.pop(context, true); // Go back with success result

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('বিড সফলভাবে আপডেট হয়েছে'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('বিড আপডেট করতে ব্যর্থ হয়েছে'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  // Helper Widgets
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: fontColor),
    );
  }

  Widget _buildInfoCard(List<_InfoRow> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;
          final isLast = index == rows.length - 1;

          return Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Icon(row.icon, size: 18, color: Colors.grey.shade600),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.label,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 4),
                      Text(
                        row.value,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: fontColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    int maxLines = 1,
    bool readOnly = false,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600, color: fontColor),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          maxLines: maxLines,
          readOnly: readOnly,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: primaryColor),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.red),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required SelectableItem? value,
    required List<SelectableItem> items,
    required void Function(SelectableItem?) onChanged,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600, color: fontColor),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonFormField<SelectableItem>(
            value: value,
            items: items.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item.label),
              );
            }).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: primaryColor),
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            hint: Text('নির্বাচন করুন'),
            isExpanded: true,
          ),
        ),
      ],
    );
  }
}

class _InfoRow {
  final String label;
  final String value;
  final IconData icon;

  _InfoRow(this.label, this.value, this.icon);
}
