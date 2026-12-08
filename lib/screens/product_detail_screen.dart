import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../providers/inventory_provider.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final InventoryProvider provider;
  final int productId;

  const ProductDetailScreen({
    super.key,
    required this.provider,
    required this.productId,
  });

  Future<void> _showStockMovementDialog(
    BuildContext context,
    Product product,
    String movementType,
  ) async {
    final isStockIn = movementType == StockMovement.typeIn;
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController(
      text: (isStockIn ? product.costPrice : product.sellingPrice)
          .toStringAsFixed(0),
    );
    final noteCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isStockIn ? 'Record Stock IN' : 'Record Stock OUT'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${product.sku} • ${product.name}\nCurrent Stock: ${product.quantityInStock} units',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = int.tryParse((v ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter quantity > 0';
                  }
                  if (!isStockIn && parsed > product.quantityInStock) {
                    return 'Exceeds stock (${product.quantityInStock})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: isStockIn
                      ? 'Unit Cost (${provider.currencySymbol}) *'
                      : 'Unit Selling Price (${provider.currencySymbol}) *',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if (double.tryParse((v ?? '').trim()) == null) {
                    return 'Invalid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reference Note (e.g. Ticket DT-1002)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: Text(isStockIn ? 'Add Stock' : 'Deduct Stock'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.adjustStock(
        product: product,
        movementType: movementType,
        quantityChange: int.parse(qtyCtrl.text.trim()),
        unitPrice: double.parse(priceCtrl.text.trim()),
        referenceNote: noteCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final match = provider.allProducts.where((p) => p.id == productId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Details')),
            body: const Center(child: Text('Product no longer exists.')),
          );
        }

        final product = match.first;
        final curr = provider.currencySymbol;
        final theme = Theme.of(context);
        final itemMovements = provider.allMovements
            .where((m) => m.productId == product.id)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text('${product.sku} • ${product.name}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Edit Product',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductFormScreen(
                        provider: provider,
                        existingProduct: product,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete Product',
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Inventory Item?'),
                      content: Text(
                        'Remove ${product.name} (${product.sku}) and its ${itemMovements.length} stock movement log(s)?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await provider.deleteProduct(product.id!);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showStockMovementDialog(
                        context,
                        product,
                        StockMovement.typeIn,
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Stock IN'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: product.quantityInStock > 0
                          ? () => _showStockMovementDialog(
                                context,
                                product,
                                StockMovement.typeOut,
                              )
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      label: const Text('Stock OUT'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock & Valuation',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      _row(
                        'Quantity In Stock',
                        '${product.quantityInStock} units',
                        valueColor:
                            product.isLowStock ? Colors.orange : Colors.green,
                      ),
                      _row('Reorder Threshold', '${product.reorderLevel} units'),
                      _row('Unit Cost Price',
                          '$curr${product.costPrice.toStringAsFixed(2)}'),
                      _row('Unit Selling Price',
                          '$curr${product.sellingPrice.toStringAsFixed(2)}'),
                      _row(
                        'Unit Profit Margin',
                        '$curr${product.unitProfit.toStringAsFixed(2)} (${product.profitMarginPercent.toStringAsFixed(1)}%)',
                        valueColor: Colors.green,
                      ),
                      _row('Total Stock Retail Value',
                          '$curr${product.totalRetailValue.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Specifications',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      _row('SKU', product.sku),
                      if (product.barcodeOrSerial.isNotEmpty)
                        _row('Barcode / Serial', product.barcodeOrSerial),
                      _row('Category', product.category),
                      if (product.supplier.isNotEmpty)
                        _row('Supplier', product.supplier),
                      _row('Last Updated', product.updatedAt),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Stock Movement History (${itemMovements.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              if (itemMovements.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No stock movements logged yet.')),
                  ),
                )
              else
                ...itemMovements.map((m) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: m.isStockIn
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.orange.withValues(alpha: 0.15),
                          child: Icon(
                            m.isStockIn
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: m.isStockIn ? Colors.green : Colors.orange,
                          ),
                        ),
                        title: Text(
                          '${m.isStockIn ? '+' : '-'}${m.quantityChange} units @ $curr${m.unitPrice.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${m.createdAt}${m.referenceNote.isNotEmpty ? ' • ${m.referenceNote}' : ''}',
                        ),
                        trailing: Text(
                          '$curr${m.totalAmount.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}