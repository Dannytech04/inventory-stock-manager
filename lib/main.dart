import 'package:material_ui/material_ui.dart';
import 'providers/inventory_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/movements_screen.dart';
import 'screens/product_form_screen.dart';
import 'screens/products_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = InventoryProvider();
  await provider.initialize();
  runApp(InventoryManagerApp(provider: provider));
}

class InventoryManagerApp extends StatelessWidget {
  final InventoryProvider provider;

  const InventoryManagerApp({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        return MaterialApp(
          title: 'DIZZZY Inventory & Stock Manager',
          debugShowCheckedModeBanner: false,
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF0D9488),
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF2DD4BF),
            brightness: Brightness.dark,
          ),
          home: MainShell(provider: provider),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final InventoryProvider provider;

  const MainShell({super.key, required this.provider});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(provider: widget.provider),
      ProductsScreen(provider: widget.provider),
      MovementsScreen(provider: widget.provider),
    ];

    const titles = [
      'DIZZZY Inventory',
      'Stock Catalog',
      'Movement Audit Log',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          TextButton(
            onPressed: () {
              final next = widget.provider.currencySymbol == '₦' ? '\$' : '₦';
              widget.provider.setCurrencySymbol(next);
            },
            child: Text(
              widget.provider.currencySymbol,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: Icon(
              widget.provider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () =>
                widget.provider.toggleDarkMode(!widget.provider.isDarkMode),
          ),
        ],
      ),
      body: screens[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductFormScreen(provider: widget.provider),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Catalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_vert_circle_outlined),
            selectedIcon: Icon(Icons.swap_vert_circle),
            label: 'Movements',
          ),
        ],
      ),
    );
  }
}