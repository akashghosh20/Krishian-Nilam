import 'package:get/get.dart';

import '../../../Data/models/catalog_models.dart';

class CartItem {
  CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  double get lineTotal {
    final price = double.tryParse(product.price) ?? 0;
    return price * quantity;
  }
}

class CartController extends GetxController {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList(growable: false);

  bool get isEmpty => _items.isEmpty;

  int get totalQuantity =>
      _items.values.fold(0, (previous, element) => previous + element.quantity);

  double get subtotal =>
      _items.values.fold(0, (prev, item) => prev + item.lineTotal);

  double get deliveryCharge => isEmpty ? 0 : 50;

  double get discount => 0;

  double get grandTotal => subtotal + deliveryCharge - discount;

  void addProduct(Product product) {
    if (_items.containsKey(product.id)) {
      increment(product.id);
    } else {
      _items[product.id] = CartItem(product: product, quantity: 1);
      update();
    }
  }

  void increment(String productId) {
    final item = _items[productId];
    if (item == null) return;
    _items[productId] = item.copyWith(quantity: item.quantity + 1);
    update();
  }

  void decrement(String productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = item.copyWith(quantity: item.quantity - 1);
    }
    update();
  }

  void remove(String productId) {
    _items.remove(productId);
    update();
  }

  void clear() {
    _items.clear();
    update();
  }

  int quantityFor(String productId) {
    return _items[productId]?.quantity ?? 0;
  }
}
