import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../AllWidgets/PersistentBottomNavBar.dart';
import '../../../Core/api_exception.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/order_models.dart';
import '../../../Data/models/requisition_models.dart';

class OrderCreateScreen extends StatefulWidget {
  @override
  State<OrderCreateScreen> createState() => _OrderCreateScreenState();
}

class _OrderCreateScreenState extends State<OrderCreateScreen> {
  final CustomerApi _customerApi = CustomerApi();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _deliveryDateController = TextEditingController();

  OrderFormResponse? _form;
  List<SelectableItem> _products = [];
  List<SelectableItem> _units = [];
  SelectableItem? _selectedProduct;
  SelectableItem? _selectedUnit;
  SelectableItem? _selectedDistrict;
  SelectableItem? _selectedPoliceStation;
  SelectableItem? _selectedUnion;
  DateTime? _selectedDeliveryDate;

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
    _addressController.dispose();
    _descriptionController.dispose();
    _deliveryDateController.dispose();
    super.dispose();
  }

  Future<void> _loadFormData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Load form data (districts, police_stations, unions)
      final form = await _customerApi.fetchOrderCreateForm();

      // Load products separately
      final productsResponse = await _customerApi.fetchProducts();

      if (!mounted) return;

      // Convert products to SelectableItem list
      final productsList = productsResponse.products
          .map((product) => SelectableItem(
                id: product.id,
                label: product.name,
                metadata: {
                  'id': product.id,
                  'name': product.name,
                  'unit': product.unit,
                  'unit_label': product.unitLabel,
                },
              ))
          .toList();

      // Extract unique units from products and form metadata
      final unitsMap = <String, String>{};
      for (final product in productsResponse.products) {
        if (product.unit.isNotEmpty && product.unitLabel.isNotEmpty) {
          unitsMap[product.unit] = product.unitLabel;
        }
      }
      for (final unit in form.units) {
        if (unit.id.isNotEmpty && unit.label.isNotEmpty) {
          unitsMap.putIfAbsent(unit.id, () => unit.label);
        }
      }

      final unitsList = unitsMap.entries
          .map((entry) => SelectableItem(
                id: entry.key,
                label: entry.value,
              ))
          .toList();

      setState(() {
        _form = form;
        _products = productsList;
        _units = unitsList.isNotEmpty ? unitsList : form.units;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = "ফর্ম ডাটা লোড করা যায়নি";
        _isLoading = false;
      });
      print('Error loading form data: $error');
    }
  }

  Future<void> _selectDeliveryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDeliveryDate = picked;
        _deliveryDateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _submitOrder() async {
    print('_submitOrder called'); // Debug

    // Validate form first
    if (!_formKey.currentState!.validate()) {
      print('Form validation failed'); // Debug
      _showSnack("সব প্রয়োজনীয় ফিল্ড সঠিকভাবে পূরণ করুন", isError: true);
      return;
    }

    // Check required fields
    if (_selectedProduct == null) {
      _showSnack("পণ্য নির্বাচন করুন", isError: true);
      return;
    }
    if (_selectedUnit == null) {
      _showSnack("ইউনিট নির্বাচন করুন", isError: true);
      return;
    }
    if (_selectedDistrict == null) {
      _showSnack("জেলা নির্বাচন করুন", isError: true);
      return;
    }
    if (_selectedUnion == null) {
      _showSnack("ইউনিয়ন নির্বাচন করুন", isError: true);
      return;
    }
    if (_selectedPoliceStation == null) {
      _showSnack("থানা নির্বাচন করুন", isError: true);
      return;
    }

    print('Starting order submission...'); // Debug
    setState(() => _isSubmitting = true);

    try {
      // Format delivery date to YYYY-MM-DD if provided
      String? formattedDeliveryDate;
      if (_deliveryDateController.text.trim().isNotEmpty &&
          _selectedDeliveryDate != null) {
        formattedDeliveryDate =
            DateFormat('yyyy-MM-dd').format(_selectedDeliveryDate!);
      }

      // Convert single product to products array format (API requires products array)
      final productsList = [
        {
          'product_id': _selectedProduct!.id,
          'quantity': _quantityController.text.trim(),
          'unit': _selectedUnit!.id,
          'discount': '0.01',
        }
      ];

      final request = OrderSubmitRequest(
        districtId: _selectedDistrict!.id,
        address: _addressController.text.trim(),
        paymentMethod: '1', // Default to cash on delivery
        unionId: _selectedUnion!.id,
        policeStationId: _selectedPoliceStation!.id,
        products: productsList,
        discount: '0.01', // Minimum discount required by API
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        deliveryDate: formattedDeliveryDate,
      );

      print('Request payload: ${request.toJson()}'); // Debug
      print('Calling API...'); // Debug

      await _customerApi.createOrder(request: request);

      print('API call successful'); // Debug

      if (!mounted) return;
      _showSnack("অর্ডার তৈরি হয়েছে");
      Get.back(result: true);
    } catch (error) {
      print('API call error: $error'); // Debug
      if (!mounted) return;
      final errorMessage = _extractError(error);
      _showSnack(errorMessage, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _extractError(Object error) {
    if (error is ApiException) {
      // Show validation errors from errors array if available
      if (error.errors != null) {
        if (error.errors is List) {
          final errorsList = error.errors as List;
          if (errorsList.isNotEmpty) {
            return errorsList.first.toString();
          }
        } else if (error.errors is Map) {
          final errorsMap = error.errors as Map;
          if (errorsMap.isNotEmpty) {
            // Get first error value
            final firstError = errorsMap.values.first;
            if (firstError is List && firstError.isNotEmpty) {
              return firstError.first.toString();
            } else if (firstError is String) {
              return firstError;
            }
          }
        }
      }
      return error.message.isNotEmpty
          ? error.message
          : "অর্ডার তৈরি করতে ব্যর্থ";
    }
    if (error is StateError) {
      return "API URL কনফিগার করা হয়নি। অনুগ্রহ করে ডেভেলপারের সাথে যোগাযোগ করুন।";
    }
    return error.toString().contains('CUSTOMER_BASE_URL')
        ? "API URL কনফিগার করা হয়নি। অনুগ্রহ করে ডেভেলপারের সাথে যোগাযোগ করুন।"
        : "অর্ডার তৈরি করতে ব্যর্থ। অনুগ্রহ করে পুনরায় চেষ্টা করুন।";
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: Duration(seconds: isError ? 4 : 2),
      ),
    );
  }

  List<SelectableItem> get _filteredPoliceStations {
    if (_form == null) return const [];
    if (_selectedDistrict == null) {
      return _form!.policeStations;
    }
    return _form!.policeStations.where((station) {
      final districtId = station.metadataValue('district_id');
      if (districtId.isEmpty) return true;
      return districtId == _selectedDistrict!.id;
    }).toList();
  }

  List<SelectableItem> get _filteredUnions {
    if (_form == null) return const [];
    return _form!.unions.where((union) {
      final districtId = union.metadataValue('district_id');
      final policeId = union.metadataValue('police_station_id');
      final matchesDistrict = districtId.isEmpty ||
          _selectedDistrict == null ||
          districtId == _selectedDistrict!.id;
      final matchesPolice = policeId.isEmpty ||
          _selectedPoliceStation == null ||
          policeId == _selectedPoliceStation!.id;
      return matchesDistrict && matchesPolice;
    }).toList();
  }

  // Auto-select unit when product is selected
  void _onProductSelected(SelectableItem? product) {
    setState(() {
      _selectedProduct = product;
      if (product != null) {
        final productUnit = product.metadataValue('unit');
        final productUnitLabel = product.metadataValue('unit_label');
        if (productUnit.isNotEmpty && productUnitLabel.isNotEmpty) {
          // Find matching unit or create new one
          _selectedUnit = _units.firstWhere(
            (unit) => unit.id == productUnit,
            orElse: () {
              // Add unit to list if not exists
              final newUnit = SelectableItem(
                id: productUnit,
                label: productUnitLabel,
              );
              if (!_units.any((u) => u.id == productUnit)) {
                _units = [..._units, newUnit];
              }
              return newUnit;
            },
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appbarColor,
        title: const Text(
          "নতুন অর্ডার",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadFormData,
                        child: const Text("পুনরায় চেষ্টা করুন"),
                      ),
                    ],
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    children: [
                      // Product Selection
                      _buildDropdown(
                        label: "পণ্য *",
                        value: _selectedProduct,
                        items: _products,
                        onChanged: _onProductSelected,
                        icon: Icons.shopping_bag,
                      ),
                      const SizedBox(height: 16),

                      // Quantity
                      TextFormField(
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: "পরিমাণ *",
                          prefixIcon: const Icon(Icons.scale),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "পরিমাণ প্রয়োজন";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Unit Selection
                      _buildDropdown(
                        label: "ইউনিট *",
                        value: _selectedUnit,
                        items: _units,
                        onChanged: (value) =>
                            setState(() => _selectedUnit = value),
                        icon: Icons.straighten,
                      ),
                      const SizedBox(height: 16),

                      // District Selection
                      if (_form != null)
                        _buildDropdown(
                          label: "জেলা *",
                          value: _selectedDistrict,
                          items: _form!.districts,
                          onChanged: (value) {
                            setState(() {
                              _selectedDistrict = value;
                              _selectedPoliceStation = null;
                              _selectedUnion = null;
                            });
                          },
                          icon: Icons.location_city,
                        ),
                      if (_form != null) const SizedBox(height: 16),

                      // Police Station Selection
                      if (_form != null)
                        _buildDropdown(
                          label: "থানা",
                          value: _selectedPoliceStation,
                          items: _filteredPoliceStations,
                          onChanged: (value) {
                            setState(() {
                              _selectedPoliceStation = value;
                              _selectedUnion = null;
                            });
                          },
                          icon: Icons.business,
                        ),
                      if (_form != null) const SizedBox(height: 16),

                      // Union Selection
                      if (_form != null)
                        _buildDropdown(
                          label: "ইউনিয়ন",
                          value: _selectedUnion,
                          items: _filteredUnions,
                          onChanged: (value) =>
                              setState(() => _selectedUnion = value),
                          icon: Icons.apartment,
                        ),
                      if (_form != null) const SizedBox(height: 16),
                      const SizedBox(height: 16),

                      // Address
                      TextFormField(
                        controller: _addressController,
                        decoration: InputDecoration(
                          labelText: "ঠিকানা *",
                          prefixIcon: const Icon(Icons.home),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "ঠিকানা প্রয়োজন";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Delivery Date
                      TextFormField(
                        controller: _deliveryDateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "ডেলিভারি তারিখ",
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.date_range),
                            onPressed: _selectDeliveryDate,
                          ),
                        ),
                        onTap: _selectDeliveryDate,
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: "বর্ণনা",
                          prefixIcon: const Icon(Icons.description),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        maxLines: 4,
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: (_isSubmitting || _form == null)
                              ? null
                              : () {
                                  print('Submit button pressed'); // Debug
                                  _submitOrder();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : const Text(
                                  "অর্ডার তৈরি করুন",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
      bottomNavigationBar: PersistentBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildDropdown({
    required String label,
    required SelectableItem? value,
    required List<SelectableItem> items,
    required ValueChanged<SelectableItem?> onChanged,
    required IconData icon,
  }) {
    return DropdownButtonFormField<SelectableItem>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: items.map((item) {
        return DropdownMenuItem<SelectableItem>(
          value: item,
          child: Text(item.label),
        );
      }).toList(),
      onChanged: onChanged,
      validator: label.contains('*')
          ? (value) {
              if (value == null) {
                return "${label.replaceAll('*', '').trim()} প্রয়োজন";
              }
              return null;
            }
          : null,
    );
  }
}
