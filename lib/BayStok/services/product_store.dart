import 'package:flutter/foundation.dart';
import '../models/product.dart';

/// Basit bellek içi depo. Kalıcılık için sqflite / Hive / API ile değiştirin.
class ProductStore extends ChangeNotifier {
  ProductStore._();
  static final ProductStore instance = ProductStore._();

  final List<Product> _items = [
    Product(
        id: '1',
        barcode: '8690000000011',
        name: 'Su 0.5L',
        category: 'İçecek',
        location: 'Raf A1',
        unit: 'Adet',
        quantity: 46,
        minQuantity: 10),
    Product(
        id: '2',
        barcode: '8690000000028',
        name: 'Kolonya 400ml',
        category: 'Temizlik',
        location: 'Raf B2',
        unit: 'Adet',
        quantity: 5,
        minQuantity: 10),
    Product(
        id: '3',
        barcode: '8690000000035',
        name: 'Makarna 500g',
        category: 'Gıda',
        location: 'Raf C3',
        unit: 'Paket',
        quantity: 12,
        minQuantity: 20),
  ];

  List<Product> get items => List.unmodifiable(_items);

  int get lowStockCount => _items.where((p) => p.isLowStock).length;

  // Türkçe i/İ/ı farklarını yok sayarak karşılaştırma
  String _norm(String s) => s
      .replaceAll('İ', 'i')
      .replaceAll('I', 'i')
      .replaceAll('ı', 'i')
      .toLowerCase();

  /// Ürün adı, barkod veya kategoriye göre arama
  List<Product> search(String query, {bool onlyLow = false}) {
    final q = _norm(query.trim());
    return _items.where((p) {
      if (onlyLow && !p.isLowStock) return false;
      if (q.isEmpty) return true;
      return _norm(p.name).contains(q) ||
          p.barcode.contains(q) ||
          _norm(p.category).contains(q);
    }).toList();
  }

  Product? findByBarcode(String code) {
    for (final p in _items) {
      if (p.barcode == code) return p;
    }
    return null;
  }

  void add(Product p) {
    _items.add(p);
    notifyListeners();
  }

  void update(Product p) => notifyListeners();

  void remove(Product p) {
    _items.removeWhere((e) => e.id == p.id);
    notifyListeners();
  }

  void setQuantity(Product p, int quantity) {
    p.quantity = quantity;
    notifyListeners();
  }
}
