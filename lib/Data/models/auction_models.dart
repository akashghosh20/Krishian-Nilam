class AuctionListResponse {
  AuctionListResponse({required this.auctions});

  final List<Auction> auctions;

  factory AuctionListResponse.fromJson(dynamic json) {
    final list = _asList(json);
    return AuctionListResponse(
      auctions: list.map((item) => Auction.fromJson(item)).toList(),
    );
  }
}

class AuctionDetailResponse {
  AuctionDetailResponse({required this.auction});

  final Auction auction;

  factory AuctionDetailResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      if (json.containsKey('auction')) {
        return AuctionDetailResponse(
          auction: Auction.fromJson(
            (json['auction'] as Map<String, dynamic>?) ?? <String, dynamic>{},
          ),
        );
      }
      return AuctionDetailResponse(
        auction: Auction.fromJson(json),
      );
    }
    return AuctionDetailResponse(auction: Auction.empty());
  }
}

class Auction {
  Auction({
    required this.id,
    required this.title,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.minimumBidPrice,
    required this.highestBidPrice,
    required this.totalBidders,
    required this.status,
    required this.statusRaw,
    required this.deadline,
    required this.location,
    required this.districtId,
    required this.policeStationId,
    required this.unionId,
    required this.address,
    required this.bids,
    this.auctionNo,
    this.description,
    this.startAt,
    this.lowestOffer,
    this.districtName,
    this.policeStationName,
    this.unionName,
    this.customerName,
  });

  final int id;
  final String title;
  final String productName;
  final String quantity;
  final String unit;
  final String minimumBidPrice;
  final String highestBidPrice;
  final int totalBidders;
  final String status;
  final String statusRaw;
  final String deadline;
  final String location;
  final String districtId;
  final String policeStationId;
  final String unionId;
  final String address;
  final List<Bid> bids;
  final String? auctionNo;
  final String? description;
  final String? startAt;
  final String? lowestOffer;
  final String? districtName;
  final String? policeStationName;
  final String? unionName;
  final String? customerName;

  factory Auction.fromJson(Map<String, dynamic> json) {
    // Handle nested product object
    String productName = '';
    if (json['product'] is Map<String, dynamic>) {
      final product = json['product'] as Map<String, dynamic>;
      productName =
          product['title']?.toString() ?? product['name']?.toString() ?? '';
    }
    if (productName.isEmpty) {
      productName = json['product_name']?.toString() ?? '';
    }

    // Handle nested district object
    String location = '';
    String? districtName;
    String? policeStationName;
    String? unionName;

    if (json['district'] is Map<String, dynamic>) {
      final district = json['district'] as Map<String, dynamic>;
      districtName = district['title']?.toString();
      location = districtName ?? '';
    }
    if (json['police_station'] is Map<String, dynamic>) {
      final ps = json['police_station'] as Map<String, dynamic>;
      policeStationName = ps['title']?.toString();
    }
    if (json['union'] is Map<String, dynamic>) {
      final union = json['union'] as Map<String, dynamic>;
      unionName = union['title']?.toString();
    }

    // Build full location string
    if (location.isEmpty) {
      location = json['location']?.toString() ?? '';
    }
    if (location.isEmpty && districtName != null) {
      final parts = <String>[];
      parts.add(districtName);
      if (policeStationName != null) parts.add(policeStationName);
      if (unionName != null) parts.add(unionName);
      location = parts.join(', ');
    }

    // Handle customer name
    String? customerName;
    if (json['customer'] is Map<String, dynamic>) {
      final customer = json['customer'] as Map<String, dynamic>;
      customerName =
          customer['name']?.toString() ?? customer['company']?.toString();
    }

    // Handle unit label
    String unit = '';
    if (json['unit_label'] != null) {
      unit = json['unit_label'].toString();
    } else if (json['unit'] is Map<String, dynamic>) {
      final unitObj = json['unit'] as Map<String, dynamic>;
      unit = unitObj['label']?.toString() ?? unitObj['title']?.toString() ?? '';
    } else if (json['unit'] != null) {
      unit = json['unit'].toString();
    }

    // Get quantity
    String quantity = json['quantity']?.toString() ??
        json['total_quantity']?.toString() ??
        '';

    final statusRaw = json['status']?.toString() ?? '';

    // Parse base_price and maximum_bid
    final basePrice = json['base_price']?.toString() ??
        json['minimum_bid_price']?.toString() ??
        json['starting_price']?.toString() ??
        '';
    final highestBid = json['maximum_bid']?.toString() ??
        json['highest_bid_price']?.toString() ??
        json['current_highest_bid']?.toString() ??
        '';
    final lowestOffer = json['lowest_offer']?.toString();

    return Auction(
      id: _parseInt(json['id']),
      title: json['title']?.toString() ??
          json['auction_no']?.toString() ??
          'Auction',
      productName: productName,
      quantity: quantity,
      unit: unit,
      minimumBidPrice: basePrice,
      highestBidPrice: highestBid,
      totalBidders: _parseInt(json['total_bidders'] ?? json['bids_count'] ?? 0),
      status: _mapAuctionStatus(statusRaw),
      statusRaw: statusRaw,
      deadline: json['deadline']?.toString() ??
          json['end_at']?.toString() ??
          json['expiry_at']?.toString() ??
          '',
      location: location,
      districtId: json['district_id']?.toString() ?? '',
      policeStationId: json['police_station_id']?.toString() ?? '',
      unionId: json['union_id']?.toString() ?? '',
      address: json['address']?.toString() ??
          json['delivery_address']?.toString() ??
          '',
      auctionNo: json['auction_no']?.toString(),
      description: json['description']?.toString(),
      startAt: json['start_at']?.toString(),
      lowestOffer: lowestOffer,
      districtName: districtName,
      policeStationName: policeStationName,
      unionName: unionName,
      customerName: customerName,
      bids: _parseBids(json['bids']),
    );
  }

