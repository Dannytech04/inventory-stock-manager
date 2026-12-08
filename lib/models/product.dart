class Product {
  static const List<String> categories = [
    'Laptops',
    'Smartphones',
    'Spare Parts',
    'Accessories',
    'Software / Tools',
  ];

  final int? id;
  final String sku;
  final String barcodeOrSerial;
  final String name;
  final String category;
  final String supplier;
  final double costPrice;
  final double sellingPrice;
  final int quantityInStock;
  final int reorderLevel;
  final String updatedAt;

  const Product({
    this.id,
    required this.sku,
    this.barcodeOrSerial = '',
    required this.name,
    required this.category,
    this.supplier = '',
    required this.costPrice,
    required this.sellingPrice,
    required this.quantityInStock,
    required this.reorderLevel,
    required this.updatedAt,
  });

  double get unitProfit => sellingPrice - costPrice;

  double get profitMarginPercent =>
      sellingPrice > 0 ? ((sellingPrice - costPrice) / sellingPrice) * 100 : 0.0;

  double get totalCostValue => costPrice * quantityInStock;

  double get totalRetailValue => sellingPrice * quantityInStock;

  bool get isOutOfStock => quantityInStock <= 0;

  bool get isLowStock => quantityInStock <= reorderLevel;

  Product copyWith({
    int? id,
    String? sku,
    String? barcodeOrSerial,
    String? name,
    String? category,
    String? supplier,
    double? costPrice,
    double? sellingPrice,
    int? quantityInStock,
    int? reorderLevel,
    String? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      barcodeOrSerial: barcodeOrSerial ?? this.barcodeOrSerial,
      name: name ?? this.name,
      category: category ?? this.category,
      supplier: supplier ?? this.supplier,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantityInStock: quantityInStock ?? this.quantityInStock,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      sku: map['sku']?.toString() ?? '',
      barcodeOrSerial: map['barcode_or_serial']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      category: map['category']?.toString() ?? categories.first,
      supplier: map['supplier']?.toString() ?? '',
      costPrice: (map['cost_price'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (map['selling_price'] as num?)?.toDouble() ?? 0.0,
      quantityInStock: (map['quantity_in_stock'] as num?)?.toInt() ?? 0,
      reorderLevel: (map['reorder_level'] as num?)?.toInt() ?? 0,
      updatedAt: map['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'sku': sku,
      'barcode_or_serial': barcodeOrSerial,
      'name': name,
      'category': category,
      'supplier': supplier,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'quantity_in_stock': quantityInStock,
      'reorder_level': reorderLevel,
      'updated_at': updatedAt,
    };
  }
}