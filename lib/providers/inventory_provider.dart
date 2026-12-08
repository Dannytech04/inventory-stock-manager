import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/inventory_db.dart';

class InventoryProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<StockMovement> _movements = [];
  bool _isLoading = false;
  bool _isDarkMode = true;
  String _currencySymbol = '₦';
  String _categoryFilter = 'ALL'; // ALL, LOW_STOCK, or Product.categories item
  String _searchQuery = '';

  List<Product> get allProducts => _products;
  List<StockMovement> get allMovements => _movements;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  String get currencySymbol => _currencySymbol;
  String get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;

  List<Product> get filteredProducts {
    return _products.where((product) {
      final matchesFilter = switch (_categoryFilter) {
        'ALL' => true,
        'LOW_STOCK' => product.isLowStock,
        _ => product.category == _categoryFilter,
      };
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          product.sku.toLowerCase().contains(q) ||
          product.barcodeOrSerial.toLowerCase().contains(q) ||
          product.name.toLowerCase().contains(q) ||
          product.supplier.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();

  int get totalUnitsInStock =>
      _products.fold(0, (sum, p) => sum + p.quantityInStock);

  int get lowStockCount => lowStockProducts.length;

  double get totalStockCostValue =>
      _products.fold(0.0, (sum, p) => sum + p.totalCostValue);

  double get totalStockRetailValue =>
      _products.fold(0.0, (sum, p) => sum + p.totalRetailValue);

  double get totalPotentialProfit =>
      totalStockRetailValue - totalStockCostValue;

  String generateNextSku() {
    final nextNum = 101 + _products.length;
    return 'INV-$nextNum';
  }

  Future<void> initialize({bool seedDemoIfEmpty = true}) async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    _currencySymbol = prefs.getString('currencySymbol') ?? '₦';

    if (seedDemoIfEmpty) {
      await InventoryDb.seedSampleDataIfEmpty();
    }
    await refreshData();
  }

  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();
    _products = await InventoryDb.getAllProducts();
    _movements = await InventoryDb.getAllMovementsWithProducts();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveProduct(Product product) async {
    if (product.id == null) {
      final newId = await InventoryDb.insertProduct(product);
      if (product.quantityInStock > 0) {
        final saved = product.copyWith(id: newId, quantityInStock: 0);
        await InventoryDb.recordStockMovement(
          product: saved,
          movementType: StockMovement.typeIn,
          quantityChange: product.quantityInStock,
          unitPrice: product.costPrice,
          referenceNote: 'Initial stock entry',
        );
      }
    } else {
      await InventoryDb.updateProduct(product);
    }
    await refreshData();
  }

  Future<void> deleteProduct(int productId) async {
    await InventoryDb.deleteProduct(productId);
    await refreshData();
  }

  Future<void> adjustStock({
    required Product product,
    required String movementType,
    required int quantityChange,
    required double unitPrice,
    String referenceNote = '',
  }) async {
    await InventoryDb.recordStockMovement(
      product: product,
      movementType: movementType,
      quantityChange: quantityChange,
      unitPrice: unitPrice,
      referenceNote: referenceNote,
    );
    await refreshData();
  }

  void setCategoryFilter(String filter) {
    _categoryFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    _currencySymbol = symbol;
    await prefs.setString('currencySymbol', symbol);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = value;
    await prefs.setBool('isDarkMode', value);
    notifyListeners();
  }
}