  static List<Bid> _parseBids(dynamic bidsJson) {
    if (bidsJson is List) {
      return bidsJson
          .where((item) => item is Map<String, dynamic>)
          .map((item) => Bid.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    }
    return const [];
  }

  factory Auction.empty() => Auction(
        id: 0,
        title: '',
        productName: '',
        quantity: '',
        unit: '',
        minimumBidPrice: '',
        highestBidPrice: '',
        totalBidders: 0,
        status: '',
        statusRaw: '',
        deadline: '',
        location: '',
        districtId: '',
        bids: const [],
        policeStationId: '',
        unionId: '',
        address: '',
        auctionNo: null,
        description: null,
        startAt: null,
        lowestOffer: null,
        districtName: null,
        policeStationName: null,
        unionName: null,
        customerName: null,
      );
}

class BidListResponse {
  BidListResponse({required this.bids});

  final List<Bid> bids;

  factory BidListResponse.fromJson(dynamic json) {
    final list = _asList(json);
    return BidListResponse(
      bids: list.map((item) => Bid.fromJson(item)).toList(growable: false),
    );
  }
}

class BidDetailResponse {
  BidDetailResponse({required this.bid});

  final Bid bid;

  factory BidDetailResponse.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      if (json.containsKey('bid')) {
        return BidDetailResponse(
          bid: Bid.fromJson(
            (json['bid'] as Map<String, dynamic>?) ?? <String, dynamic>{},
          ),
        );
      }
      return BidDetailResponse(
        bid: Bid.fromJson(json),
      );
    }
    return BidDetailResponse(
      bid: Bid.empty(),
    );
  }
}

class Bid {
  Bid({
    required this.id,
    required this.auctionId,
    required this.price,
    required this.quantity,
    required this.status,
    required this.statusRaw,
    required this.remarks,
    required this.createdAt,
    this.unitPrice,
    this.unit,
    this.unitLabel,
    this.total,
    this.advance,
    this.auction,
    this.districtId,
    this.policeStationId,
    this.unionId,
    this.address,
  });

  final int id;
  final int auctionId;
  final String price;
  final String quantity;
  final String status;
  final String statusRaw;
  final String remarks;
  final String createdAt;
  final String? unitPrice;
  final int? unit;
  final String? unitLabel;
  final String? total;
  final String? advance;
  final Auction? auction;
  final String? districtId;
  final String? policeStationId;
  final String? unionId;
  final String? address;

  factory Bid.fromJson(Map<String, dynamic> json) {
    final statusRaw = json['status']?.toString() ?? '';

    // Parse nested auction data if available
    Auction? auctionData;
    if (json['auction'] is Map<String, dynamic>) {
      auctionData = Auction.fromJson(json['auction'] as Map<String, dynamic>);
    }

    return Bid(
      id: _parseInt(json['id']),
      auctionId: _parseInt(json['auction_id']),
      price: json['price']?.toString() ??
          json['bid_price']?.toString() ??
          json['unit_price']?.toString() ??
          '',
      quantity: json['quantity']?.toString() ??
          json['bid_quantity']?.toString() ??
          '',
      status: _mapBidStatus(statusRaw),
      statusRaw: statusRaw,
      remarks:
          json['remarks']?.toString() ?? json['description']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ??
          json['createdAt']?.toString() ??
          json['date']?.toString() ??
          '',
      unitPrice: json['unit_price']?.toString(),
      unit: _parseInt(json['unit']),
      unitLabel: json['unit_label']?.toString(),
      total: json['total']?.toString(),
      advance: json['advance']?.toString(),
      auction: auctionData,
      districtId: json['district_id']?.toString(),
      policeStationId: json['police_station_id']?.toString(),
      unionId: json['union_id']?.toString(),
      address: json['address']?.toString(),
    );
  }

