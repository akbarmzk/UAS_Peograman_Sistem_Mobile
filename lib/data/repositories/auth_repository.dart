import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:fintrack/app/constants/default_categories.dart';
import 'package:fintrack/data/models/user_model.dart';
import 'package:fintrack/data/providers/firestore_provider.dart';
import 'package:fintrack/data/providers/local_db_provider.dart';

/// Handles Firebase Authentication and user profile persistence.
class AuthRepository {
  final FirebaseAuth? _customAuth;
  final FirestoreProvider _firestoreProvider;
  final LocalDbProvider _localDbProvider;

  AuthRepository({
    FirebaseAuth? auth,
    required this._firestoreProvider,
    required this._localDbProvider,
  })  : _customAuth = auth;

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;
  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;

  User? get currentFirebaseUser => isFirebaseReady ? _auth.currentUser : null;
  String? get currentUid => isFirebaseReady ? _auth.currentUser?.uid : null;

  /// Resolves a non-empty display name from a Firebase Auth user:
  /// displayName -> email prefix -> 'Pengguna'.
  String _resolveName(User user, {String? fallbackEmail}) {
    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final email = (user.email ?? fallbackEmail ?? '').trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Pengguna';
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseReady) {
      throw Exception(
        'Konfigurasi Firebase (google-services.json) belum terpasang di android/app/.',
      );
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw Exception('Gagal masuk. Pengguna tidak ditemukan.');
      }
      try {
        final profile = await _firestoreProvider.getUser(user.uid);
        if (profile != null && profile.name.trim().isNotEmpty) return profile;
      } on FirestoreFailure catch (e) {
        if (e.code == 'permission-denied') {
          rethrow;
        }
        // Fallback to FirebaseAuth user when Firestore is unavailable or not-found
        debugPrint('Firestore getUser fallback during login (${e.code}): ${e.message}');
      }

      return UserModel(
        uid: user.uid,
        name: _resolveName(user, fallbackEmail: email),
        email: user.email ?? email.trim(),
        createdAt: DateTime.now(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    } on FirestoreFailure catch (e) {
      throw Exception(e.message);
    }
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!isFirebaseReady) {
      throw Exception(
        'Konfigurasi Firebase (google-services.json) belum terpasang di android/app/.',
      );
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw Exception('Registrasi gagal. Silakan coba lagi.');
      }

      await user.updateDisplayName(name.trim());
      final userModel = UserModel(
        uid: user.uid,
        name: name.trim(),
        email: email.trim(),
        createdAt: DateTime.now(),
      );

      await _firestoreProvider.saveUser(userModel);
      final defaults = DefaultCategories.buildForUser(user.uid);
      await _localDbProvider.upsertCategories(defaults);
      await _firestoreProvider.seedCategories(user.uid, defaults);

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    } on FirestoreFailure catch (e) {
      throw Exception(e.message);
    }
  }

  Future<UserModel?> getCurrentUserProfile() async {
    if (!isFirebaseReady) return null;
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      final remote = await _firestoreProvider.getUser(user.uid);
      if (remote != null && remote.name.trim().isNotEmpty) return remote;
    } catch (_) {
      // Fallback to FirebaseAuth cached user when offline
    }
    return UserModel(
      uid: user.uid,
      name: _resolveName(user),
      email: user.email ?? '',
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  Future<void> logout() async {
    if (!isFirebaseReady) return;
    await _auth.signOut();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }
}
