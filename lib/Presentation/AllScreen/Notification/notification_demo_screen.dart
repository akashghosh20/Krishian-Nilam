import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'complete_notification_service.dart';

class NotificationDemoScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notification Demo'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notification Types Demo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Tap any button below to send a test notification of that type:',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 30),
            _buildNotificationButton(
              context,
              title: 'Order Notification',
              subtitle: 'Navigate to order history',
              color: Colors.blue,
              icon: Icons.shopping_cart,
              onTap: () async {
                await CompleteNotificationService.sendOrderNotification(
                  title: 'New Order Confirmation',
                  body: 'Your order #12345 has been confirmed!',
                );
                Get.snackbar(
                  'Sent',
                  'Order notification sent!',
                  backgroundColor: Colors.blue,
                  colorText: Colors.white,
                );
              },
            ),
            SizedBox(height: 15),
            _buildNotificationButton(
              context,
              title: 'Auction Notification',
              subtitle: 'Navigate to auction listings',
              color: Colors.orange,
              icon: Icons.gavel,
              onTap: () async {
                await CompleteNotificationService.sendAuctionNotification(
                  title: 'Auction Update',
                  body: 'New bids on your auction!',
                );
                Get.snackbar(
                  'Sent',
                  'Auction notification sent!',
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
              },
            ),
            SizedBox(height: 15),
            _buildNotificationButton(
              context,
              title: 'Bid Notification',
              subtitle: 'Navigate to bid history',
              color: Colors.purple,
              icon: Icons.monetization_on,
              onTap: () async {
                await CompleteNotificationService.sendBidNotification(
                  title: 'Bid Accepted',
                  body: 'Your bid has been accepted!',
                );
                Get.snackbar(
                  'Sent',
                  'Bid notification sent!',
                  backgroundColor: Colors.purple,
                  colorText: Colors.white,
                );
              },
            ),
            SizedBox(height: 15),
            _buildNotificationButton(
              context,
              title: 'General Notification',
              subtitle: 'Display in notification center',
              color: Colors.grey,
              icon: Icons.notifications,
              onTap: () async {
                await CompleteNotificationService.sendGeneralNotification(
                  title: 'General Update',
                  body: 'Check out our new features!',
                );
                Get.snackbar(
                  'Sent',
                  'General notification sent!',
                  backgroundColor: Colors.grey,
                  colorText: Colors.white,
                );
              },
            ),
            SizedBox(height: 30),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How Notifications Work:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '• Tap any button above to send a test notification\n'
                      '• Notifications appear in the system tray\n'
                      '• Tap notifications to navigate to relevant screens\n'
                      '• All notifications are stored in the Notification Center\n'
                      '• Works in foreground, background, and terminated states',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
