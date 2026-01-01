class RequisitionListResponse {
  RequisitionListResponse({required this.requisitions});

  final List<Requisition> requisitions;

  factory RequisitionListResponse.fromJson(dynamic json) {
    final list = _asList(json);
    return RequisitionListResponse(
      requisitions: list
          .map((item) => Requisition.fromJson(item))
          .toList(growable: false),
    );
  }
}

class RequisitionDetailResponse {
  RequisitionDetailResponse({required this.requisition});

  final Requisition requisition;

  factory RequisitionDetailResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      // Check for 'requisition' key first
      if (json.containsKey('requisition')) {
        return RequisitionDetailResponse(
          requisition: Requisition.fromJson(
              (json['requisition'] as Map<String, dynamic>?) ??
                  <String, dynamic>{}),
        );
      }
      // Check for 'auction' key (API returns auction data for requisitions)
      if (json.containsKey('auction')) {
        return RequisitionDetailResponse(
          requisition: Requisition.fromJson(
              (json['auction'] as Map<String, dynamic>?) ??
                  <String, dynamic>{}),
        );
      }
      // If neither key exists, try parsing the whole json as a requisition
      return RequisitionDetailResponse(
        requisition: Requisition.fromJson(json),
      );
    }
    return RequisitionDetailResponse(
      requisition: Requisition.empty(),
    );
  }
}

class RequisitionFormResponse {
  RequisitionFormResponse({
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

  factory RequisitionFormResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return RequisitionFormResponse(
        products: _parseSelectable(json['products']),
        districts: _parseSelectable(json['districts']),
        policeStations: _parseSelectable(json['police_stations']),
        unions: _parseSelectable(json['unions']),
        units: _parseSelectable(json['units']),
      );
    }
    return RequisitionFormResponse(
      products: const [],
      districts: const [],
      policeStations: const [],
      unions: const [],
      units: const [],
    );
  }
}

class Requisition {
  Requisition({
    required this.id,
    required this.productId,
    required this.reference,
    required this.productName,
    required this.category,
    required this.variant,
    required this.grade,
    required this.quantity,
    required this.minimumQuantity,
    required this.status,
    required this.statusRaw,
    required this.deadline,
    required this.district,
    required this.policeStation,
    required this.union,
    required this.totalBidders,
    required this.highestBid,
    required this.districtId,
    required this.policeStationId,
    required this.unionId,
    required this.unitId,
    required this.description,
    required this.address,
    required this.startAt,
    required this.expiryAt,
    required this.unitLabel,
    this.auctionNo,
    this.lowestOffer,
    this.customerName,
    this.customerCompany,
  });

  final int id;
  final String productId;
  final String reference;
  final String productName;
  final String category;
  final String variant;
  final String grade;
  final String quantity;
  final String minimumQuantity;
  final String status;
  final String statusRaw;
  final String deadline;
  final String district;
  final String policeStation;
  final String union;
  final int totalBidders;
  final String highestBid;
  final String districtId;
  final String policeStationId;
  final String unionId;
  final String unitId;
  final String description;
  final String address;
  final String startAt;
  final String expiryAt;
  final String unitLabel;
  final String? auctionNo;
  final String? lowestOffer;
  final String? customerName;
  final String? customerCompany;

