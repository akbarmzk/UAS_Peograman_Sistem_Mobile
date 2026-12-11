import 'package:fintrack/app/constants/app_constants.dart';

/// Represents a transaction category (default or user-defined).
class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final String type; // 'income' or 'expense'
  final String icon; // Material icon key
  final int color; // ARGB hex integer
  final String syncStatus;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.syncStatus = AppConstants.syncSynced,
  });

  bool get isIncome => type == AppConstants.typeIncome;
  bool get isExpense => type == AppConstants.typeExpense;

  CategoryModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    String? icon,
    int? color,
    String? syncStatus,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toSqliteMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
      'sync_status': syncStatus,
    };
  }

  factory CategoryModel.fromSqliteMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      icon: map['icon'] as String,
      color: (map['color'] as num).toInt(),
      syncStatus: (map['sync_status'] as String?) ?? AppConstants.syncSynced,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
    };
  }

  factory CategoryModel.fromFirestore(Map<String, dynamic> data) {
    return CategoryModel(
      id: (data['id'] as String?) ?? '',
      userId: (data['userId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      type: (data['type'] as String?) ?? AppConstants.typeExpense,
      icon: (data['icon'] as String?) ?? 'category',
      color: (data['color'] as num?)?.toInt() ?? 0xFF16A36A,
      syncStatus: AppConstants.syncSynced,
    );
  }
}
