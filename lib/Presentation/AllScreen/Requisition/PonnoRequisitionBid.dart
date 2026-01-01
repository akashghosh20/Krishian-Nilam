import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/requisition_models.dart';

class PonnoRequisitionBid extends StatefulWidget {
  PonnoRequisitionBid({super.key, Requisition? requisition})
      : requisition = requisition ?? Requisition.empty();

  final Requisition requisition;

  bool get isEdit => requisition.id != 0;

  @override
  State<PonnoRequisitionBid> createState() => _PonnoRequisitionBidState();
}

class _PonnoRequisitionBidState extends State<PonnoRequisitionBid> {
  final CustomerApi _customerApi = CustomerApi();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _minQuantityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _startAtController = TextEditingController();
  final TextEditingController _expiryAtController = TextEditingController();

  RequisitionFormResponse? _form;

  SelectableItem? _selectedProduct;
  SelectableItem? _selectedUnit;
  SelectableItem? _selectedDistrict;
  SelectableItem? _selectedPoliceStation;
  SelectableItem? _selectedUnion;
  DateTime? _selectedStartAt;
  DateTime? _selectedExpiryAt;

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _minQuantityController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _startAtController.dispose();
    _expiryAtController.dispose();
    super.dispose();
  }

  Future<void> _loadFormData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final form = widget.isEdit
          ? await _customerApi.fetchRequisitionEditForm(widget.requisition.id)
          : await _customerApi.fetchRequisitionCreateForm();
      if (!mounted) return;
      setState(() {
        _form = form;
        _quantityController.text = widget.requisition.quantity;
        _minQuantityController.text = widget.requisition.minimumQuantity;
        _descriptionController.text = '';
        _addressController.text = '';
        final now = DateTime.now();
        final startDate = now;
        final expiryDate = now.add(const Duration(days: 7));
        _selectedStartAt = startDate;
        _selectedExpiryAt = expiryDate;
        _startAtController.text = _formatDateTime(startDate);
        _expiryAtController.text = _formatDateTime(expiryDate);
        _selectedProduct = _findItem(
          form.products,
          widget.requisition.productId,
        );
        _selectedUnit = _findItem(form.units, widget.requisition.unitId);
        _selectedDistrict =
            _findItem(form.districts, widget.requisition.districtId);
        _selectedPoliceStation =
            _findItem(form.policeStations, widget.requisition.policeStationId);
        _selectedUnion = _findItem(form.unions, widget.requisition.unionId);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = "ফর্ম ডাটা লোড করা যায়নি";
        _isLoading = false;
      });
    }
  }

  SelectableItem? _findItem(List<SelectableItem> list, String id) {
    if (id.isEmpty) return null;
    for (final item in list) {
      if (item.id == id) return item;
    }
    return null;
  }

  String _formatDateTime(DateTime dateTime) {
    // Format: d/m/Y h:i A (e.g., "25/12/2024 10:30 AM")
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();
    final hour12 = dateTime.hour > 12
        ? dateTime.hour - 12
        : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final hour = hour12.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$day/$month/$year $hour:$minute $period';
  }

  Future<void> _pickStartAt() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedStartAt ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedStartAt ?? DateTime.now()),
      );
      if (pickedTime != null) {
        final picked = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        setState(() {
          _selectedStartAt = picked;
          _startAtController.text = _formatDateTime(picked);
        });
      }
    }
  }

  Future<void> _pickExpiryAt() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryAt ??
          (_selectedStartAt ?? DateTime.now()).add(const Duration(days: 7)),
      firstDate: _selectedStartAt ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(
          _selectedExpiryAt ??
              (_selectedStartAt ?? DateTime.now()).add(const Duration(days: 7)),
        ),
      );
      if (pickedTime != null) {
        final picked = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        setState(() {
          _selectedExpiryAt = picked;
          _expiryAtController.text = _formatDateTime(picked);
        });
      }
    }
  }

  Future<void> _submit() async {
    if (_selectedProduct == null ||
        _selectedUnit == null ||
        _selectedDistrict == null ||
        _quantityController.text.trim().isEmpty ||
        _minQuantityController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty ||
        _startAtController.text.trim().isEmpty ||
        _expiryAtController.text.trim().isEmpty) {
      _showSnack("সব প্রয়োজনীয় ফিল্ড পূরণ করুন", isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    final request = RequisitionSubmitRequest(
      productId: _selectedProduct!.id,
      quantity: _quantityController.text.trim(),
      minimumQuantity: _minQuantityController.text.trim(),
      unitId: _selectedUnit!.id,
      districtId: _selectedDistrict!.id,
      description: _descriptionController.text.trim(),
      address: _addressController.text.trim(),
      startAt: _startAtController.text.trim(),
      expiryAt: _expiryAtController.text.trim(),
      policeStationId: _selectedPoliceStation?.id,
      unionId: _selectedUnion?.id,
    );

    try {
      if (widget.isEdit) {
        await _customerApi.updateRequisition(
          id: widget.requisition.id,
          request: request,
        );
        _showSnack("রিকুইজিশন আপডেট হয়েছে");
      } else {
        await _customerApi.createRequisition(request: request);
        _showSnack("রিকুইজিশন তৈরি হয়েছে");
      }
      if (!mounted) return;
      Get.back(result: true);
    } catch (error) {
      if (!mounted) return;
      _showSnack("অপারেশন ব্যর্থ হয়েছে", isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? "রিকুইজিশন এডিট" : "নতুন রিকুইজিশন"),
        backgroundColor: appbarColor,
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
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      _buildDropdown(
                        label: "পণ্য নির্বাচন করুন",
                        items: _form!.products,
                        selected: _selectedProduct,
                        onChanged: (value) {
                          setState(() {
                            _selectedProduct = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        label: "পরিমান একক",
                        items: _form!.units,
                        selected: _selectedUnit,
                        onChanged: (value) {
                          setState(() {
                            _selectedUnit = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        label: "পরিমান",
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        label: "ন্যূনতম পরিমান",
                        controller: _minQuantityController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        label: "ডেলিভারি জেলা",
                        items: _form!.districts,
                        selected: _selectedDistrict,
                        onChanged: (value) {
                          setState(() {
                            _selectedDistrict = value;
                            _selectedPoliceStation = null;
                            _selectedUnion = null;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        label: "থানা (ঐচ্ছিক)",
                        items: _filterPoliceStations(),
                        selected: _selectedPoliceStation,
                        onChanged: (value) {
                          setState(() {
                            _selectedPoliceStation = value;
                            _selectedUnion = null;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        label: "ইউনিয়ন (ঐচ্ছিক)",
                        items: _filterUnions(),
                        selected: _selectedUnion,
                        onChanged: (value) {
                          setState(() {
                            _selectedUnion = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        label: "বিবরণ",
                        controller: _descriptionController,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        label: "ঠিকানা",
                        controller: _addressController,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      _buildDateField(
                        label: "শুরু তারিখ",
                        controller: _startAtController,
                        onTap: _pickStartAt,
                      ),
                      const SizedBox(height: 12),
                      _buildDateField(
                        label: "শেষ তারিখ",
                        controller: _expiryAtController,
                        onTap: _pickExpiryAt,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(widget.isEdit
                                  ? "আপডেট করুন"
                                  : "সংরক্ষণ করুন"),
                                    ),
                                  ),
                                ],
                              ),
                            ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<SelectableItem> items,
    required SelectableItem? selected,
    required ValueChanged<SelectableItem?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Colors.black54)),
        const SizedBox(height: 4),
        DropdownButtonFormField<SelectableItem>(
          value: selected,
          items: items
              .map((item) => DropdownMenuItem(
                    value: item,
                    child: Text(item.label),
                  ))
              .toList(),
          onChanged: onChanged,
                                    decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                ),
                              ),
                            ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Colors.black54)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Colors.black54)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          decoration: InputDecoration(
            suffixIcon: const Icon(Icons.access_time),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
              ],
    );
  }

  List<SelectableItem> _filterPoliceStations() {
    if (_selectedDistrict == null) {
      return _form!.policeStations;
    }
    return _form!.policeStations.where((station) {
      final districtId = station.metadataValue('district_id');
      if (districtId.isEmpty) return true;
      return districtId == _selectedDistrict!.id;
    }).toList();
  }

  List<SelectableItem> _filterUnions() {
    if (_selectedDistrict == null) {
      return _form!.unions;
    }
    return _form!.unions.where((union) {
      final districtId = union.metadataValue('district_id');
      final policeId = union.metadataValue('police_station_id');
      final matchesDistrict =
          districtId.isEmpty || districtId == _selectedDistrict!.id;
      final matchesPolice = _selectedPoliceStation == null ||
          policeId.isEmpty ||
          policeId == _selectedPoliceStation!.id;
      return matchesDistrict && matchesPolice;
    }).toList();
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
