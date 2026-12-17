import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../models/product.dart';
import '../services/product_store.dart';
import 'barcode_scan_page.dart';

/// "Ürünü düzenle" (barkod değiştirilemez) ve "Yeni ürün" formu
class ProductFormPage extends StatefulWidget {
  final Product? product; // null ise yeni ürün
  final String? initialBarcode;
  const ProductFormPage({super.key, this.product, this.initialBarcode});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  late final TextEditingController _barcode;
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _unit;
  late final TextEditingController _location;
  late final TextEditingController _qty;
  late final TextEditingController _min;

  bool _submitted = false; // "Güncelle/Kaydet"e basıldıktan sonra hatalar görünür

  bool get _isEdit => widget.product != null;

  static const _noBorder = OutlineInputBorder(
    borderSide: BorderSide.none,
    borderRadius: BorderRadius.zero,
  );

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _barcode =
        TextEditingController(text: p?.barcode ?? widget.initialBarcode ?? '');
    _name = TextEditingController(text: p?.name ?? '');
    _category = TextEditingController(text: p?.category ?? '');
    _unit = TextEditingController(text: p?.unit ?? 'Adet');
    _location = TextEditingController(text: p?.location ?? '');
    _qty = TextEditingController(text: '${p?.quantity ?? 0}');
    _min = TextEditingController(text: '${p?.minQuantity ?? 0}');
  }

  @override
  void dispose() {
    for (final c in [_barcode, _name, _category, _unit, _location, _qty, _min]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---- Doğrulama ----
  String? _required(TextEditingController c) =>
      c.text.trim().isEmpty ? 'Zorunlu alan' : null;

  String? _number(TextEditingController c) {
    final n = int.tryParse(c.text.trim());
    return (n == null || n < 0) ? 'Geçerli bir sayı girin' : null;
  }

  String? _show(String? Function() validator) =>
      _submitted ? validator() : null;

  Future<void> _scanBarcode() async {
    final code = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const BarcodeScanPage()));
    if (code != null) setState(() => _barcode.text = code);
  }

  void _save() {
    setState(() => _submitted = true);

    final errors = [
      _required(_barcode),
      _required(_name),
      _required(_unit),
      _number(_qty),
      _number(_min),
    ];
    if (errors.any((e) => e != null)) return;

    final store = ProductStore.instance;
    final barcode = _barcode.text.trim();
    final existing = store.findByBarcode(barcode);
    if (existing != null && existing.id != widget.product?.id) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bu barkod zaten kayıtlı')));
      return;
    }

    if (_isEdit) {
      final p = widget.product!
        ..name = _name.text.trim()
        ..category = _category.text.trim()
        ..unit = _unit.text.trim()
        ..location = _location.text.trim()
        ..quantity = int.parse(_qty.text.trim())
        ..minQuantity = int.parse(_min.text.trim());
      store.update(p);
    } else {
      store.add(Product(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        barcode: barcode,
        name: _name.text.trim(),
        category: _category.text.trim(),
        unit: _unit.text.trim(),
        location: _location.text.trim(),
        quantity: int.parse(_qty.text.trim()),
        minQuantity: int.parse(_min.text.trim()),
      ));
    }
    Navigator.of(context).pop();
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool readOnly = false,
    TextInputType? keyboardType,
    String? error,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            filled: true,
            fillColor: error != null
                ? AppColors.errorFill
                : readOnly
                    ? AppColors.fieldGrey
                    : AppColors.fieldLight,
            errorText: error,
            suffixIcon: suffix,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: _noBorder,
            enabledBorder: _noBorder,
            errorBorder: _noBorder,
            focusedErrorBorder: _noBorder,
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.saveBlue),
              borderRadius: BorderRadius.zero,
            ),
          ),
        ),
      ],
    );
  }

  Widget _twoColumns(Widget left, Widget right) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 20),
          Expanded(child: right),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ürünü düzenle' : 'Yeni ürün',
            style: const TextStyle(fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          _field(
            'Barkod',
            _barcode,
            readOnly: _isEdit,
            error: _show(() => _required(_barcode)),
            suffix: _isEdit
                ? null
                : IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: _scanBarcode,
                  ),
          ),
          const SizedBox(height: 20),
          _field('Ürün Adı', _name, error: _show(() => _required(_name))),
          const SizedBox(height: 20),
          _field('Kategori', _category),
          const SizedBox(height: 20),
          _twoColumns(
            _field('Birim', _unit, error: _show(() => _required(_unit))),
            _field('Raf', _location),
          ),
          const SizedBox(height: 20),
          _twoColumns(
            _field('Miktar', _qty,
                keyboardType: TextInputType.number,
                error: _show(() => _number(_qty))),
            _field('Minimum Stok', _min,
                keyboardType: TextInputType.number,
                error: _show(() => _number(_min))),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.dark,
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(),
              padding: const EdgeInsets.symmetric(vertical: 18),
            ),
            child: Text(_isEdit ? 'Güncelle' : 'Kaydet',
                style: const TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
