import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatelessWidget {
  final InventoryProvider provider;

  const ProductsScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final products = provider.filteredProducts;
    final curr = provider.currencySymbol;
    final filters = ['ALL', 'LOW_STOCK', ...Product.categories];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search SKU, barcode/serial, product, or supplier...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: provider.setSearchQuery,
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final label = filter == 'LOW_STOCK' ? 'Low Stock' : filter;
              return ChoiceChip(
                label: Text(label),
                selected: provider.categoryFilter == filter,
                onSelected: (_) => provider.setCategoryFilter(filter),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('No matching inventory items found.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final p = products[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          '${p.sku} • ${p.name}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${p.category}'
                          '${p.barcodeOrSerial.isNotEmpty ? ' • SN: ${p.barcodeOrSerial}' : ''}'
                          '\nSell: $curr${p.sellingPrice.toStringAsFixed(0)} • Margin: ${p.profitMarginPercent.toStringAsFixed(0)}%',
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${p.quantityInStock} in stock',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: p.isLowStock
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                            ),
                            Text(
                              p.isLowStock ? 'Low Stock' : 'Healthy',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(
                                provider: provider,
                                productId: p.id!,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}