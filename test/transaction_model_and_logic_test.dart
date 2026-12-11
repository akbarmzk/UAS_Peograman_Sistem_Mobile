import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';

void main() {
  group('TransactionModel & Finance Calculations', () {
    test('serializes and deserializes SQLite map accurately', () {
      final now = DateTime(2026, 12, 11, 9, 30);
      final tx = TransactionModel(
        id: 'tx-100',
        userId: 'uid-1',
        type: AppConstants.typeExpense,
        amount: 25000,
        categoryId: 'cat_exp_makanan_uid-1',
        description: 'Sarapan',
        date: now,
        createdAt: now,
        updatedAt: now,
        syncStatus: AppConstants.syncPendingCreate,
        isDeleted: false,
      );

      final map = tx.toSqliteMap();
      final restored = TransactionModel.fromSqliteMap(map);

      expect(restored.id, tx.id);
      expect(restored.userId, tx.userId);
      expect(restored.type, AppConstants.typeExpense);
      expect(restored.amount, 25000);
      expect(restored.categoryId, tx.categoryId);
      expect(restored.description, 'Sarapan');
      expect(restored.syncStatus, AppConstants.syncPendingCreate);
      expect(restored.isDeleted, isFalse);
    });

    test('computes total balance, monthly filter, and category totals in integer IDR', () {
      final dec1 = DateTime(2026, 12, 1);
      final dec5 = DateTime(2026, 12, 5);
      final nov20 = DateTime(2026, 11, 20);

      final list = [
        TransactionModel(
          id: '1',
          userId: 'u1',
          type: AppConstants.typeIncome,
          amount: 2500000,
          categoryId: 'cat_gaji',
          description: 'Gaji',
          date: dec1,
          createdAt: dec1,
          updatedAt: dec1,
        ),
        TransactionModel(
          id: '2',
          userId: 'u1',
          type: AppConstants.typeExpense,
          amount: 150000,
          categoryId: 'cat_makan',
          description: 'Makan',
          date: dec5,
          createdAt: dec5,
          updatedAt: dec5,
        ),
        TransactionModel(
          id: '3',
          userId: 'u1',
          type: AppConstants.typeExpense,
          amount: 50000,
          categoryId: 'cat_transport',
          description: 'Ojek',
          date: nov20,
          createdAt: nov20,
          updatedAt: nov20,
        ),
      ];

      final totalIncome = list
          .where((t) => t.isIncome)
          .fold<int>(0, (sum, t) => sum + t.amount);
      final totalExpense = list
          .where((t) => t.isExpense)
          .fold<int>(0, (sum, t) => sum + t.amount);
      expect(totalIncome - totalExpense, 2300000);

      final decList = list
          .where((t) => t.date.year == 2026 && t.date.month == 12)
          .toList();
      expect(decList.length, 2);

      final decExpense = decList
          .where((t) => t.isExpense)
          .fold<int>(0, (sum, t) => sum + t.amount);
      expect(decExpense, 150000);
    });

    test('CategoryModel SQLite roundtrip preserves icon and color', () {
      const cat = CategoryModel(
        id: 'cat-1',
        userId: 'u1',
        name: 'Kopi',
        type: AppConstants.typeExpense,
        icon: 'coffee',
        color: 0xFF16A36A,
      );

      final restored = CategoryModel.fromSqliteMap(cat.toSqliteMap());
      expect(restored.name, 'Kopi');
      expect(restored.icon, 'coffee');
      expect(restored.color, 0xFF16A36A);
      expect(restored.isExpense, isTrue);
    });
  });
}
