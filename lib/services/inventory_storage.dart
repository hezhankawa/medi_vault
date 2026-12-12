import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import '../models/medical_item.dart';

class InventoryStorage {
  // خەزنکردنی کاتی بۆ کاتی کارکردن لەسەر وێب (Chrome)
  static List<MedicalItem>? _webMemoryItems;

  Future<File> get _storageFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/medi_vault_inventory.json');
  }

  Future<List<MedicalItem>> readItems() async {
    if (kIsWeb) {
      return List<MedicalItem>.from(_webMemoryItems ?? []);
    }
    try {
      final file = await _storageFile;
      if (!await file.exists()) return [];
      final raw = await file.readAsString();
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => MedicalItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeItems(List<MedicalItem> items) async {
    if (kIsWeb) {
      _webMemoryItems = List<MedicalItem>.from(items);
      return;
    }
    try {
      final file = await _storageFile;
      final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
      await file.writeAsString(encoded);
    } catch (_) {}
  }
}