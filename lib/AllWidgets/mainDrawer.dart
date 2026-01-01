import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:krishianarot/Core/AppRoutes.dart';

import '../Core/appData.dart';
import '../Core/token_storage.dart';

Drawer buildDrawer(BuildContext context) {
  return Drawer(
    backgroundColor: fontColor,
    child: ListView(
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: fontColor,
          ),
          child: FutureBuilder<Map<String, String?>>(
            future: _getUserData(),
            builder: (context, snapshot) {
              final userData = snapshot.data ?? {};
              final userName = userData['name'] ?? "ব্যবহারকারী";
              final userPhone = userData['phone'] ?? "ফোন নম্বর নেই";
              final userPhoto = userData['photo'];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: userPhoto != null && userPhoto.isNotEmpty
                          ? Image.network(
                              userPhoto,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback to asset image if network image fails
                                return Image.asset(
                                  "assets/sampleprofilepicture.png",
                                  fit: BoxFit.cover,
                                );
                              },
                            )
                          : Image.asset(
                              "assets/sampleprofilepicture.png",
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    userName,
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 12),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    userPhone,
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 12),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(
          height: 20,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " নোটিফিকেশন",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " ইনবক্স",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " প্রোফাইল",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " অ্যাকাউন্ট",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {
            Get.back();
            Get.toNamed(AppRoutes.MYORDER);
          },
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " অর্ডার সমূহ",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " সরাসরি সাপোর্ট সেন্টার",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " রেফার করুন ইনকাম করুন",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " সেটিংস",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " প্রাইভেসি এবং শর্তাবলি",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " পেমেন্ট এবং রিটার্ন পলিসি",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        SizedBox(
          height: 30,
        ),
        InkWell(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.only(
              left: 10,
              right: 40,
            ),
            child: Row(
              children: [
                Text(
                  " লগ আউট",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
      ],
    ),
  );
}

Future<Map<String, String?>> _getUserData() async {
  final name = await TokenStorage.getUserName();
  final phone = await TokenStorage.getUserPhone();
  final photo = await TokenStorage.getUserPhoto();
  return {
    'name': name,
    'phone': phone,
    'photo': photo,
  };
}
