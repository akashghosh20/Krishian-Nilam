import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Core/appData.dart';
import '../../Core/AppRoutes.dart';

class PersistentBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const PersistentBottomNavBar({
    super.key,
    this.currentIndex = 0,
    this.onTap,
  });

  void _handleTap(int index) {
    if (onTap != null) {
      onTap!(index);
    } else {
      // Default navigation behavior
      switch (index) {
        case 0:
          Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
          // Navigate to home by setting page index
          break;
        case 1:
          Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
          // Navigate to orders
          break;
        case 2:
          Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
          // Navigate to auctions
          break;
        case 3:
          Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
          // Navigate to bids
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: navbarColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: navbarColor,
          selectedItemColor: navbarSelectColor,
          unselectedItemColor: navbarUnSelectColor,
          onTap: _handleTap,
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Image.asset(
                "assets/navbarhomeicon.png",
                height: 25,
                color:
                    currentIndex == 0 ? navbarSelectColor : navbarUnSelectColor,
              ),
              label: "হোম",
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                "assets/navbarordericon.png",
                height: 25,
                color:
                    currentIndex == 1 ? navbarSelectColor : navbarUnSelectColor,
              ),
              label: "অর্ডার সমূহ",
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                "assets/navbarbidicon.png",
                height: 25,
                color:
                    currentIndex == 2 ? navbarSelectColor : navbarUnSelectColor,
              ),
              label: "আমার নিলাম",
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                "assets/navbarmybidicon.png",
                height: 25,
                color:
                    currentIndex == 3 ? navbarSelectColor : navbarUnSelectColor,
              ),
              label: "আমার বিডসমুহ",
            ),
          ],
        ),
      ),
    );
  }
}
