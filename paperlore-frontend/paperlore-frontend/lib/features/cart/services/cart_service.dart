import 'package:flutter/foundation.dart';

class CartService {
  static final Map<int, Map<String, dynamic>> _items = {};

  static final ValueNotifier<int> count = ValueNotifier<int>(0);

  static List<Map<String, dynamic>> get items {
    return _items.values
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static int get totalItems {
    return _items.values.fold(
      0,
      (total, item) =>
          total + (int.tryParse(item['quantity'].toString()) ?? 0),
    );
  }

  static double get totalPrice {
    return _items.values.fold(0, (total, item) {
      final price =
          double.tryParse(item['price'].toString()) ?? 0;
      final quantity =
          int.tryParse(item['quantity'].toString()) ?? 0;

      return total + (price * quantity);
    });
  }

  static void updateCount() {
    count.value = totalItems;
  }

  static void add(Map<String, dynamic> book) {
    final id = int.tryParse(book['id'].toString());

    if (id == null) return;

    if (_items.containsKey(id)) {
      final current = _items[id]!;

      current['quantity'] =
          (int.tryParse(current['quantity'].toString()) ?? 0) + 1;
    } else {
      _items[id] = {
        ...book,
        'quantity': 1,
      };
    }

    updateCount();
  }

  static void increase(int id) {
    if (!_items.containsKey(id)) return;

    _items[id]!['quantity'] =
        (int.tryParse(_items[id]!['quantity'].toString()) ?? 0) + 1;

    updateCount();
  }

  static void decrease(int id) {
    if (!_items.containsKey(id)) return;

    final quantity =
        int.tryParse(_items[id]!['quantity'].toString()) ?? 0;

    if (quantity <= 1) {
      remove(id);
      return;
    }

    _items[id]!['quantity'] = quantity - 1;
    updateCount();
  }

  static void remove(int id) {
    _items.remove(id);
    updateCount();
  }

  static void clear() {
    _items.clear();
    updateCount();
  }
}