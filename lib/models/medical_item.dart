import 'package:flutter/material.dart';

enum MedicalCategory {
  medication('Medication', Icons.medication_outlined, Color(0xFF0277BD)),
  diagnostics('Diagnostics', Icons.biotech_outlined, Color(0xFF6A1B9A)),
  consumables('Consumables', Icons.medical_services_outlined, Color(0xFF00838F)),
  equipment('Equipment', Icons.monitor_heart_outlined, Color(0xFF2E7D32));

  final String label;
  final IconData icon;
  final Color color;

  const MedicalCategory(this.label, this.icon, this.color);
}

enum StockAlertStatus {
  optimal('Optimal', Color(0xFF2E7D32)),
  lowStock('Low Stock', Color(0xFFEF6C00)),
  expiringSoon('Expiring Soon', Color(0xFFD84315)),
  expired('Expired', Color(0xFFC62828));

  final String label;
  final Color color;

  const StockAlertStatus(this.label, this.color);
}

class MedicalItem {
  final String id;
  final String name;
  final String batchNumber;
  final MedicalCategory category;
  final int quantity;
  final int minThreshold;
  final DateTime expiryDate;

  const MedicalItem({
    required this.id,
    required this.name,
    required this.batchNumber,
    required this.category,
    required this.quantity,
    required this.minThreshold,
    required this.expiryDate,
  });

  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  StockAlertStatus get status {
    if (daysUntilExpiry < 0) return StockAlertStatus.expired;
    if (daysUntilExpiry <= 30) return StockAlertStatus.expiringSoon;
    if (quantity <= minThreshold) return StockAlertStatus.lowStock;
    return StockAlertStatus.optimal;
  }

  MedicalItem copyWith({
    String? name,
    String? batchNumber,
    MedicalCategory? category,
    int? quantity,
    int? minThreshold,
    DateTime? expiryDate,
  }) {
    return MedicalItem(
      id: id,
      name: name ?? this.name,
      batchNumber: batchNumber ?? this.batchNumber,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      minThreshold: minThreshold ?? this.minThreshold,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'batchNumber': batchNumber,
        'category': category.name,
        'quantity': quantity,
        'minThreshold': minThreshold,
        'expiryDate': expiryDate.toIso8601String(),
      };

  factory MedicalItem.fromJson(Map<String, dynamic> json) {
    return MedicalItem(
      id: json['id'] as String,
      name: json['name'] as String,
      batchNumber: json['batchNumber'] as String,
      category: MedicalCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => MedicalCategory.medication,
      ),
      quantity: json['quantity'] as int,
      minThreshold: json['minThreshold'] as int,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
    );
  }
}