  factory Requisition.fromJson(Map<String, dynamic> json) {
    // Parse nested product object (similar to auction response)
    final product = json['product'] is Map<String, dynamic>
        ? json['product'] as Map<String, dynamic>
        : null;

    // Parse nested district object
    String? districtTitle;
    if (json['district'] is Map<String, dynamic>) {
      final districtObj = json['district'] as Map<String, dynamic>;
      // Only extract title if object is not empty and has title key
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
      // Only extract title if object is not empty and has title key
      if (policeStationObj.isNotEmpty && policeStationObj.containsKey('title')) {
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
      // Only extract title if object is not empty and has title key
      if (unionObj.isNotEmpty && unionObj.containsKey('title')) {
        final title = unionObj['title']?.toString();
        if (title != null && title.isNotEmpty) {
          unionTitle = title;
        }
      }
    }

    // Parse customer object
    String? customerName;
    String? customerCompany;
    if (json['customer'] is Map<String, dynamic>) {
      final customer = json['customer'] as Map<String, dynamic>;
      customerName = customer['name']?.toString();
      customerCompany = customer['company']?.toString();
    }

    final auctionNo = json['auction_no']?.toString();
    final lowestOffer = json['lowest_offer']?.toString();

    final statusRaw = json['status']?.toString() ?? '';
    return Requisition(
      id: _parseInt(json['id']),
      productId: json['product_id']?.toString() ?? '',
      reference: json['reference']?.toString() ??
          json['requisition_no']?.toString() ??
          (auctionNo != null
              ? 'রিকুইজিশন #$auctionNo'
              : ''),
      productName: json['product_name']?.toString() ??
          product?['title']?.toString() ??
          product?['name']?.toString() ??
          '',
      category: json['category']?.toString() ??
          product?['category']?.toString() ??
          '',
      variant:
          json['variant']?.toString() ?? product?['variant']?.toString() ?? '',
      grade: json['grade']?.toString() ?? product?['grade']?.toString() ?? '',
      quantity: json['quantity']?.toString() ??
          json['total_quantity']?.toString() ??
          '',
      minimumQuantity: () {
        final minQty = json['minimum_quantity']?.toString() ??
            json['min_quantity']?.toString() ??
            json['min_order_quantity']?.toString() ??
            '';
        final minUnitLabel = json['min_order_unit_label']?.toString();
        final unitLabel = json['unit_label']?.toString();
        final label = (minUnitLabel?.isNotEmpty == true)
            ? minUnitLabel
            : (unitLabel?.isNotEmpty == true)
                ? unitLabel
                : '';
        return minQty + (label?.isNotEmpty == true ? ' $label' : '');
      }(),
      status: _mapRequisitionStatus(statusRaw),
      statusRaw: statusRaw,
      deadline: json['deadline']?.toString() ??
          json['deadline_at']?.toString() ??
          json['expiry_at']?.toString() ??
          '',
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
      totalBidders: _parseInt(json['total_bidders'] ?? json['bids_count'] ?? 0),
      highestBid: () {
        final maxBid = json['highest_bid']?.toString() ??
            json['highest_bid_price']?.toString() ??
            json['maximum_bid']?.toString() ??
            '';
        // Return empty string if the value is actually empty
        return maxBid.isEmpty ? '' : maxBid;
      }(),
      districtId: json['district_id']?.toString() ?? '',
      policeStationId: json['police_station_id']?.toString() ?? '',
      unionId: json['union_id']?.toString() ?? '',
      unitId: json['unit_id']?.toString() ?? json['unit']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      address: () {
        final addr = json['address']?.toString() ?? '';
        // Ensure we don't accidentally return JSON string
        if (addr.startsWith('{') || addr.startsWith('[')) {
          return '';
        }
        return addr;
      }(),
      startAt: json['start_at']?.toString() ?? '',
      expiryAt: json['expiry_at']?.toString() ?? '',
      unitLabel: json['unit_label']?.toString() ?? '',
      auctionNo: auctionNo,
      lowestOffer: lowestOffer,
      customerName: customerName,
      customerCompany: customerCompany,
    );
  }

  factory Requisition.empty() => Requisition(
        id: 0,
        productId: '',
        reference: '',
        productName: '',
        category: '',
        variant: '',
        grade: '',
        quantity: '',
        minimumQuantity: '',
        status: '',
        statusRaw: '',
        deadline: '',
        district: '',
        policeStation: '',
        union: '',
        totalBidders: 0,
        highestBid: '',
        districtId: '',
        policeStationId: '',
        unionId: '',
        unitId: '',
        description: '',
        address: '',
        startAt: '',
        expiryAt: '',
        unitLabel: '',
        auctionNo: null,
        lowestOffer: null,
        customerName: null,
        customerCompany: null,
      );
}

class RequisitionSubmitRequest {
  RequisitionSubmitRequest({
    required this.productId,
    required this.quantity,
    required this.minimumQuantity,
    required this.unitId,
    required this.districtId,
    required this.description,
    required this.address,
    required this.startAt,
    required this.expiryAt,
    this.policeStationId,
    this.unionId,
  });

  final String productId;
  final String quantity;
  final String minimumQuantity;
  final String unitId;
  final String districtId;
  final String description;
  final String address;
  final String startAt;
  final String expiryAt;
  final String? policeStationId;
  final String? unionId;

