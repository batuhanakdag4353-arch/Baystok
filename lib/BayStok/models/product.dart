class Product {
  final String id;
  String barcode;
  String name;
  String category; // Kategori (İçecek, Temizlik, Gıda...)
  String location; // Konum / Raf (Raf B2)
  String unit; // Birim (Adet, Paket...)
  int quantity; // Sayılan miktar
  int minQuantity; // Minimum stok

  Product({
    required this.id,
    required this.barcode,
    required this.name,
    this.category = '',
    this.location = '',
    this.unit = 'Adet',
    this.quantity = 0,
    this.minQuantity = 0,
  });

  /// Miktar minimum stokun altındaysa eksik ürün
  bool get isLowStock => quantity < minQuantity;

  String get quantityLabel => '$quantity $unit';
}
