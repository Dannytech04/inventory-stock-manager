import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:inventory_stock_manager/main.dart';
import 'package:inventory_stock_manager/models/product.dart';
import 'package:inventory_stock_manager/models/stock_movement.dart';
import 'package:inventory_stock_manager/providers/inventory_provider.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final dbPath = await getDatabasesPath();
    await deleteDatabase(join(dbPath, 'dizzzy_inventory_manager.db'));
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'isDarkMode': true,
      'currencySymbol': '₦',
    });
  });

  test('Product computes profit margins, stock valuation, and low-stock flags',
      () {
    const item = Product(
      sku: 'INV-201',
      barcodeOrSerial: '978020137962',
      name: 'Kingston 16GB DDR4 RAM',
      category: 'Spare Parts',
      costPrice: 20000,
      sellingPrice: 25000,
      quantityInStock: 2,
      reorderLevel: 3,
      updatedAt: '2026-12-05',
    );

    expect(item.unitProfit, 5000);
    expect(item.profitMarginPercent, 20.0);
    expect(item.totalCostValue, 40000);
    expect(item.totalRetailValue, 50000);
    expect(item.isLowStock, true);
    expect(item.isOutOfStock, false);
  });

  test(
      'InventoryProvider initializes seeded SQLite data, barcode search, and valuation',
      () async {
    final provider = InventoryProvider();
    await provider.initialize(seedDemoIfEmpty: true);

    expect(provider.allProducts.length, 3);
    expect(provider.allMovements.length, 3);
    expect(provider.totalUnitsInStock, 11);
    expect(provider.lowStockCount, 1);

    // Search by barcode/serial number
    provider.setSearchQuery('IP13P-OLED-9921');
    expect(provider.filteredProducts.length, 1);
    expect(provider.filteredProducts.first.sku, 'INV-102');
    provider.setSearchQuery('');
  });

  test('Atomic stock adjustments update quantity and log audit movements',
      () async {
    final provider = InventoryProvider();
    await provider.initialize(seedDemoIfEmpty: false);

    final ssd = provider.allProducts.firstWhere((p) => p.sku == 'INV-101');
    expect(ssd.quantityInStock, 6);

    await provider.adjustStock(
      product: ssd,
      movementType: StockMovement.typeOut,
      quantityChange: 2,
      unitPrice: 52000,
      referenceNote: 'Workshop installation',
    );

    final updatedSsd =
        provider.allProducts.firstWhere((p) => p.sku == 'INV-101');
    expect(updatedSsd.quantityInStock, 4);
    expect(
      provider.allMovements
          .any((m) => m.referenceNote == 'Workshop installation'),
      true,
    );
  });

  testWidgets('Dashboard renders inventory metrics and opens product detail',
      (WidgetTester tester) async {
    final provider = InventoryProvider();
    await provider.initialize(seedDemoIfEmpty: true);

    await tester.pumpWidget(InventoryManagerApp(provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('DIZZZY Inventory'), findsOneWidget);
    expect(find.text('Low-Stock Attention Needed'), findsOneWidget);

    await tester.tap(find.textContaining('INV-102'));
    await tester.pumpAndSettle();

    expect(find.text('Stock & Valuation'), findsOneWidget);
    expect(find.text('IP13P-OLED-9921'), findsOneWidget);
  });
}