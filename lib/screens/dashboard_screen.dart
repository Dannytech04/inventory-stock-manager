import 'package:material_ui/material_ui.dart';
import '../providers/inventory_provider.dart';
import 'product_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final InventoryProvider provider;

  const DashboardScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final curr = provider.currencySymbol;
    final lowStock = provider.lowStockProducts;
    final recentMovements = provider.allMovements.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                context,
                title: 'Total Units',
                value: '${provider.totalUnitsInStock}',
                subtitle: '${provider.allProducts.length} active SKUs',
                icon: Icons.inventory_2_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                context,
                title: 'Low-Stock Alerts',
                value: '${provider.lowStockCount}',
                subtitle: provider.lowStockCount == 0
                    ? 'All levels healthy'
                    : 'Items need restock',
                icon: Icons.warning_amber_rounded,
                valueColor:
                    provider.lowStockCount > 0 ? Colors.orange : Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                context,
                title: 'Stock Cost Value',
                value: '$curr${provider.totalStockCostValue.toStringAsFixed(0)}',
                subtitle: 'Capital invested',
                icon: Icons.account_balance_wallet_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                context,
                title: 'Retail Valuation',
                value:
                    '$curr${provider.totalStockRetailValue.toStringAsFixed(0)}',
                subtitle:
                    'Est. profit: $curr${provider.totalPotentialProfit.toStringAsFixed(0)}',
                icon: Icons.trending_up,
                valueColor: Colors.green,
              ),
            ),
          ],
        ),
        if (lowStock.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            'Low-Stock Attention Needed',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(height: 8),
          ...lowStock.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x33FF9800),
                    child: Icon(Icons.priority_high, color: Colors.orange),
                  ),
                  title: Text(
                    '${p.sku} • ${p.name}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Remaining: ${p.quantityInStock} (Reorder at ${p.reorderLevel})',
                  ),
                  trailing: const Icon(Icons.chevron_right),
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
              )),
        ],
        const SizedBox(height: 20),
        Text(
          'Recent Stock Movements',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (recentMovements.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text('No stock movements yet. Tap + Add Item to begin.'),
              ),
            ),
          )
        else
          ...recentMovements.map((m) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: m.isStockIn
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.orange.withValues(alpha: 0.15),
                    child: Icon(
                      m.isStockIn ? Icons.south_west : Icons.north_east,
                      size: 18,
                      color: m.isStockIn ? Colors.green : Colors.orange,
                    ),
                  ),
                  title: Text(
                    '${m.productSku} • ${m.productName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${m.movementType}: ${m.quantityChange} units • ${m.createdAt}',
                  ),
                  trailing: Text(
                    '$curr${m.totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              )),
      ],
    );
  }

  Widget _metricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(icon, size: 18, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}