  factory Bid.empty() => Bid(
        id: 0,
        auctionId: 0,
        price: '',
        quantity: '',
        status: '',
        statusRaw: '',
        remarks: '',
        createdAt: '',
        auction: null,
        districtId: null,
        policeStationId: null,
        unionId: null,
        address: null,
      );
}

class BidSubmitRequest {
  BidSubmitRequest({
    required this.price,
    required this.quantity,
    required this.districtId,
    required this.policeStationId,
    required this.unionId,
    required this.address,
    required this.unitPrice,
    this.remarks,
  });

  final String price;
  final String quantity;
  final String districtId;
  final String policeStationId;
  final String unionId;
  final String address;
  final String unitPrice;
  final String? remarks;

  Map<String, String> toJson() {
    return {
      'price': price,
      'quantity': quantity,
      'district_id': districtId,
      'police_station_id': policeStationId,
      'union_id': unionId,
      'address': address,
      'unit_price': unitPrice,
      if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks!,
    };
  }
}

const Map<String, String> _auctionStatusMap = {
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

const Map<String, String> _bidStatusMap = {
  '1': 'অপেক্ষমান',
  'pending': 'অপেক্ষমান',
  '2': 'চলমান',
  'active': 'চলমান',
  'in_progress': 'চলমান',
  '3': 'গৃহীত হয়েছে',
  'approved': 'গৃহীত হয়েছে',
  '4': 'গৃহীত হয়নি',
  'rejected': 'গৃহীত হয়নি',
  '5': 'বাতিল',
  'cancelled': 'বাতিল',
  'canceled': 'বাতিল',
};

String _mapAuctionStatus(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized.isEmpty) return '';
  return _auctionStatusMap[normalized] ??
      _auctionStatusMap[int.tryParse(normalized)?.toString() ?? ''] ??
      status;
}

String _mapBidStatus(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized.isEmpty) return '';
  return _bidStatusMap[normalized] ??
      _bidStatusMap[int.tryParse(normalized)?.toString() ?? ''] ??
      status;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  return int.tryParse(value.toString()) ?? 0;
}

List<Map<String, dynamic>> _asList(dynamic data) {
  // Handle direct list
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  if (data is Map<String, dynamic>) {
    // Priority 1: Check for auctions array directly (most common case)
    if (data.containsKey('auctions')) {
      final auctions = data['auctions'];
      if (auctions is List) {
        return auctions
            .whereType<Map<String, dynamic>>()
            .toList(growable: false);
      }
    }

    // Priority 2: Check for bids array (for bid lists)
    if (data.containsKey('bids')) {
      final bids = data['bids'];
      if (bids is List) {
        return bids.whereType<Map<String, dynamic>>().toList(growable: false);
      }
    }

    // Priority 3: Check for nested data.auctions structure
    if (data.containsKey('data')) {
      final dataValue = data['data'];
      if (dataValue is Map<String, dynamic>) {
        if (dataValue.containsKey('auctions') &&
            dataValue['auctions'] is List) {
          return (dataValue['auctions'] as List)
              .whereType<Map<String, dynamic>>()
              .toList(growable: false);
        }
        if (dataValue.containsKey('bids') && dataValue['bids'] is List) {
          return (dataValue['bids'] as List)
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

    // Priority 4: If data itself looks like a single auction/bid object, wrap it
    if (data.containsKey('id') &&
        (data.containsKey('product_id') ||
            data.containsKey('auction_no') ||
            data.containsKey('auction_id'))) {
      return [data];
    }

    // Priority 5: Check all keys to find any array that might contain auction/bid objects
    for (final entry in data.entries) {
      if (entry.value is List) {
        final list = entry.value as List;
        if (list.isNotEmpty && list.first is Map<String, dynamic>) {
          final firstItem = list.first as Map<String, dynamic>;
          // Check if it looks like an auction/bid object
          if (firstItem.containsKey('id') &&
              (firstItem.containsKey('product_id') ||
                  firstItem.containsKey('auction_no') ||
                  firstItem.containsKey('auction_id'))) {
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
