import 'requisition_models.dart'; // Import SelectableItem

class Order {
  Order({
    required this.id,
    required this.orderNo,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.unitLabel,
    required this.price,
    required this.totalPrice,
    required this.status,
    required this.statusRaw,
    required this.district,
    required this.policeStation,
    required this.union,
    required this.address,
    required this.districtId,
    required this.policeStationId,
    required this.unionId,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.customerName,
    this.customerPhone,
    this.deliveryDate,
    this.products, // Add this field to handle nested product data
  });

  final int id;
  final String orderNo;
  final String productId;
  final String productName;
  final String quantity;
  final String unit;
  final String unitLabel;
  final String price;
  final String totalPrice;
  final String status;
  final String statusRaw;
  final String district;
  final String policeStation;
  final String union;
  final String address;
  final String districtId;
  final String policeStationId;
  final String unionId;
  final String createdAt;
  final String updatedAt;
  final String? description;
  final String? customerName;
  final String? customerPhone;
  final String? deliveryDate;
  final List<OrderProduct>?
      products; // Add this field to handle nested product data

  factory Order.fromJson(Map<String, dynamic> json) {
    // Parse nested product object
    final product = json['product'] is Map<String, dynamic>
        ? json['product'] as Map<String, dynamic>
        : null;

    // Parse nested products array
    List<OrderProduct>? productsList;
    if (json['products'] is List) {
      try {
        productsList = (json['products'] as List)
            .map((item) => OrderProduct.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (e) {
        // Handle parsing errors gracefully
        productsList = null;
      }
    }

    // Parse nested district object
    String? districtTitle;
    if (json['district'] is Map<String, dynamic>) {
      final districtObj = json['district'] as Map<String, dynamic>;
      if (districtObj.isNotEmpty && districtObj.containsKey('title')) {
        final title = districtObj['title']?.toString();
        if (title != null && title.isNotEmpty) {
          districtTitle = title;
        }
      }
    }

    // Parse nested police_station object
    String? policeStationTitle;
    if (json['police_station'] is Map<String, dynamic>) {
      final policeStationObj = json['police_station'] as Map<String, dynamic>;
      if (policeStationObj.isNotEmpty &&
          policeStationObj.containsKey('title')) {
        final title = policeStationObj['title']?.toString();
        if (title != null && title.isNotEmpty) {
          policeStationTitle = title;
        }
      }
    }

    // Parse nested union object
    String? unionTitle;
    if (json['union'] is Map<String, dynamic>) {
      final unionObj = json['union'] as Map<String, dynamic>;
      if (unionObj.isNotEmpty && unionObj.containsKey('title')) {
        final title = unionObj['title']?.toString();
        if (title != null && title.isNotEmpty) {
          unionTitle = title;
        }
      }
    }

    // Parse customer object
    String? customerName;
    String? customerPhone;
    if (json['customer'] is Map<String, dynamic>) {
      final customer = json['customer'] as Map<String, dynamic>;
      customerName = customer['name']?.toString();
      customerPhone = customer['phone']?.toString();
    }

    final statusRaw = json['status']?.toString() ?? '';

    // Extract product name from nested product data if available
    String productName = json['product_name']?.toString() ??
        product?['title']?.toString() ??
        product?['name']?.toString() ??
        '';

    // If we don't have a product name yet but have products list, use the first product's name
    if (productName.isEmpty &&
        productsList != null &&
        productsList.isNotEmpty) {
      productName = productsList.first.product?.title ?? '';
    }

    return Order(
      id: _parseInt(json['id']),
      orderNo: json['order_no']?.toString() ??
          json['orderNo']?.toString() ??
          json['id']?.toString() ??
          '',
      productId: json['product_id']?.toString() ?? '',
      productName: productName,
      quantity: json['quantity']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      unitLabel: json['unit_label']?.toString() ?? '',
      price: json['price']?.toString() ?? json['unit_price']?.toString() ?? '',
      totalPrice:
          json['total_price']?.toString() ?? json['total']?.toString() ?? '',
      status: _mapOrderStatus(statusRaw),
      statusRaw: statusRaw,
      district: districtTitle ??
          json['district_info']?['title']?.toString() ??
          (json['district'] is String && json['district'] != null
              ? json['district'].toString()
              : ''),
      policeStation: policeStationTitle ??
          json['police_station_info']?['title']?.toString() ??
          (json['police_station'] is String && json['police_station'] != null
              ? json['police_station'].toString()
              : ''),
      union: unionTitle ??
          json['union_info']?['title']?.toString() ??
          (json['union'] is String && json['union'] != null
              ? json['union'].toString()
              : ''),
      address: () {
        final addr = json['address']?.toString() ?? '';
        if (addr.startsWith('{') || addr.startsWith('[')) {
          return '';
        }
        return addr;
      }(),
      districtId: json['district_id']?.toString() ?? '',
      policeStationId: json['police_station_id']?.toString() ?? '',
      unionId: json['union_id']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ??
          json['createdAt']?.toString() ??
          json['date']?.toString() ??
          '',
      updatedAt:
          json['updated_at']?.toString() ?? json['updatedAt']?.toString() ?? '',
      description: json['description']?.toString(),
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryDate:
          json['delivery_date']?.toString() ?? json['deliveryDate']?.toString(),
      products: productsList, // Add this field to handle nested product data
    );
  }

  factory Order.empty() => Order(
        id: 0,
        orderNo: '',
        productId: '',
        productName: '',
        quantity: '',
        unit: '',
        unitLabel: '',
        price: '',
        totalPrice: '',
        status: '',
        statusRaw: '',
        district: '',
        policeStation: '',
        union: '',
        address: '',
        districtId: '',
        policeStationId: '',
        unionId: '',
        createdAt: '',
        updatedAt: '',
        description: null,
        customerName: null,
        customerPhone: null,
        deliveryDate: null,
        products: null, // Add this field to handle nested product data
      );
}

class OrderListResponse {
  OrderListResponse({required this.orders, this.paginator});

  final List<Order> orders;
  final OrderPaginator? paginator;

  factory OrderListResponse.fromJson(dynamic json) {
    final list = _asList(json);
    final paginator = json is Map<String, dynamic> && json['paginator'] != null
        ? OrderPaginator.fromJson(
            (json['paginator'] as Map<String, dynamic>?) ?? const {},
          )
        : null;

    return OrderListResponse(
      orders: list.map((item) => Order.fromJson(item)).toList(growable: false),
      paginator: paginator,
    );
  }
}

class OrderDetailResponse {
  OrderDetailResponse({required this.order});

  final Order order;

  factory OrderDetailResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      if (json.containsKey('order')) {
        return OrderDetailResponse(
          order: Order.fromJson(
              (json['order'] as Map<String, dynamic>?) ?? <String, dynamic>{}),
        );
      }
      return OrderDetailResponse(order: Order.fromJson(json));
    }
    return OrderDetailResponse(order: Order.empty());
  }
}

