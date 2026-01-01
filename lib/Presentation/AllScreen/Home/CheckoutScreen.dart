import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../AllWidgets/PersistentBottomNavBar.dart';
import '../../../Core/api_exception.dart';
import '../../../Core/appData.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/order_models.dart';
import '../../../Data/models/requisition_models.dart';
import 'cart_controller.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CustomerApi _customerApi = CustomerApi();
  final TextEditingController _addressController = TextEditingController();
  String _selectedPaymentMethod = '1'; // Default to cash on delivery

  OrderFormResponse? _form;
  Map<String, String> _unitsMap = {}; // Map of unit_id -> unit_label
  SelectableItem? _selectedDistrict;
  SelectableItem? _selectedPoliceStation;
  SelectableItem? _selectedUnion;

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
    _addressController.dispose();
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

      // Load products to extract units
      final productsResponse = await _customerApi.fetchProducts();

      if (!mounted) return;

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

      setState(() {
        _form = form;
        _unitsMap = unitsMap;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = "ফর্ম ডাটা লোড করা যায়নি";
        _isLoading = false;
      });
      print('Error loading form data: $error');
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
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
                        child: const Text("পুনরায় চেষ্টা করুন"),
                      ),
                    ],
                  ),
                )
              : GetBuilder<CartController>(
                  builder: (cartController) {
                    if (cartController.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 64,
                              color: primaryColor.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "কার্ট খালি",
                              style: TextStyle(
                                fontSize: 16,
                                color: fontColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLocationSection(),
                          const SizedBox(height: 20),
                          _buildDeliveryAddressSection(),
                          const SizedBox(height: 20),
                          _buildOrderSummary(cartController),
                          const SizedBox(height: 20),
                          _buildPaymentMethodSection(),
                          const SizedBox(height: 24),
                          _buildCompleteOrderButton(cartController),
                          const SizedBox(height: 16),
                        ],
                      ),
                    );
                  },
                ),
      bottomNavigationBar: PersistentBottomNavBar(currentIndex: 1),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: appbarColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: Get.back,
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.mail_outline, color: Colors.white),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: () => Get.toNamed(AppRoutes.NOTIFICATIONSCREEN),
              ),
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined,
                    color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    if (_form == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ডেলিভারি লোকেশন",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: fontColor,
          ),
        ),
        const SizedBox(height: 12),
        // District Selection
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
        const SizedBox(height: 12),
        // Police Station Selection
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
        const SizedBox(height: 12),
        // Union Selection
        _buildDropdown(
          label: "ইউনিয়ন",
          value: _selectedUnion,
          items: _filteredUnions,
          onChanged: (value) {
            setState(() => _selectedUnion = value);
          },
          icon: Icons.apartment,
        ),
      ],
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

  Widget _buildDeliveryAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "ডেলিভারী ঠিকানা",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: fontColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _addressController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: "আপনার ডেলিভারী ঠিকানা লিখুন",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor.withOpacity(0.3)),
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

  Widget _buildOrderSummary(CartController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "অর্ডার সুমারি",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: fontColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow("মোট", controller.subtotal),
          const SizedBox(height: 8),
          _buildSummaryRow("ডেলিভারী চার্য", controller.deliveryCharge),
          const SizedBox(height: 8),
          _buildSummaryRow("ডিস্কাউন্ট", -controller.discount),
          const Divider(height: 24),
          _buildSummaryRow(
            "সর্বমোট",
            controller.grandTotal,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: fontColor,
          ),
        ),
        Text(
          _formatPrice(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: isBold ? primaryColor : fontColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "পেমেন্ট মেথড সিলেক্ট করুন",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: fontColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primaryColor.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              _buildPaymentOption(
                value: '1',
                label: 'ক্যাশ অন ডেলিভারী',
                icon: Icons.money,
              ),
              Divider(height: 1, color: primaryColor.withOpacity(0.2)),
              _buildPaymentOption(
                value: '2',
                label: 'বিকাশ',
                icon: Icons.account_balance_wallet,
              ),
              Divider(height: 1, color: primaryColor.withOpacity(0.2)),
              _buildPaymentOption(
                value: '3',
                label: 'রকেট',
                icon: Icons.account_balance_wallet,
              ),
              Divider(height: 1, color: primaryColor.withOpacity(0.2)),
              _buildPaymentOption(
                value: '4',
                label: 'নগদ',
                icon: Icons.money,
              ),
              Divider(height: 1, color: primaryColor.withOpacity(0.2)),
              _buildPaymentOption(
                value: '5',
                label: 'ব্যাংক',
                icon: Icons.account_balance,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedPaymentMethod == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? primaryColor : Colors.grey,
                  width: 2,
                ),
                color: isSelected ? primaryColor : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Icon(icon, color: primaryColor, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: fontColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleteOrderButton(CartController cartController) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : () => _submitOrders(cartController),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey,
          padding: const EdgeInsets.symmetric(vertical: 16),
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
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                "ওর্ডার সম্পূর্ন করুন",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Future<void> _submitOrders(CartController cartController) async {
    // Validation
    if (_selectedDistrict == null) {
      Get.snackbar(
        "ত্রুটি",
        "জেলা নির্বাচন করুন",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedUnion == null) {
      Get.snackbar(
        "ত্রুটি",
        "ইউনিয়ন নির্বাচন করুন",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_selectedPoliceStation == null) {
      Get.snackbar(
        "ত্রুটি",
        "থানা নির্বাচন করুন",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (_addressController.text.trim().isEmpty) {
      Get.snackbar(
        "ত্রুটি",
        "ডেলিভারী ঠিকানা প্রদান করুন",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (cartController.isEmpty) {
      Get.snackbar(
        "ত্রুটি",
        "কার্ট খালি",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Payment method is already in API format (1, 2, 3, 4, 5)
      final paymentMethodId = _selectedPaymentMethod;

      // Get discount from cart, ensure it's at least 0.01
      final cartDiscount = cartController.discount;
      final discountAmount =
          cartDiscount > 0.01 ? cartDiscount.toStringAsFixed(2) : '0.01';

      // Build products array from cart items
      final productsList = <Map<String, String>>[];
      for (final cartItem in cartController.items) {
        // Get unit from product
        String unitId = cartItem.product.unit;

        // If product doesn't have unit, try to find it from units map
        if (unitId.isEmpty) {
          // Try to find unit by matching unit label
          final productUnitLabel = cartItem.product.unitLabel;
          if (productUnitLabel.isNotEmpty && _unitsMap.isNotEmpty) {
            // Find unit ID by matching label
            final matchingEntry = _unitsMap.entries.firstWhere(
              (entry) => entry.value == productUnitLabel,
              orElse: () => _unitsMap.entries.first,
            );
            unitId = matchingEntry.key;
          } else if (_unitsMap.isNotEmpty) {
            // Use first available unit as fallback
            unitId = _unitsMap.keys.first;
          }
        }

        if (unitId.isEmpty) {
          throw Exception(
              "পণ্যের ইউনিট পাওয়া যায়নি: ${cartItem.product.name}");
        }

        productsList.add({
          'product_id': cartItem.product.id,
          'quantity': cartItem.quantity.toString(),
          'unit': unitId,
          'discount': discountAmount,
        });
      }

      if (productsList.isEmpty) {
        throw Exception("কোন পণ্য পাওয়া যায়নি");
      }

      // Create single order with all products
      final request = OrderSubmitRequest(
        districtId: _selectedDistrict!.id,
        address: _addressController.text.trim(),
        paymentMethod: paymentMethodId,
        unionId: _selectedUnion!.id,
        policeStationId: _selectedPoliceStation!.id,
        products: productsList,
        discount: discountAmount,
        description: null,
        deliveryDate: null,
      );

      final requestJson = request.toJson();
      print('Order request JSON: ${requestJson}'); // Debug
      print('Discount in request: ${requestJson['discount']}'); // Debug
      print('Discount type: ${requestJson['discount'].runtimeType}'); // Debug

      await _customerApi.createOrder(request: request);

      if (!mounted) return;

      // Order created successfully
      cartController.clear();
      Get.offNamed(AppRoutes.ORDERCONFIRMATIONSCREEN);
    } catch (error) {
      if (!mounted) return;
      final errorMessage = _extractError(error);
      Get.snackbar(
        "ত্রুটি",
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _extractError(Object error) {
    if (error is ApiException) {
      if (error.errors != null) {
        if (error.errors is List) {
          final errorsList = error.errors as List;
          if (errorsList.isNotEmpty) {
            return errorsList.first.toString();
          }
        } else if (error.errors is Map) {
          final errorsMap = error.errors as Map;
          if (errorsMap.isNotEmpty) {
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
    return error.toString();
  }

  String _formatPrice(double value) {
    final hasDecimal = value % 1 != 0;
    final formatted =
        hasDecimal ? value.toStringAsFixed(2) : value.toStringAsFixed(0);
    return "৳ $formatted";
  }
}
