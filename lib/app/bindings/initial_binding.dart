import 'package:get/get.dart';
import 'package:fintrack/data/providers/firestore_provider.dart';
import 'package:fintrack/data/providers/local_db_provider.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/repositories/category_repository.dart';
import 'package:fintrack/data/repositories/transaction_repository.dart';
import 'package:fintrack/data/services/connectivity_service.dart';
import 'package:fintrack/data/services/csv_export_service.dart';
import 'package:fintrack/data/services/sync_service.dart';

/// Registers global providers, services, and repositories into GetX DI.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LocalDbProvider>(LocalDbProvider(), permanent: true);
    Get.put<FirestoreProvider>(FirestoreProvider(), permanent: true);
    Get.put<CsvExportService>(CsvExportService(), permanent: true);

    Get.put<AuthRepository>(
      AuthRepository(
        firestoreProvider: Get.find<FirestoreProvider>(),
        localDbProvider: Get.find<LocalDbProvider>(),
      ),
      permanent: true,
    );

    Get.put<CategoryRepository>(
      CategoryRepository(
        localDb: Get.find<LocalDbProvider>(),
        firestore: Get.find<FirestoreProvider>(),
        connectivity: Get.find<ConnectivityService>(),
      ),
      permanent: true,
    );

    Get.put<TransactionRepository>(
      TransactionRepository(
        localDb: Get.find<LocalDbProvider>(),
        firestore: Get.find<FirestoreProvider>(),
        connectivity: Get.find<ConnectivityService>(),
      ),
      permanent: true,
    );

    Get.put<SyncService>(
      SyncService(
        authRepo: Get.find<AuthRepository>(),
        categoryRepo: Get.find<CategoryRepository>(),
        txRepo: Get.find<TransactionRepository>(),
        connectivity: Get.find<ConnectivityService>(),
      ),
      permanent: true,
    );
  }
}
