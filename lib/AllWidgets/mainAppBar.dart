import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Core/AppRoutes.dart';
import '../Core/token_storage.dart';

class MainAppBar extends StatefulWidget {
  final VoidCallback onMenuPressed;

  const MainAppBar({Key? key, required this.onMenuPressed}) : super(key: key);

  @override
  _MainAppBarState createState() => _MainAppBarState();
}

class _MainAppBarState extends State<MainAppBar> {
  String? userName;
  String? userPhoto;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final name = await TokenStorage.getUserName();
    final photo = await TokenStorage.getUserPhoto();

    if (mounted) {
      setState(() {
        userName = name;
        userPhoto = photo;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: userPhoto != null && userPhoto!.isNotEmpty
                      ? Image.network(
                          userPhoto!,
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
              SizedBox(width: 10),
              Text(
                "সাগতম,\n${userName ?? 'ব্যবহারকারী'}",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              )
            ],
          ),
          Row(
            children: [
              InkWell(
                onTap: () {
                  Get.toNamed(AppRoutes.NOTIFICATIONSCREEN);
                },
                child: Image.asset("assets/appbarnotificationicon.png",
                    height: 21),
              ),
              SizedBox(width: 20),
              InkWell(
                onTap: widget.onMenuPressed,
                child: Image.asset("assets/appbarmenuicon.png", height: 21),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