  Map<String, String> toJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
      'minimum_quantity': minimumQuantity,
      'unit': unitId, // API expects 'unit' not 'unit_id'
      'district_id': districtId,
      'description': description,
      'address': address,
      'start_at': startAt,
      'expiry_at': expiryAt,
      if (policeStationId != null && policeStationId!.isNotEmpty)
        'police_station_id': policeStationId!,
      if (unionId != null && unionId!.isNotEmpty) 'union_id': unionId!,
    };
  }
}

const Map<String, String> _requisitionStatusMap = {
  '1': 'অপেক্ষমান',
  'pending': 'অপেক্ষমান',
  '2': 'চলমান',
  'active': 'চলমান',
  'in_progress': 'চলমান',
  '3': 'শেষ হয়েছে',
  'completed': 'শেষ হয়েছে',
  '4': 'মেয়াদ উত্তীর্ণ',
  'expired': 'মেয়াদ উত্তীর্ণ',
  '5': 'বাতিল',
  'cancelled': 'বাতিল',
  'canceled': 'বাতিল',
};

String _mapRequisitionStatus(String status) {
  final trimmed = status.trim();
  if (trimmed.isEmpty) return '';
  final normalized = trimmed.toLowerCase();
  return _requisitionStatusMap[normalized] ??
      _requisitionStatusMap[int.tryParse(trimmed)?.toString() ?? ''] ??
      trimmed;
}

class SelectableItem {
  SelectableItem({
    required this.id,
    required this.label,
    Map<String, dynamic>? metadata,
  }) : metadata = metadata ?? const {};

  final String id;
  final String label;
  final Map<String, dynamic> metadata;

  factory SelectableItem.fromJson(Map<String, dynamic> json) {
    final copy = Map<String, dynamic>.from(json);
    return SelectableItem(
      id: json['id']?.toString() ?? '',
      label: json['title']?.toString() ??
          json['name']?.toString() ??
          json['label']?.toString() ??
          '',
      metadata: copy,
    );
  }

  String metadataValue(String key) => metadata[key]?.toString() ?? '';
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

List<Map<String, dynamic>> _asList(dynamic data) {
  // Handle direct list
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  if (data is Map<String, dynamic>) {
    // Priority 1: Check for requisitions array directly (most common case)
    if (data.containsKey('requisitions')) {
      final requisitions = data['requisitions'];
      if (requisitions is List) {
        return requisitions
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
      }
    }

    // Priority 2: Check for auctions array (in case API returns auctions instead)
    if (data.containsKey('auctions')) {
      final auctions = data['auctions'];
      if (auctions is List) {
        return auctions
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
      }
    }

    // Priority 3: Check for nested data.requisitions structure
    if (data.containsKey('data')) {
      final dataValue = data['data'];
      if (dataValue is Map<String, dynamic>) {
        if (dataValue.containsKey('requisitions') &&
            dataValue['requisitions'] is List) {
          return (dataValue['requisitions'] as List)
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
        }
        if (dataValue.containsKey('auctions') &&
            dataValue['auctions'] is List) {
          return (dataValue['auctions'] as List)
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
        }
      }
      if (dataValue is List) {
        return dataValue
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
      }
    }

    // Priority 4: If data itself looks like a single requisition object, wrap it
    if (data.containsKey('id') &&
        (data.containsKey('product_id') ||
            data.containsKey('requisition_no') ||
            data.containsKey('auction_no'))) {
      return [data];
    }

    // Priority 5: Check all keys to find any array that might contain requisitions
    for (final entry in data.entries) {
      if (entry.value is List) {
        final list = entry.value as List;
        if (list.isNotEmpty && list.first is Map<String, dynamic>) {
          final firstItem = list.first as Map<String, dynamic>;
          // Check if it looks like a requisition/auction object
          if (firstItem.containsKey('id') &&
              (firstItem.containsKey('product_id') ||
                  firstItem.containsKey('requisition_no') ||
                  firstItem.containsKey('auction_no'))) {
            return list
                .whereType<Map<String, dynamic>>()
                .toList(growable: false);
          }
        }
      }
    }
  }

  return <Map<String, dynamic>>[];
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  return int.tryParse(value.toString()) ?? 0;
}
