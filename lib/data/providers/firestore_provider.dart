import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/models/user_model.dart';

/// Typed exception for Cloud Firestore failures so callers can distinguish
/// permission-denied, unavailable, and not-found errors.
class FirestoreFailure implements Exception {
  final String code;
  final String message;

  const FirestoreFailure({required this.code, required this.message});

  @override
  String toString() => message;
}

/// Remote Cloud Firestore data provider scoped strictly per authenticated user.
class FirestoreProvider {
  final FirebaseFirestore? _customFirestore;
  static const Duration _timeout = Duration(seconds: 10);

  FirestoreProvider({FirebaseFirestore? firestore})
    : _customFirestore = firestore;

  FirebaseFirestore get _firestore =>
      _customFirestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _txCol(String uid) =>
      _userDoc(uid).collection('transactions');

  CollectionReference<Map<String, dynamic>> _catCol(String uid) =>
      _userDoc(uid).collection('categories');

  FirestoreFailure _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const FirestoreFailure(
          code: 'permission-denied',
          message: 'Akses ke Cloud Firestore ditolak (permission-denied). Periksa Firestore Security Rules.',
        );
      case 'unavailable':
        return const FirestoreFailure(
          code: 'unavailable',
          message: 'Server Cloud Firestore tidak dapat dijangkau saat ini (unavailable). Periksa koneksi atau status database Firestore.',
        );
      case 'not-found':
        return const FirestoreFailure(
          code: 'not-found',
          message:
              'Data atau database Cloud Firestore tidak ditemukan (not-found).',
        );
      case 'unauthenticated':
        return const FirestoreFailure(
          code: 'unauthenticated',
          message: 'Sesi login telah berakhir. Silakan masuk kembali.',
        );
      default:
        return FirestoreFailure(
          code: e.code,
          message: e.message ?? 'Terjadi kesalahan pada Cloud Firestore.',
        );
    }
  }

  Future<T> _withTimeout<T>(Future<T> future) {
    return future.timeout(
      _timeout,
      onTimeout: () => throw const FirestoreFailure(
        code: 'timeout',
        message: 'Permintaan ke Cloud Firestore melebihi batas waktu. Periksa konfigurasi database dan koneksi internet.',
      ),
    );
  }

  // -------------------- USER --------------------

  Future<void> saveUser(UserModel user) async {
    try {
      await _withTimeout(
        _userDoc(user.uid).set(user.toFirestore(), SetOptions(merge: true)),
      );
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final snap = await _withTimeout(_userDoc(uid).get());
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromFirestore(snap.data()!);
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') return null;
      throw _mapFirestoreError(e);
    }
  }

  // -------------------- TRANSACTIONS --------------------

  Future<void> upsertTransaction(TransactionModel tx) async {
    try {
      await _withTimeout(_txCol(tx.userId).doc(tx.id).set(tx.toFirestore()));
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> deleteTransaction(String userId, String txId) async {
    try {
      await _withTimeout(_txCol(userId).doc(txId).delete());
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') return;
      throw _mapFirestoreError(e);
    }
  }

  Future<List<TransactionModel>> fetchTransactions(String userId) async {
    try {
      final snap = await _withTimeout(
        _txCol(userId).orderBy('date', descending: true).get(),
      );
      return snap.docs
          .map((d) => TransactionModel.fromFirestore(d.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  // -------------------- CATEGORIES --------------------

  Future<void> upsertCategory(CategoryModel category) async {
    try {
      await _withTimeout(
        _catCol(category.userId).doc(category.id).set(category.toFirestore()),
      );
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> seedCategories(
    String userId,
    List<CategoryModel> categories,
  ) async {
    try {
      final batch = _firestore.batch();
      for (final cat in categories) {
        batch.set(_catCol(userId).doc(cat.id), cat.toFirestore());
      }
      await _withTimeout(batch.commit());
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<List<CategoryModel>> fetchCategories(String userId) async {
    try {
      final snap = await _withTimeout(_catCol(userId).get());
      return snap.docs
          .map((d) => CategoryModel.fromFirestore(d.data()))
          .toList();
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }
}
