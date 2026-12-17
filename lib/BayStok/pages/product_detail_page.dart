import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_colors.dart';
import '../models/product.dart';
import '../services/product_store.dart';
import '../widgets/warning_banner.dart';
import 'product_form_page.dart';

/// Ürün detayı: bilgiler, eksik ürün uyarısı, sayılan miktar ve kaydet
class ProductDetailPage extends StatefulWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _store = ProductStore.instance;
  late final TextEditingController _countCtrl;

  @override
  void initState() {
    super.initState();
    _countCtrl = TextEditingController(text: '${widget.product.quantity}');
  }

  @override
  void dispose() {
    _countCtrl.dispose();
    super.dispose();
  }

  void _step(int delta) {
    final current = int.tryParse(_countCtrl.text) ?? 0;
    final next = (current + delta).clamp(0, 1000000);
    setState(() => _countCtrl.text = '$next');
  }

  void _save() {
    final n = int.tryParse(_countCtrl.text.trim());
    if (n == null || n < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Geçerli bir miktar girin')));
      return;
    }
    _store.setQuantity(widget.product, n);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Sayım kaydedildi')));
  }

  Future<void> _openEdit() async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProductFormPage(product: widget.product)));
    if (mounted) {
      setState(() => _countCtrl.text = '${widget.product.quantity}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final p = widget.product;
        return Scaffold(
          appBar: AppBar(
            title: Text(p.name, style: const TextStyle(fontSize: 22)),
            actions: [
              IconButton(
                tooltip: 'Düzenle',
                icon: const Icon(Icons.edit_outlined),
                onPressed: _openEdit,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (p.isLowStock)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: WarningBanner(
                      text: 'Eksik ürün. Stok minimum seviyesinin altında.'),
                ),
              _InfoRow('Barkod', p.barcode),
              _InfoRow('Ürün Adı', p.name),
              _InfoRow('Kategori', p.category.isEmpty ? '-' : p.category),
              _InfoRow('Konum', p.location.isEmpty ? '-' : p.location),
              _InfoRow('Birim', p.unit),
              _InfoRow('Minimum stok', '${p.minQuantity}'),
              const SizedBox(height: 48),
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text('Sayılan miktar', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.fieldGrey,
                      foregroundColor: Colors.black,
                    ),
                    iconSize: 28,
                    icon: const Icon(Icons.remove),
                    onPressed: () => _step(-1),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _countCtrl,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 22),
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppColors.fieldGrey,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.fieldGrey,
                      foregroundColor: Colors.black,
                    ),
                    iconSize: 28,
                    icon: const Icon(Icons.add),
                    onPressed: () => _step(1),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: SizedBox(
                  width: 160,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.saveBlue,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Kaydet', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black54)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
