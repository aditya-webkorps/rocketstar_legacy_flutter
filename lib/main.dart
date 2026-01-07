import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/api/auth.dart';
import 'package:boldcast_v3/api/bold_cast_api.dart';
import 'package:boldcast_v3/bold_cast.dart';
import 'package:boldcast_v3/utils/secure_storage.dart';
import 'package:boldcast_v3/base/base.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase - skip on Android if there are dependency issues
  try {
    if (!kIsWeb) {
      // On Android, Firebase might have dependency issues, so we'll skip it for now
      // Uncomment the line below once Firebase dependencies are fixed
      // await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    // Firebase might not be configured, continue without it
    if (kDebugMode) {
      print('Firebase initialization error: $e');
    }
  }

  // Set `enableInDevMode` to true to see reports while in debug mode
  // This is only to be used for confirming that reports are being
  // submitted as expected. It is not intended to be used for everyday
  // development.
  try {
    // Check if Firebase is initialized before using Crashlytics
    if (Firebase.apps.isNotEmpty) {
      if (kDebugMode) {
        // Force disable Crashlytics collection while doing every day development.
        // Temporarily toggle this to true if you want to test crash reporting in your app.
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
      }

      // Pass all uncaught errors from the framework to Crashlytics.
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    }
  } catch (e) {
    // Firebase Crashlytics might not be available, continue without it
    if (kDebugMode) {
      print('Firebase Crashlytics setup error: $e');
    }
  }

  // Init BoldCastAPI
  BoldCastAPI();

  // Set screen orientation.
  await SystemChrome.setPreferredOrientations(
    [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
  );

  // Get initial route.
  String initialRoute = AppRoutes.auth;
  try {
    initialRoute = await getInitialRoute();
  } catch (e) {
    if (kDebugMode) {
      print('Error getting initial route: $e');
    }
    // Use default auth route if there's an error
    initialRoute = AppRoutes.auth;
  }

  // Delete cached images.
  try {
    DefaultCacheManager().emptyCache();
  } catch (e) {
    if (kDebugMode) {
      print('Error clearing cache: $e');
    }
  }

  // Start the app
  runApp(BoldCast(initialRoute: initialRoute));
}

Future<String> getInitialRoute() async {
  String initialRoute = AppRoutes.auth;
  late String? accessToken;
  late String? expiresIn;
  late String? idToken;
  late String? refreshToken;
  DateTime? expirationDate;

  try {
    await AppModel().ui.checkDeviceIsIpadOrNot();
  } catch (e) {
    if (kDebugMode) {
      print('Error checking device: $e');
    }
  }
  
  try {
    accessToken = await SecureStorage().read(StorageKeys.ACCESS_TOKEN);
    expiresIn = await SecureStorage().read(StorageKeys.EXPIRES_IN);
    idToken = await SecureStorage().read(StorageKeys.ID_TOKEN);
    refreshToken = await SecureStorage().read(StorageKeys.REFRESH_TOKEN);
  } catch (e) {
    if (kDebugMode) {
      print('Error reading secure storage: $e');
    }
    // If storage read fails, return auth route
    return AppRoutes.auth;
  }

  try {
    expirationDate = DateTime.tryParse(expiresIn ?? '');
  } catch (e) {}

  if (idToken != null) {
    // if (expirationDate != null) {
    // if (expirationDate.millisecondsSinceEpoch >
    //     DateTime.now().millisecondsSinceEpoch) {
    initialRoute = AppRoutes.home;
    AuthTokens.idToken = idToken;
    AuthTokens.accessToken = accessToken;
    AuthTokens.refreshToken = refreshToken;
    // }
    // }
  }
  if (initialRoute == AppRoutes.auth) {
    try {
      SecureStorage().deleteAll();
      SecureStorage().delete(StorageKeys.ACCESS_TOKEN);
      SecureStorage().delete(StorageKeys.EXPIRES_IN);
      SecureStorage().delete(StorageKeys.ID_TOKEN);
      SecureStorage().delete(StorageKeys.REFRESH_TOKEN);
    } catch (e) {}
  }

  return initialRoute;
}