class OrderFormResponse {
  OrderFormResponse({
    required this.products,
    required this.districts,
    required this.policeStations,
    required this.unions,
    required this.units,
  });

  final List<SelectableItem> products;
  final List<SelectableItem> districts;
  final List<SelectableItem> policeStations;
  final List<SelectableItem> unions;
  final List<SelectableItem> units;

  factory OrderFormResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return OrderFormResponse(
        products: _parseSelectable(json['products']),
        districts: _parseSelectable(json['districts']),
        policeStations: _parseSelectable(json['police_stations']),
        unions: _parseSelectable(json['unions']),
        units: _parseSelectable(json['units']),
      );
    }
    return OrderFormResponse(
      products: const [],
      districts: const [],
      policeStations: const [],
      unions: const [],
      units: const [],
    );
  }
}

class OrderSubmitRequest {
  OrderSubmitRequest({
    this.productId,
    this.quantity,
    this.unitId,
    required this.districtId,
    required this.address,
    required this.paymentMethod,
    required this.unionId,
    required this.policeStationId,
    this.products,
    this.description,
    this.deliveryDate,
    this.discount,
  }) : assert(
          (productId != null && quantity != null && unitId != null) ||
              (products != null && products.isNotEmpty),
          'Either provide single product (productId, quantity, unitId) or products array',
        );

  final String? productId;
  final String? quantity;
  final String? unitId;
  final String districtId;
  final String address;
  final String paymentMethod;
  final String unionId;
  final String policeStationId;
  final List<Map<String, String>>? products;
  final String? description;
  final String? deliveryDate;
  final String? discount;

  Map<String, dynamic> toJson() {
    // Ensure discount is always present as a string, default to "0.01"
    String discountValue = '0.01';
    if (discount != null && discount!.isNotEmpty) {
      final parsed = double.tryParse(discount!);
      if (parsed != null && parsed >= 0.01) {
        discountValue = parsed.toStringAsFixed(2);
      }
    }

    final json = <String, dynamic>{
      'district_id': districtId,
      'address': address,
      'payment_method': paymentMethod,
      'union_id': unionId,
      'police_station_id': policeStationId,
      'discount': discountValue, // Always included as string, minimum "0.01"
      if (description != null && description!.isNotEmpty)
        'description': description!,
      if (deliveryDate != null && deliveryDate!.isNotEmpty)
        'delivery_date': deliveryDate!,
    };

    // Always use products array format (API requires it)
    if (products != null && products!.isNotEmpty) {
      json['products'] = products;
    } else if (productId != null && quantity != null && unitId != null) {
      // Convert single product to products array format
      json['products'] = [
        {
          'product_id': productId!,
          'quantity': quantity!,
          'unit': unitId!,
        }
      ];
    }

    return json;
  }
}

