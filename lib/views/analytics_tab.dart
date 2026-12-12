import 'package:flutter/material.dart';
import '../models/medical_item.dart';
import '../viewmodels/inventory_viewmodel.dart';
import 'widgets/status_donut_chart.dart';

class AnalyticsTab extends StatelessWidget {
  final InventoryViewModel viewModel;

  const AnalyticsTab({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final counts = {
      for (final status in StockAlertStatus.values)
        status: viewModel.countByStatus(status),
    };

    final urgentItems = viewModel.allItems
        .where((i) => i.status != StockAlertStatus.optimal)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatusDonutChart(
          counts: counts,
          totalItems: viewModel.allItems.length,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatBox(
                title: 'Total Units',
                value: '${viewModel.totalUnits}',
                icon: Icons.inventory_2_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatBox(
                title: 'Action Needed',
                value: '${urgentItems.length}',
                icon: Icons.warning_amber_rounded,
                color: Colors.deepOrange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Priority Alerts',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (urgentItems.isEmpty)
          const Card(
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('All supplies are within safe stock and expiration limits.'),
            ),
          )
        else
          ...urgentItems.map(
            (item) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              color: item.status.color.withValues(alpha: 0.1),
              child: ListTile(
                leading: Icon(Icons.error_outline, color: item.status.color),
                title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  item.status == StockAlertStatus.lowStock
                      ? 'Only ${item.quantity} left (Minimum: ${item.minThreshold})'
                      : 'Expires in ${item.daysUntilExpiry} days',
                ),
                trailing: Text(
                  item.status.label,
                  style: TextStyle(color: item.status.color, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatBox({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Theme.of(context).dividerColor.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
