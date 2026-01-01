import 'dart:io';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../../../Core/AppRoutes.dart';

class CompleteNotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  // Channel ID and name for Android notifications
  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';
  static const String _channelDescription = 'This channel is used for important notifications.';

  static Future<void> initialize() async {
    // Initialize Firebase Messaging
    await _initializeFirebaseMessaging();
    
    // Initialize Local Notifications
    await _initializeLocalNotifications();
    
    // Setup listeners
    _setupFirebaseMessagingListeners();
  }

  static Future<void> _initializeFirebaseMessaging() async {
    try {
      // Request permission for notifications
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        announcement: false,
      );

      print('Firebase Messaging permission status: ${settings.authorizationStatus}');

      // Get the token
      final token = await _firebaseMessaging.getToken();
      print('Firebase Messaging token: $token');

      // Subscribe to topics (you can customize these)
      await _firebaseMessaging.subscribeToTopic('general');
      await _firebaseMessaging.subscribeToTopic('orders');
      await _firebaseMessaging.subscribeToTopic('auctions');
      await _firebaseMessaging.subscribeToTopic('bids');
      await _firebaseMessaging.subscribeToTopic('messages');
      await _firebaseMessaging.subscribeToTopic('promotions');
      
      // Save token to shared preferences
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', token);
      }
      
      // Enable auto-init to receive messages
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      
      // For iOS, request notification permissions
      if (Platform.isIOS) {
        await FirebaseMessaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (e) {
      print('Error initializing Firebase Messaging: $e');
    }
  }

  static Future<void> _initializeLocalNotifications() async {
    try {
      // Android initialization settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings
      final DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
        onDidReceiveLocalNotification: (int id, String? title, String? body, String? payload) async {
          // Handle iOS foreground notifications
          print('Received iOS foreground notification: $title, $body');
        },
      );

      // Initialization settings for all platforms
      final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      // Initialize the plugin
      await _localNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) async {
          // Handle notification tap
          print('Notification tapped with payload: ${response.payload}');
          _handleNotificationTap(response.payload);
        },
      );
      
      // Create notification channel for Android
      if (Platform.isAndroid) {
        const AndroidNotificationChannel channel = AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        );
        
        await _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      }
    } catch (e) {
      print('Error initializing local notifications: $e');
    }
  }

  static void _setupFirebaseMessagingListeners() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.notification?.title}');
      _handleForegroundMessage(message);
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle when app is opened from terminated state via notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('App opened from terminated state via notification');
      _handleNotificationTap(message.data['route']);
    });
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    try {
      // Store notification
      await _storeNotification(message);
      
      // Show local notification for foreground messages
      await _showLocalNotification(message);
      
      // You can also show an in-app dialog/alert if needed
      _showInAppNotification(message);
    } catch (e) {
      print('Error handling foreground message: $e');
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        showWhen: false,
      );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: DarwinNotificationDetails(),
      );

      await _localNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        message.notification?.title ?? 'Notification',
        message.notification?.body ?? '',
        platformChannelSpecifics,
        payload: message.data['route'] ?? '',
      );
    } catch (e) {
      print('Error showing local notification: $e');
    }
  }

  static void _showInAppNotification(RemoteMessage message) {
    try {
      // Show an in-app dialog for foreground notifications
      Get.defaultDialog(
        title: message.notification?.title ?? 'Notification',
        content: Text(message.notification?.body ?? ''),
        confirm: TextButton(
          onPressed: () {
            Get.back();
            _handleNotificationTap(message.data['route']);
          },
          child: const Text('Open'),
        ),
        cancel: TextButton(
          onPressed: Get.back,
          child: const Text('Close'),
        ),
      );
    } catch (e) {
      print('Error showing in-app notification: $e');
    }
  }

  static Future<void> handleNotificationTap(String? route) async {
    try {
      if (route != null && route.isNotEmpty) {
        // Navigate to specific route based on notification data
        switch (route) {
          case 'orders':
            Get.toNamed(AppRoutes.MYORDER);
            break;
          case 'auctions':
            Get.toNamed(AppRoutes.MYAUCTION);
            break;
          case 'bids':
            Get.toNamed(AppRoutes.MYBID);
            break;
          case 'notifications':
            Get.toNamed(AppRoutes.NOTIFICATIONSCREEN);
            break;
          case 'messages':
            // TODO: Navigate to messages/chat screen when implemented
            Get.toNamed(AppRoutes.NOTIFICATIONSCREEN);
            break;
          case 'promotions':
            // TODO: Navigate to promotions/offers screen when implemented
            Get.toNamed(AppRoutes.NOTIFICATIONSCREEN);
            break;
          default:
            Get.toNamed(route);
        }
      } else {
        // Default navigation
        Get.toNamed(AppRoutes.NOTIFICATIONSCREEN);
      }
    } catch (e) {
      print('Error handling notification tap: $e');
      // Fallback navigation
      Get.toNamed(AppRoutes.NOTIFICATIONSCREEN);
    }
  }

  static Future<void> _handleNotificationTap(String? route) async {
    return handleNotificationTap(route);
  }

  // Background message handler (must be a top-level function)
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print('Background message received: ${message.notification?.title}');
    
    // Handle background notification
    // Note: This runs in an isolate, so you can't use Get or most UI operations here
    // You can only perform lightweight operations like updating shared preferences
    
    try {
      // Store notification data to shared preferences
      final prefs = await SharedPreferences.getInstance();
      
      // Create notification data structure
      final notificationData = {
        'title': message.notification?.title ?? 'Notification',
        'body': message.notification?.body ?? '',
        'timestamp': DateTime.now().toIso8601String(),
        'route': message.data['route'] ?? '',
        'data': message.data,
        'notificationType': message.data['type'] ?? 'general',
      };
      
      // Load existing notifications
      final notificationsString = prefs.getString('stored_notifications') ?? '[]';
      final List<dynamic> notificationsJson = json.decode(notificationsString);
      
      // Add new notification at the beginning
      notificationsJson.insert(0, notificationData);
      
      // Keep only the last 50 notifications
      if (notificationsJson.length > 50) {
        notificationsJson.removeRange(50, notificationsJson.length);
      }
      
      // Save updated notifications
      final updatedNotificationsString = json.encode(notificationsJson);
      await prefs.setString('stored_notifications', updatedNotificationsString);
      
      // Update notification count
      final notificationCount = prefs.getInt('background_notification_count') ?? 0;
      await prefs.setInt('background_notification_count', notificationCount + 1);
    } catch (e) {
      print('Error in background handler: $e');
    }
  }

  static Future<void> _storeNotification(RemoteMessage message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Create notification data structure
      final notificationData = {
        'title': message.notification?.title ?? 'Notification',
        'body': message.notification?.body ?? '',
        'timestamp': DateTime.now().toIso8601String(),
        'route': message.data['route'] ?? '',
        'data': message.data,
        'notificationType': message.data['type'] ?? 'general',
      };
      
      // Load existing notifications
      final notificationsString = prefs.getString('stored_notifications') ?? '[]';
      final List<dynamic> notificationsJson = json.decode(notificationsString);
      
      // Add new notification at the beginning
      notificationsJson.insert(0, notificationData);
      
      // Keep only the last 50 notifications
      if (notificationsJson.length > 50) {
        notificationsJson.removeRange(50, notificationsJson.length);
      }
      
      // Save updated notifications
      final updatedNotificationsString = json.encode(notificationsJson);
      await prefs.setString('stored_notifications', updatedNotificationsString);
    } catch (e) {
      print('Error storing notification: $e');
    }
  }

  // Utility methods
  static Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic $topic: $e');
    }
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic $topic: $e');
    }
  }
  
  // Method to send a test notification (for development/testing)
  static Future<void> sendTestNotification({
    required String title,
    required String body,
    String? route,
    Map<String, dynamic>? data,
  }) async {
    try {
      // In a real app, you would send this to your backend server
      // which would then use the FCM HTTP API to send the notification
      // For testing purposes, we'll just show a local notification and store it
      
      final testData = <String, dynamic>{
        'route': route ?? '',
        'type': 'test',
        if (data != null) ...data,
      };
      
      final testMessage = RemoteMessage(
        notification: RemoteNotification(
          title: title,
          body: body,
        ),
        data: testData,
      );
      
      // Store and show the test notification
      await _storeNotification(testMessage);
      await _showLocalNotification(testMessage);
      
      print('Test notification sent: $title');
    } catch (e) {
      print('Error sending test notification: $e');
    }
  }
  
  // Methods to send specific types of notifications (for testing)
  static Future<void> sendOrderNotification({
    required String title,
    required String body,
    int? orderId,
  }) async {
    await sendTestNotification(
      title: title,
      body: body,
      route: AppRoutes.MYORDER,
      data: {
        'type': 'order',
        if (orderId != null) 'orderId': orderId.toString(),
      },
    );
  }
  
  static Future<void> sendAuctionNotification({
    required String title,
    required String body,
    int? auctionId,
  }) async {
    await sendTestNotification(
      title: title,
      body: body,
      route: AppRoutes.MYAUCTION,
      data: {
        'type': 'auction',
        if (auctionId != null) 'auctionId': auctionId.toString(),
      },
    );
  }
  
  static Future<void> sendBidNotification({
    required String title,
    required String body,
    int? bidId,
  }) async {
    await sendTestNotification(
      title: title,
      body: body,
      route: AppRoutes.MYBID,
      data: {
        'type': 'bid',
        if (bidId != null) 'bidId': bidId.toString(),
      },
    );
  }
  
  static Future<void> sendGeneralNotification({
    required String title,
    required String body,
  }) async {
    await sendTestNotification(
      title: title,
      body: body,
      route: AppRoutes.NOTIFICATIONSCREEN,
      data: {
        'type': 'general',
      },
    );
  }

}
