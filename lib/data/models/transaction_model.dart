import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack/app/constants/app_constants.dart';

/// Represents a financial transaction (income or expense) stored in integer IDR.
class TransactionModel {
  final String id;
  final String userId;
  final String type; // 'income' or 'expense'
  final int amount; // Integer Rupiah to avoid floating-point rounding errors
  final String categoryId;
  final String description;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  final bool isDeleted;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.description,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = AppConstants.syncSynced,
    this.isDeleted = false,
  });

  bool get isIncome => type == AppConstants.typeIncome;
  bool get isExpense => type == AppConstants.typeExpense;

  TransactionModel copyWith({
    String? id,
    String? userId,
    String? type,
    int? amount,
    String? categoryId,
    String? description,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    bool? isDeleted,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toSqliteMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'amount': amount,
      'category_id': categoryId,
      'description': description,
      'date': date.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory TransactionModel.fromSqliteMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      type: map['type'] as String,
      amount: (map['amount'] as num).toInt(),
      categoryId: map['category_id'] as String,
      description: (map['description'] as String?) ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      syncStatus: (map['sync_status'] as String?) ?? AppConstants.syncSynced,
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'amount': amount,
      'categoryId': categoryId,
      'description': description,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory TransactionModel.fromFirestore(Map<String, dynamic> data) {
    return TransactionModel(
      id: (data['id'] as String?) ?? '',
      userId: (data['userId'] as String?) ?? '',
      type: (data['type'] as String?) ?? AppConstants.typeExpense,
      amount: (data['amount'] as num?)?.toInt() ?? 0,
      categoryId: (data['categoryId'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      date: _parseDate(data['date']),
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
      syncStatus: AppConstants.syncSynced,
      isDeleted: false,
    );
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    return DateTime.now();
  }
}
