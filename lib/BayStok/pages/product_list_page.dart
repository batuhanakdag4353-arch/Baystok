import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../models/product.dart';
import '../services/product_store.dart';
import '../widgets/warning_banner.dart';
import 'barcode_scan_page.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

/// Ürün listesi: arama, eksik ürün uyarısı, barkod okut
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _store = ProductStore.instance;
  final _searchCtrl = TextEditingController();
  String _query = '';
  bool _onlyLow = false; // uyarı bandına tıklanınca sadece eksik ürünler

  Future<void> _scan() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScanPage()),
    );
    if (code == null || !mounted) return;

    final product = _store.findByBarcode(code);
    if (product != null) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ProductDetailPage(product: product)));
      return;
    }

    final add = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ürün bulunamadı'),
        content: Text('"$code" barkodlu ürün kayıtlı değil. Eklensin mi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hayır')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ekle')),
        ],
      ),
    );
    if (add == true && mounted) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ProductFormPage(initialBarcode: code)));
    }
  }

  Future<bool> _confirmDelete(Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ürünü sil'),
        content: Text('"${p.name}" silinsin mi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Vazgeç')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sil')),
        ],
      ),
    );
    return ok == true;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final low = _store.lowStockCount;
        final onlyLow = _onlyLow && low > 0;
        final products = _store.search(_query, onlyLow: onlyLow);

        return Scaffold(
          appBar: AppBar(
            title: const Text('BayStok', style: TextStyle(fontSize: 22)),
            actions: [
              IconButton(
                tooltip: 'Ürün ekle',
                icon: const Icon(Icons.add),
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProductFormPage())),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _scan,
            backgroundColor: AppColors.actionBlue,
            foregroundColor: Colors.black,
            elevation: 0,
            shape: const RoundedRectangleBorder(),
            label: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Barkod okut', style: TextStyle(fontSize: 24)),
            ),
          ),
          body: Column(
            children: [
              // Arama
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _searchCtrl,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'Ürün adı, barkod veya kategori ara',
                    filled: true,
                    fillColor: AppColors.fieldGrey,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    border: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.zero,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              // Eksik ürün uyarısı
              if (low > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: WarningBanner(
                    text: '$low üründe stok eksik. Detay için tıklayınız.',
                    showClose: onlyLow,
                    onTap: () => setState(() => _onlyLow = !_onlyLow),
                  ),
                ),
              // Ürün listesi
              Expanded(
                child: products.isEmpty
                    ? const Center(child: Text('Ürün bulunamadı'))
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: products.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, color: Colors.black54),
                        itemBuilder: (context, i) {
                          final p = products[i];
                          return Dismissible(
                            key: ValueKey(p.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) => _confirmDelete(p),
                            onDismissed: (_) => _store.remove(p),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                              leading: CircleAvatar(
                                radius: 28,
                                backgroundColor: p.isLowStock
                                    ? AppColors.lowRed
                                    : AppColors.okGreen,
                              ),
                              title: Text(p.name,
                                  style: const TextStyle(fontSize: 20)),
                              subtitle: Text('${p.category} · ${p.barcode}'),
                              trailing: Text(p.quantityLabel,
                                  style: const TextStyle(fontSize: 18)),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailPage(product: p)),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
