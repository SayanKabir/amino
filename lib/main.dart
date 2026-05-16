import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:amino/app.dart';
import 'package:amino/data/services/gemini_api_service.dart';
import 'package:amino/data/services/hive_service.dart';
import 'package:amino/data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Core Services
  final hiveService = HiveService();
  await hiveService.init();

  final geminiService = GeminiApiService();

  final notificationService = NotificationService();
  await notificationService.init();
  
  // Schedule a default water reminder if notifications are enabled
  final prefs = hiveService.userPreferences.get('prefs');
  final remindersEnabled = prefs?.notificationsEnabled ?? true;
  if (remindersEnabled) {
    await notificationService.scheduleWaterReminder(interval: RepeatInterval.hourly);
  }

  runApp(
    AminoApp(
      hiveService: hiveService,
      geminiService: geminiService,
    ),
  );
}
