import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/AppRoutes.dart';
import '../../../Core/appData.dart';
import '../../../Core/token_storage.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? userName;
  String? userPhone;
  String? userPhoto;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await TokenStorage.getUserName();
    final phone = await TokenStorage.getUserPhone();
    final photo = await TokenStorage.getUserPhoto();

    setState(() {
      userName = name;
      userPhone = phone;
      userPhoto = photo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: appbarColor,
        title: Text(
          'প্রোফাইল',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Profile picture
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: primaryColor,
                  width: 3,
                ),
              ),
              child: ClipOval(
                child: userPhoto != null && userPhoto!.isNotEmpty
                    ? Image.network(
                        userPhoto!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Display fallback image if network image fails to load
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey[600],
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.grey[600],
                        ),
                      ),
              ),
            ),
            SizedBox(height: 20),

            // User name
            Text(
              userName ?? 'ব্যবহারকারী',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),

            // User phone
            if (userPhone != null)
              Text(
                userPhone!,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            SizedBox(height: 30),

            // Profile options
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildProfileOption(
                    icon: Icons.person,
                    title: 'প্রোফাইল তথ্য',
                    onTap: () {
                      // TODO: Implement profile info screen
                    },
                  ),
                  Divider(height: 1),
                  _buildProfileOption(
                    icon: Icons.lock,
                    title: 'পাসওয়ার্ড পরিবর্তন',
                    onTap: () {
                      Get.toNamed(AppRoutes.FORGETSCREEN);
                    },
                  ),
                  Divider(height: 1),
                  _buildProfileOption(
                    icon: Icons.logout,
                    title: 'লগ আউট',
                    textColor: Colors.red,
                    onTap: () {
                      _handleLogout();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? primaryColor),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          color: textColor ?? Colors.black87,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Future<void> _handleLogout() async {
    try {
      // Clear all stored tokens
      await TokenStorage.clearAll();

      // Navigate to login screen and remove all previous routes
      Get.offAllNamed(AppRoutes.LOGINSCREEN);
    } catch (e) {
      // Even if logout fails, we should still navigate to login
      Get.offAllNamed(AppRoutes.LOGINSCREEN);
    }
  }
}
