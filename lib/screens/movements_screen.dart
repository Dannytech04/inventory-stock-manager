import 'package:material_ui/material_ui.dart';
import '../models/stock_movement.dart';
import '../providers/inventory_provider.dart';

class MovementsScreen extends StatefulWidget {
  final InventoryProvider provider;

  const MovementsScreen({super.key, required this.provider});

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen> {
  String _typeFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final curr = widget.provider.currencySymbol;
    final movements = widget.provider.allMovements.where((m) {
      if (_typeFilter == 'ALL') return true;
      return m.movementType == _typeFilter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: ['ALL', StockMovement.typeIn, StockMovement.typeOut]
                .map((type) {
              final label = switch (type) {
                'IN' => 'Stock IN',
                'OUT' => 'Stock OUT',
                _ => 'All Movements',
              };
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: _typeFilter == type,
                  onSelected: (_) => setState(() => _typeFilter = type),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: movements.isEmpty
              ? const Center(child: Text('No stock movements recorded yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: movements.length,
                  itemBuilder: (context, index) {
                    final m = movements[index];
                    return Card(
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
                          '${m.productSku} • ${m.productName}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${m.isStockIn ? '+' : '-'}${m.quantityChange} units @ $curr${m.unitPrice.toStringAsFixed(0)} • ${m.createdAt}'
                          '${m.referenceNote.isNotEmpty ? '\nNote: ${m.referenceNote}' : ''}',
                        ),
                        isThreeLine: m.referenceNote.isNotEmpty,
                        trailing: Text(
                          '$curr${m.totalAmount.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}