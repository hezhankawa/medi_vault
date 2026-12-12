import 'package:flutter/material.dart';
import '../models/medical_item.dart';
import '../viewmodels/inventory_viewmodel.dart';
import 'widgets/medical_item_card.dart';

class InventoryTab extends StatelessWidget {
  final InventoryViewModel viewModel;
  final void Function(MedicalItem item) onEdit;
  final void Function(MedicalItem item) onDelete;

  const InventoryTab({
    super.key,
    required this.viewModel,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final items = viewModel.filteredItems;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          TextField(
            onChanged: viewModel.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search by name or batch number...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: viewModel.statusFilter == null,
                  onSelected: (_) => viewModel.setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                ...StockAlertStatus.values.map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(s.label),
                      selected: viewModel.statusFilter == s,
                      onSelected: (_) => viewModel.setStatusFilter(s),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('No medical items match your filter.'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 85),
                    itemCount: items.length,
                    itemBuilder: (_, index) {
                      final item = items[index];
                      return MedicalItemCard(
                        item: item,
                        onDecrease: () => viewModel.adjustQuantity(item.id, -1),
                        onIncrease: () => viewModel.adjustQuantity(item.id, 1),
                        onEdit: () => onEdit(item),
                        onDelete: () => onDelete(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
