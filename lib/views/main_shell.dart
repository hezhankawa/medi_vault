import 'package:flutter/material.dart';
import '../models/medical_item.dart';
import '../services/auth_storage.dart';
import '../viewmodels/inventory_viewmodel.dart';
import 'analytics_tab.dart';
import 'inventory_tab.dart';
import 'login_screen.dart';
import 'widgets/item_editor_sheet.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final InventoryViewModel _viewModel = InventoryViewModel();
  final AuthStorage _authStorage = AuthStorage();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _viewModel.initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await _authStorage.setLoggedIn(false);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openEditor([MedicalItem? item]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ItemEditorSheet(
        existing: item,
        onSave: ({
          required String name,
          required String batchNumber,
          required MedicalCategory category,
          required int quantity,
          required int minThreshold,
          required DateTime expiryDate,
        }) {
          _viewModel.saveItem(
            existingId: item?.id,
            name: name,
            batchNumber: batchNumber,
            category: category,
            quantity: quantity,
            minThreshold: minThreshold,
            expiryDate: expiryDate,
          );
        },
      ),
    );
  }

  Future<void> _deleteItem(MedicalItem item) async {
    final removed = await _viewModel.deleteItem(item.id);
    if (removed != null && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed "${removed.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _viewModel.restoreItem(removed),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        if (_viewModel.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('MediVault', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              Icon(Icons.local_pharmacy_outlined, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: _tabIndex == 0
              ? AnalyticsTab(viewModel: _viewModel)
              : InventoryTab(
                  viewModel: _viewModel,
                  onEdit: _openEditor,
                  onDelete: _deleteItem,
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            label: const Text('Add Supply'),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Inventory',
              ),
            ],
          ),
        );
      },
    );
  }
}