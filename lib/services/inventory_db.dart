import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';

class InventoryDb {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dizzzy_inventory_manager.db');

    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sku TEXT NOT NULL,
            barcode_or_serial TEXT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            supplier TEXT,
            cost_price REAL NOT NULL,
            selling_price REAL NOT NULL,
            quantity_in_stock INTEGER NOT NULL,
            reorder_level INTEGER NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE stock_movements (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL,
            movement_type TEXT NOT NULL,
            quantity_change INTEGER NOT NULL,
            unit_price REAL NOT NULL,
            reference_note TEXT,
            created_at TEXT NOT NULL,
            FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _database!;
  }

  // --- Product CRUD ---

  static Future<int> insertProduct(Product product) async {
    final db = await database;
    return db.insert('products', product.toMap());
  }

  static Future<int> updateProduct(Product product) async {
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  static Future<int> deleteProduct(int id) async {
    final db = await database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Product>> getAllProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'name ASC');
    return rows.map((row) => Product.fromMap(row)).toList();
  }

  // --- Atomic Stock Movement Transaction ---

  static Future<void> recordStockMovement({
    required Product product,
    required String movementType,
    required int quantityChange,
    required double unitPrice,
    String referenceNote = '',
  }) async {
    if (product.id == null || quantityChange <= 0) return;
    final db = await database;
    final today = DateTime.now().toIso8601String().split('T').first;

    final updatedQty = movementType == StockMovement.typeIn
        ? product.quantityInStock + quantityChange
        : (product.quantityInStock - quantityChange).clamp(0, 9999999);

    await db.transaction((txn) async {
      await txn.update(
        'products',
        {
          'quantity_in_stock': updatedQty,
          'updated_at': today,
        },
        where: 'id = ?',
        whereArgs: [product.id],
      );

      await txn.insert('stock_movements', {
        'product_id': product.id,
        'movement_type': movementType,
        'quantity_change': quantityChange,
        'unit_price': unitPrice,
        'reference_note': referenceNote.trim(),
        'created_at': today,
      });
    });
  }

  static Future<List<StockMovement>> getAllMovementsWithProducts() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        m.*,
        p.sku AS product_sku,
        p.barcode_or_serial AS product_barcode_or_serial,
        p.name AS product_name
      FROM stock_movements m
      INNER JOIN products p ON m.product_id = p.id
      ORDER BY m.id DESC
    ''');
    return rows.map((row) => StockMovement.fromMap(row)).toList();
  }

  // --- Initial Demo Inventory Seed ---

  static Future<void> seedSampleDataIfEmpty() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM products'),
        ) ??
        0;
    if (count > 0) return;

    final today = DateTime.now().toIso8601String().split('T').first;

    final ssdId = await insertProduct(Product(
      sku: 'INV-101',
      barcodeOrSerial: '887276492014',
      name: 'Samsung 512GB NVMe M.2 SSD',
      category: 'Spare Parts',
      supplier: 'Computer Village Wholesale',
      costPrice: 38000,
      sellingPrice: 52000,
      quantityInStock: 6,
      reorderLevel: 3,
      updatedAt: today,
    ));

    final screenId = await insertProduct(Product(
      sku: 'INV-102',
      barcodeOrSerial: 'IP13P-OLED-9921',
      name: 'iPhone 13 Pro OLED Display Assembly',
      category: 'Spare Parts',
      supplier: 'Prime Mobile Parts Ltd',
      costPrice: 68000,
      sellingPrice: 88000,
      quantityInStock: 2,
      reorderLevel: 3,
      updatedAt: today,
    ));

    final laptopId = await insertProduct(Product(
      sku: 'INV-103',
      barcodeOrSerial: '5CG9421KLM',
      name: 'HP EliteBook 840 G6 (16GB / 512GB)',
      category: 'Laptops',
      supplier: 'UK Direct Tech Imports',
      costPrice: 310000,
      sellingPrice: 375000,
      quantityInStock: 3,
      reorderLevel: 2,
      updatedAt: today,
    ));

    await db.insert('stock_movements', {
      'product_id': ssdId,
      'movement_type': StockMovement.typeIn,
      'quantity_change': 6,
      'unit_price': 38000,
      'reference_note': 'Initial stock batch',
      'created_at': today,
    });

    await db.insert('stock_movements', {
      'product_id': screenId,
      'movement_type': StockMovement.typeOut,
      'quantity_change': 1,
      'unit_price': 88000,
      'reference_note': 'Repair ticket DT-1002',
      'created_at': today,
    });

    await db.insert('stock_movements', {
      'product_id': laptopId,
      'movement_type': StockMovement.typeIn,
      'quantity_change': 3,
      'unit_price': 310000,
      'reference_note': 'New shipment arrival',
      'created_at': today,
    });
  }
}