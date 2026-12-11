import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fintrack/app/bindings/initial_binding.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/routes/app_pages.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/app/theme/app_theme.dart';
import 'package:fintrack/data/services/connectivity_service.dart';
import 'package:fintrack/data/services/notification_service.dart';
import 'package:fintrack/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    if (Firebase.apps.isNotEmpty) {
      FirebaseFirestore.instance.settings = Settings(
        persistenceEnabled: !kIsWeb,
      );
      if (kIsWeb) {
        await FirebaseFirestore.instance.enableNetwork();
      }
    }
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  try {
    await Get.putAsync<ConnectivityService>(
      () => ConnectivityService().init(),
      permanent: true,
    );
  } catch (e) {
    debugPrint('ConnectivityService init error: $e');
    Get.put<ConnectivityService>(ConnectivityService(), permanent: true);
  }

  try {
    await Get.putAsync<NotificationService>(
      () => NotificationService().init(),
      permanent: true,
    );
  } catch (e) {
    debugPrint('NotificationService init error: $e');
    Get.put<NotificationService>(NotificationService(), permanent: true);
  }

  runApp(const FinTrackApp());
}

class FinTrackApp extends StatelessWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
