import 'package:material_ui/material_ui.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';

class ProductFormScreen extends StatefulWidget {
  final InventoryProvider provider;
  final Product? existingProduct;

  const ProductFormScreen({
    super.key,
    required this.provider,
    this.existingProduct,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _skuCtrl;
  late TextEditingController _barcodeCtrl;
  late TextEditingController _nameCtrl;
  late String _category;
  late TextEditingController _supplierCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _sellingCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _reorderCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProduct;
    _skuCtrl = TextEditingController(
      text: p?.sku ?? widget.provider.generateNextSku(),
    );
    _barcodeCtrl = TextEditingController(text: p?.barcodeOrSerial ?? '');
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _category = p?.category ?? Product.categories.first;
    _supplierCtrl = TextEditingController(text: p?.supplier ?? '');
    _costCtrl = TextEditingController(
      text: p != null ? p.costPrice.toStringAsFixed(0) : '',
    );
    _sellingCtrl = TextEditingController(
      text: p != null ? p.sellingPrice.toStringAsFixed(0) : '',
    );
    _qtyCtrl = TextEditingController(
      text: p != null ? '${p.quantityInStock}' : '1',
    );
    _reorderCtrl = TextEditingController(
      text: p != null ? '${p.reorderLevel}' : '3',
    );
  }

  @override
  void dispose() {
    _skuCtrl.dispose();
    _barcodeCtrl.dispose();
    _nameCtrl.dispose();
    _supplierCtrl.dispose();
    _costCtrl.dispose();
    _sellingCtrl.dispose();
    _qtyCtrl.dispose();
    _reorderCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final today = DateTime.now().toIso8601String().split('T').first;
    final cost = double.tryParse(_costCtrl.text.trim()) ?? 0.0;
    final selling = double.tryParse(_sellingCtrl.text.trim()) ?? 0.0;
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final reorder = int.tryParse(_reorderCtrl.text.trim()) ?? 0;

    final product = Product(
      id: widget.existingProduct?.id,
      sku: _skuCtrl.text.trim(),
      barcodeOrSerial: _barcodeCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      category: _category,
      supplier: _supplierCtrl.text.trim(),
      costPrice: cost,
      sellingPrice: selling,
      quantityInStock: qty,
      reorderLevel: reorder,
      updatedAt: today,
    );

    await widget.provider.saveProduct(product);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingProduct != null;
    final curr = widget.provider.currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit ${widget.existingProduct!.sku}' : 'Add Inventory Item',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Item Identification',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _skuCtrl,
                            decoration: const InputDecoration(
                              labelText: 'SKU Code *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _category,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items: Product.categories
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(
                                        c,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _category = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Product / Part Name *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter product name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _barcodeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Barcode / Serial / IMEI (Optional)',
                        prefixIcon: Icon(Icons.qr_code_2),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _supplierCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Supplier / Vendor (Optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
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
                      'Pricing & Stock Levels',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _costCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Cost Price ($curr) *',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(v.trim()) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _sellingCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Selling Price ($curr) *',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(v.trim()) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _qtyCtrl,
                            enabled: !isEditing,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: isEditing
                                  ? 'Stock (Use In/Out)'
                                  : 'Opening Stock *',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (int.tryParse(v.trim()) == null) {
                                return 'Whole number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _reorderCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Low-Stock Alert At *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (int.tryParse(v.trim()) == null) {
                                return 'Whole number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Save Changes' : 'Save Inventory Item'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}