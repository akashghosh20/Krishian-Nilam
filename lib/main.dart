import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'Core/AppRoutes.dart';
import 'Core/api_config.dart';
import 'Presentation/AllScreen/Notification/complete_notification_service.dart';

void main() async {
  // WidgetsBinding.instance?.ensureVisualUpdate();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Configure API Base URL
  // Option 1: Use dart-define: flutter run --dart-define=CUSTOMER_BASE_URL=https://your-api-url.com
  // Option 2: Set it here directly (replace with your actual API URL)
  const String apiUrl =
      String.fromEnvironment('CUSTOMER_BASE_URL', defaultValue: '');
  if (apiUrl.isNotEmpty) {
    ApiConfig.overrideCustomerBaseUrl(apiUrl);
  } else {
    ApiConfig.overrideCustomerBaseUrl(
        'http://68.183.196.207:8888/api/customer');
  }

  // MobileAds.instance.initialize();
  final TrackingStatus status =
      await AppTrackingTransparency.requestTrackingAuthorization();

  // Initialize the complete notification service
  await CompleteNotificationService.initialize();

  runApp(MyApp(
    status: status,
  ));
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
  final TrackingStatus status;

  MyApp({required this.status});
}

class _MyAppState extends State<MyApp> {
  get status => null;

  @override
  void initState() {
    super.initState();
    // Initialize notification service
    _initNotificationService();

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      print("FirebaseMessaging.getInitialMessage");
      if (message != null) {
        // Handle initial message if app was opened from terminated state via notification
        print(
            "App opened from terminated state with message: ${message.notification?.title}");
        // Handle the notification tap
        if (message.data['route'] != null) {
          CompleteNotificationService.handleNotificationTap(
              message.data['route']);
        }
      }
    });
  }

  Future<void> _initNotificationService() async {
    try {
      // The service is already initialized in main(), but we can do additional setup here if needed
      print("Notification service initialized");
    } catch (e) {
      print("Error initializing notification service: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Arot',
      theme: ThemeData(
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)),
      initialRoute: AppRoutes.LANDINGSCREEN,
      getPages: AppRoutes.routes,
      debugShowCheckedModeBanner: false,
    );
  }
}
