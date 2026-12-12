import 'package:flutter/foundation.dart';
import '../models/medical_item.dart';
import '../services/inventory_storage.dart';

class InventoryViewModel extends ChangeNotifier {
  final InventoryStorage _storage = InventoryStorage();

  List<MedicalItem> _items = [];
  String _searchQuery = '';
  StockAlertStatus? _statusFilter;
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  StockAlertStatus? get statusFilter => _statusFilter;
  List<MedicalItem> get allItems => List.unmodifiable(_items);

  List<MedicalItem> get filteredItems {
    final q = _searchQuery.toLowerCase().trim();
    return _items.where((item) {
      final matchesStatus = _statusFilter == null || item.status == _statusFilter;
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.batchNumber.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  int countByStatus(StockAlertStatus status) =>
      _items.where((i) => i.status == status).length;

  int get totalUnits => _items.fold(0, (sum, i) => sum + i.quantity);

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final loaded = await _storage.readItems();
    if (loaded.isEmpty) {
      _items = [
        MedicalItem(
          id: '1',
          name: 'Glucose Reagent Kit',
          batchNumber: 'BCH-2026-A1',
          category: MedicalCategory.diagnostics,
          quantity: 42,
          minThreshold: 15,
          expiryDate: DateTime.now().add(const Duration(days: 140)),
        ),
        MedicalItem(
          id: '2',
          name: 'Sterile Nitrile Gloves (Box)',
          batchNumber: 'BCH-2026-G4',
          category: MedicalCategory.consumables,
          quantity: 8,
          minThreshold: 12,
          expiryDate: DateTime.now().add(const Duration(days: 220)),
        ),
        MedicalItem(
          id: '3',
          name: 'Amoxicillin 500mg',
          batchNumber: 'BCH-2025-M9',
          category: MedicalCategory.medication,
          quantity: 25,
          minThreshold: 10,
          expiryDate: DateTime.now().add(const Duration(days: 18)),
        ),
        MedicalItem(
          id: '4',
          name: 'Digital Pulse Oximeter',
          batchNumber: 'EQP-902',
          category: MedicalCategory.equipment,
          quantity: 14,
          minThreshold: 5,
          expiryDate: DateTime.now().add(const Duration(days: 600)),
        ),
      ];
      await _storage.writeItems(_items);
    } else {
      _items = loaded;
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(StockAlertStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> adjustQuantity(String id, int delta) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return;
    final current = _items[index];
    final updatedQty = (current.quantity + delta).clamp(0, 99999);
    _items[index] = current.copyWith(quantity: updatedQty);
    notifyListeners();
    await _storage.writeItems(_items);
  }

  Future<void> saveItem({
    String? existingId,
    required String name,
    required String batchNumber,
    required MedicalCategory category,
    required int quantity,
    required int minThreshold,
    required DateTime expiryDate,
  }) async {
    if (existingId != null) {
      final index = _items.indexWhere((i) => i.id == existingId);
      if (index != -1) {
        _items[index] = _items[index].copyWith(
          name: name,
          batchNumber: batchNumber,
          category: category,
          quantity: quantity,
          minThreshold: minThreshold,
          expiryDate: expiryDate,
        );
      }
    } else {
      _items.insert(
        0,
        MedicalItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          batchNumber: batchNumber,
          category: category,
          quantity: quantity,
          minThreshold: minThreshold,
          expiryDate: expiryDate,
        ),
      );
    }
    notifyListeners();
    await _storage.writeItems(_items);
  }

  Future<MedicalItem?> deleteItem(String id) async {
    final index = _items.indexWhere((i) => i.id == id);
    if (index == -1) return null;
    final removed = _items.removeAt(index);
    notifyListeners();
    await _storage.writeItems(_items);
    return removed;
  }

  Future<void> restoreItem(MedicalItem item) async {
    _items.insert(0, item);
    notifyListeners();
    await _storage.writeItems(_items);
  }
}
