import 'dart:io';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:krishianarot/Core/AppRoutes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../Core/appData.dart';

class NotificationScreen extends StatefulWidget {
  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool logoutLoader = false;
  String tappedNotification = "";
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadStoredNotifications();
  }

  Future<void> _loadStoredNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsString =
          prefs.getString('stored_notifications') ?? '[]';
      final List<dynamic> notificationsJson = json.decode(notificationsString);

      setState(() {
        _notifications = notificationsJson.cast<Map<String, dynamic>>();
      });
    } catch (e) {
      print('Error loading stored notifications: $e');
    }
  }

  Future<void> _storeNotification(Map<String, dynamic> notification) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsString =
          prefs.getString('stored_notifications') ?? '[]';
      final List<dynamic> notificationsJson = json.decode(notificationsString);

      // Add new notification at the beginning
      notificationsJson.insert(0, notification);

      // Keep only the last 50 notifications
      if (notificationsJson.length > 50) {
        notificationsJson.removeRange(50, notificationsJson.length);
      }

      final updatedNotificationsString = json.encode(notificationsJson);
      await prefs.setString('stored_notifications', updatedNotificationsString);
    } catch (e) {
      print('Error storing notification: $e');
    }
  }

  void _clearAllNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('stored_notifications', '[]');

      setState(() {
        _notifications = [];
      });

      Get.snackbar(
        'Success',
        'All notifications cleared',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error clearing notifications: $e');
      Get.snackbar(
        'Error',
        'Failed to clear notifications',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        centerTitle: true,
        title: Text(
          "Notifications",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Get.back();
          },
        ),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.white),
              onPressed: _clearAllNotifications,
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return _buildNotificationItem(notification);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 20),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 10),
          Text(
            'You\'ll see notifications here when they arrive',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    final title = notification['title'] ?? 'Notification';
    final body = notification['body'] ?? '';
    final timestamp =
        notification['timestamp'] ?? DateTime.now().toIso8601String();
    final route = notification['route'] ?? '';
    final notificationType = notification['notificationType'] ?? 'general';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(15),
        leading: _getNotificationIcon(notificationType),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 5),
            Text(
              body,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 5),
            Text(
              _formatTimestamp(timestamp),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: () {
          // Handle notification tap
          if (route.isNotEmpty) {
            _handleNotificationTap(route);
          }
        },
      ),
    );
  }

  Widget _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'order':
      case 'orders':
        return Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.shopping_cart, color: Colors.blue, size: 20),
        );
      case 'auction':
      case 'auctions':
        return Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.gavel, color: Colors.orange, size: 20),
        );
      case 'bid':
      case 'bids':
        return Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.monetization_on, color: Colors.purple, size: 20),
        );
      case 'message':
      case 'messages':
        return Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.message, color: Colors.green, size: 20),
        );
      case 'promotion':
      case 'promotions':
        return Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.campaign, color: Colors.red, size: 20),
        );
      default:
        return Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.notifications, color: Colors.grey, size: 20),
        );
    }
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays > 0) {
        return '${difference.inDays} days ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hours ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minutes ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Unknown time';
    }
  }

  void _handleNotificationTap(String route) {
    try {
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
          // Already on notifications screen
          break;
        case 'messages':
          // TODO: Navigate to messages/chat screen when implemented
          Get.snackbar(
            'Info',
            'Messages feature coming soon!',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
          );
          break;
        case 'promotions':
          // TODO: Navigate to promotions/offers screen when implemented
          Get.snackbar(
            'Info',
            'Promotions feature coming soon!',
            backgroundColor: Colors.blue,
            colorText: Colors.white,
          );
          break;
        default:
          if (route.startsWith('/')) {
            Get.toNamed(route);
          }
      }
    } catch (e) {
      print('Error handling notification tap: $e');
    }
  }
}
