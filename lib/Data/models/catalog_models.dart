class CategoryListResponse {
  CategoryListResponse({required this.categories});

  final List<Category> categories;

  factory CategoryListResponse.fromJson(dynamic json) {
    final list = _asList(json, key: 'categories');
    return CategoryListResponse(
      categories: list
          .map(
            (item) => Category.fromJson(item),
          )
          .toList(growable: false),
    );
  }
}

class ProductListResponse {
  ProductListResponse({
    required this.products,
    this.paginator,
  });

  final List<Product> products;
  final ProductPaginator? paginator;

  factory ProductListResponse.fromJson(dynamic json) {
    final list = _asList(json, key: 'products');
    final paginator = json is Map<String, dynamic> && json['paginator'] != null
        ? ProductPaginator.fromJson(
            (json['paginator'] as Map<String, dynamic>?) ?? const {},
          )
        : null;

    return ProductListResponse(
      products: list
          .map(
            (item) => Product.fromJson(item),
          )
          .toList(growable: false),
      paginator: paginator,
    );
  }
}

class Category {
  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final String imageUrl;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      name: json['title']?.toString() ??
          json['name']?.toString() ??
          'Untitled Category',
      description: json['description']?.toString() ?? '',
      imageUrl: json['photo']?.toString() ??
          json['image']?.toString() ??
          '',
    );
  }
}

class Product {
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.unitLabel,
    required this.imageUrl,
    required this.summary,
    required this.minOrder,
    required this.maxOrder,
  });

  final String id;
  final String name;
  final String price;
  final String unit;
  final String unitLabel;
  final String imageUrl;
  final String summary;
  final String minOrder;
  final String maxOrder;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      name: json['title']?.toString() ??
          json['name']?.toString() ??
          'Untitled Product',
      price: json['price']?.toString() ??
          json['unit_price']?.toString() ??
          '',
      unit: json['unit']?.toString() ?? '',
      unitLabel: json['unit_label']?.toString() ?? '',
      imageUrl: json['photo']?.toString() ??
          json['image']?.toString() ??
          '',
      summary: json['summary']?.toString() ??
          json['description']?.toString() ??
          json['long_description']?.toString() ??
          '',
      minOrder: json['min_order']?.toString() ?? '',
      maxOrder: json['max_order']?.toString() ?? '',
    );
  }
}

class ProductPaginator {
  ProductPaginator({
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
    required this.totalPages,
  });

  final int perPage;
  final int currentPage;
  final int lastPage;
  final int totalPages;

  factory ProductPaginator.fromJson(Map<String, dynamic> json) {
    return ProductPaginator(
      perPage: _parseInt(json['record_per_page']),
      currentPage: _parseInt(json['current_page']),
      lastPage: _parseInt(json['last_page']),
      totalPages: _parseInt(json['total_pages']),
    );
  }
}

List<Map<String, dynamic>> _asList(
  dynamic data, {
  String? key,
}) {
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }
  if (data is Map<String, dynamic>) {
    if (key != null && data[key] is List) {
      return (data[key] as List)
          .whereType<Map<String, dynamic>>()
          .toList(growable: false);
    }
    if (data.containsKey('data')) {
      return _asList(data['data'], key: key);
    }
  }
  return <Map<String, dynamic>>[];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
