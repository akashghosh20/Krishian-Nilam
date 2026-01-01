import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../Core/token_storage.dart';
import '../../../Core/AppRoutes.dart';
import 'complete_notification_service.dart';

class TestNotificationSender extends StatefulWidget {
  @override
  _TestNotificationSenderState createState() => _TestNotificationSenderState();
}

class _TestNotificationSenderState extends State<TestNotificationSender> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final TextEditingController _routeController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();
  String? _fcmToken;

  @override
  void initState() {
    super.initState();
    _loadFcmToken();
  }

  Future<void> _loadFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      setState(() {
        _fcmToken = token;
      });
    } catch (e) {
      print('Error loading FCM token: $e');
    }
  }

  Future<void> _sendTestNotification() async {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill in title and body',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // Send test notification using our service
      await CompleteNotificationService.sendTestNotification(
        title: _titleController.text,
        body: _bodyController.text,
        route: _routeController.text.isNotEmpty ? _routeController.text : null,
        data: {
          'type': _typeController.text.isNotEmpty
              ? _typeController.text
              : 'general',
        },
      );

      Get.snackbar(
        'Success',
        'Test notification sent!\nTitle: ${_titleController.text}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear fields
      _titleController.clear();
      _bodyController.clear();
      _routeController.clear();
      _typeController.clear();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send notification: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test Notifications'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send Test Notification',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _bodyController,
                decoration: InputDecoration(
                  labelText: 'Body',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 16),
              TextField(
                controller: _routeController,
                decoration: InputDecoration(
                  labelText: 'Route (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., /myorder, /myauction, /mybid',
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _typeController,
                decoration: InputDecoration(
                  labelText: 'Notification Type (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., order, auction, bid, message, promotion',
                ),
              ),
              SizedBox(height: 20),
              if (_fcmToken != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Device Token:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 5),
                        Text(
                          _fcmToken!,
                          style:
                              TextStyle(fontSize: 12, fontFamily: 'monospace'),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _sendTestNotification,
                child: Text('Send Test Notification'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Common Routes:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('/myorder'),
                    selected: false,
                    onSelected: (selected) {
                      _routeController.text = '/myorder';
                    },
                  ),
                  ChoiceChip(
                    label: Text('/myauction'),
                    selected: false,
                    onSelected: (selected) {
                      _routeController.text = '/myauction';
                    },
                  ),
                  ChoiceChip(
                    label: Text('/mybid'),
                    selected: false,
                    onSelected: (selected) {
                      _routeController.text = '/mybid';
                    },
                  ),
                  ChoiceChip(
                    label: Text('/notificationscreen'),
                    selected: false,
                    onSelected: (selected) {
                      _routeController.text = '/notificationscreen';
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                'Notification Types:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('order'),
                    selected: false,
                    onSelected: (selected) {
                      _typeController.text = 'order';
                    },
                  ),
                  ChoiceChip(
                    label: Text('auction'),
                    selected: false,
                    onSelected: (selected) {
                      _typeController.text = 'auction';
                    },
                  ),
                  ChoiceChip(
                    label: Text('bid'),
                    selected: false,
                    onSelected: (selected) {
                      _typeController.text = 'bid';
                    },
                  ),
                  ChoiceChip(
                    label: Text('message'),
                    selected: false,
                    onSelected: (selected) {
                      _typeController.text = 'message';
                    },
                  ),
                  ChoiceChip(
                    label: Text('promotion'),
                    selected: false,
                    onSelected: (selected) {
                      _typeController.text = 'promotion';
                    },
                  ),
                ],
              ),
              SizedBox(height: 30),
              Text(
                'Notification Instructions:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• Orders: Navigate to order history',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        '• Auctions: Navigate to auction listings',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        '• Bids: Navigate to bid history',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        '• Messages: Chat/inbox (coming soon)',
                        style: TextStyle(fontSize: 14),
                      ),
                      Text(
                        '• Promotions: Special offers (coming soon)',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () {
                    Get.toNamed(AppRoutes.NOTIFICATIONDEMO);
                  },
                  child: Text(
                    'Try Notification Demo',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _routeController.dispose();
    _typeController.dispose();
    super.dispose();
  }
}
