class StockMovement {
  static const String typeIn = 'IN';
  static const String typeOut = 'OUT';

  final int? id;
  final int productId;
  final String movementType; // 'IN' or 'OUT'
  final int quantityChange;
  final double unitPrice;
  final String referenceNote;
  final String createdAt;

  // Joined product details
  final String productSku;
  final String productBarcodeOrSerial;
  final String productName;

  const StockMovement({
    this.id,
    required this.productId,
    required this.movementType,
    required this.quantityChange,
    required this.unitPrice,
    this.referenceNote = '',
    required this.createdAt,
    this.productSku = '',
    this.productBarcodeOrSerial = '',
    this.productName = '',
  });

  bool get isStockIn => movementType == typeIn;

  double get totalAmount => unitPrice * quantityChange;

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    return StockMovement(
      id: map['id'] as int?,
      productId: (map['product_id'] as num?)?.toInt() ?? 0,
      movementType: map['movement_type']?.toString() ?? typeIn,
      quantityChange: (map['quantity_change'] as num?)?.toInt() ?? 0,
      unitPrice: (map['unit_price'] as num?)?.toDouble() ?? 0.0,
      referenceNote: map['reference_note']?.toString() ?? '',
      createdAt: map['created_at']?.toString() ?? '',
      productSku: map['product_sku']?.toString() ?? '',
      productBarcodeOrSerial: map['product_barcode_or_serial']?.toString() ?? '',
      productName: map['product_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'movement_type': movementType,
      'quantity_change': quantityChange,
      'unit_price': unitPrice,
      'reference_note': referenceNote,
      'created_at': createdAt,
    };
  }
}