class OrderPaginator {
  OrderPaginator({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  factory OrderPaginator.fromJson(Map<String, dynamic> json) {
    return OrderPaginator(
      currentPage: _parseInt(json['current_page']),
      lastPage: _parseInt(json['last_page']),
      perPage: _parseInt(json['per_page']),
      total: _parseInt(json['total']),
    );
  }
}

// Add this class to handle nested product data in orders
class OrderProduct {
  OrderProduct({
    required this.id,
    required this.customerOrderId,
    required this.productId,
    required this.unit,
    required this.quantity,
    required this.rate,
    required this.discount,
    required this.total,
    this.product,
  });

  final int id;
  final String customerOrderId;
  final String productId;
  final String unit;
  final String quantity;
  final String rate;
  final String discount;
  final String total;
  final ProductInOrder? product;

  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    ProductInOrder? product;
    if (json['product'] is Map<String, dynamic>) {
      try {
        product =
            ProductInOrder.fromJson(json['product'] as Map<String, dynamic>);
      } catch (e) {
        // Handle parsing errors gracefully
        product = null;
      }
    }

    return OrderProduct(
      id: _parseInt(json['id']),
      customerOrderId: json['customer_order_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      quantity: json['quantity']?.toString() ?? '',
      rate: json['rate']?.toString() ?? '',
      discount: json['discount']?.toString() ?? '',
      total: json['total']?.toString() ?? '',
      product: product,
    );
  }
}

// Add this class to handle product data within orders
class ProductInOrder {
  ProductInOrder({
    required this.id,
    required this.title,
    required this.unit,
    required this.unitLabel,
    required this.description,
    required this.longDescription,
    required this.photo,
    required this.minOrder,
    required this.maxOrder,
    required this.price,
    required this.status,
  });

  final int id;
  final String title;
  final int unit;
  final String unitLabel;
  final String description;
  final String longDescription;
  final String photo;
  final String minOrder;
  final String maxOrder;
  final String price;
  final int status;

  factory ProductInOrder.fromJson(Map<String, dynamic> json) {
    return ProductInOrder(
      id: _parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      unit: _parseInt(json['unit']),
      unitLabel: json['unit_label']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      longDescription: json['long_description']?.toString() ?? '',
      photo: json['photo']?.toString() ?? '',
      minOrder: json['min_order']?.toString() ?? '',
      maxOrder: json['max_order']?.toString() ?? '',
      price: json['price']?.toString() ?? '',
      status: _parseInt(json['status']),
    );
  }
}

List<SelectableItem> _parseSelectable(dynamic json) {
  if (json is List) {
    return json
        .whereType<Map<String, dynamic>>()
        .map(SelectableItem.fromJson)
        .toList(growable: false);
  }
  if (json is Map<String, dynamic>) {
    // Handle map format like {"1":"পিছ","2":"কেজি",...}
    return json.entries
        .map((entry) => SelectableItem(
              id: entry.key,
              label: entry.value.toString(),
            ))
        .toList(growable: false);
  }
  return const [];
}

// Helper functions
int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  return int.tryParse(value.toString()) ?? 0;
}

String _mapOrderStatus(String status) {
  final trimmed = status.trim();
  if (trimmed.isEmpty) return '';
  final normalized = trimmed.toLowerCase();
  return _orderStatusMap[normalized] ??
      _orderStatusMap[int.tryParse(trimmed)?.toString() ?? ''] ??
      trimmed;
}

const Map<String, String> _orderStatusMap = {
  '1': 'অপেক্ষমান',
  'pending': 'অপেক্ষমান',
  '2': 'নিশ্চিত',
  'confirmed': 'নিশ্চিত',
  '3': 'প্রক্রিয়াধীন',
  'processing': 'প্রক্রিয়াধীন',
  '4': 'ডেলিভারি',
  'delivered': 'ডেলিভারি',
  '5': 'সম্পন্ন',
  'completed': 'সম্পন্ন',
  '6': 'বাতিল',
  'cancelled': 'বাতিল',
  'canceled': 'বাতিল',
};

List<dynamic> _asList(dynamic data) {
  // Handle direct list
  if (data is List) {
    return data;
  }

  if (data is Map<String, dynamic>) {
    // Priority 1: Check for orders array directly (most common case)
    if (data.containsKey('orders')) {
      final orders = data['orders'];
      if (orders is List) {
        return orders;
      }
    }

    // Priority 2: Check for nested data.orders structure
    if (data.containsKey('data')) {
      final dataValue = data['data'];
      if (dataValue is Map<String, dynamic>) {
        if (dataValue.containsKey('orders') && dataValue['orders'] is List) {
          return dataValue['orders'];
        }
      }
      if (dataValue is List) {
        return dataValue;
      }
    }

    // Priority 3: If data itself looks like a single order object, wrap it
    if (data.containsKey('id') && data.containsKey('order_no')) {
      return [data];
    }
  }

  return [];
}
