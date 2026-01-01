import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Core/appData.dart';
import '../../../Core/responsive.dart';
import '../../../Core/AppRoutes.dart';
import '../../../Core/token_storage.dart';
import '../../../Data/api/customer_api.dart';
import '../Auction/MyAuction.dart';
import '../Bid/MyBid.dart';
import '../Order/MyOrder.dart';
import '../Product/DirectProductPurchaseScreen.dart';
import 'HomeScreen.dart';
import 'cart_controller.dart';

class BottomNavbar extends StatefulWidget {
  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  int currentIndex = 0;
  final CustomerApi _customerApi = CustomerApi();

  PreferredSizeWidget _getCurrentAppBar() {
    switch (currentIndex) {
      case 0:
        return _buildAppBar('হোম', showDrawer: true);
      // case 1:
      //   return _buildAppBar('সব পণ্য', showDrawer: true);
      case 2:
        return _buildAppBar('অর্ডার সমূহ', showDrawer: true);
      case 3:
        return _buildAppBar('আমার নিলাম', showDrawer: true);
      case 4:
        return _buildAppBar('আমার বিডসমুহ', showDrawer: true);
      default:
        return _buildAppBar('হোম');
    }
  }

  PreferredSizeWidget _buildAppBar(String title, {bool showDrawer = false}) {
    return AppBar(
      backgroundColor: appbarColor,
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: Responsive.headingFontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      leading: showDrawer
          ? Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu,
                    color: Colors.white, size: Responsive.mediumIconSize),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            )
          : null,
      automaticallyImplyLeading: false,
      actions: [
        IconButton(
          icon: Icon(Icons.mail_outline,
              color: Colors.white, size: Responsive.mediumIconSize),
          onPressed: () {},
        ),
        IconButton(
          icon: Icon(Icons.notifications_outlined,
              color: Colors.white, size: Responsive.mediumIconSize),
          onPressed: () => Get.toNamed(AppRoutes.NOTIFICATIONSCREEN),
        ),
        _buildCartAction(),
        IconButton(
          icon: Icon(Icons.more_vert,
              color: Colors.white, size: Responsive.mediumIconSize),
          onPressed: () {
            // Show menu options
            showMenu(
              context: context,
              position: RelativeRect.fromLTRB(1000, 80, 0, 0),
              items: [
                PopupMenuItem(
                  child: Text('প্রোফাইল'),
                  onTap: () {
                    // Delay the execution to allow the menu to close
                    Future.delayed(Duration(milliseconds: 100), () {
                      // Navigate to user profile or settings screen
                      // For now, we'll navigate to the main screen
                      Get.toNamed(AppRoutes.BOTTOMNAVBAR);
                    });
                  },
                ),
                PopupMenuItem(
                  child: Text('সেটিংস'),
                  onTap: () {},
                ),
                PopupMenuItem(
                  child: Text('লগ আউট'),
                  onTap: () {
                    // Delay the execution to allow the menu to close
                    Future.delayed(Duration(milliseconds: 100), () {
                      _handleLogout();
                    });
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildCartAction() {
    if (!Get.isRegistered<CartController>()) {
      return IconButton(
        onPressed: () => Get.toNamed(AppRoutes.CARTSCREEN),
        icon: Icon(Icons.shopping_cart_outlined,
            color: Colors.white, size: Responsive.mediumIconSize),
      );
    }
    return GetBuilder<CartController>(
      builder: (controller) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => Get.toNamed(AppRoutes.CARTSCREEN),
              icon: Icon(Icons.shopping_cart_outlined,
                  color: Colors.white, size: Responsive.mediumIconSize),
            ),
            if (controller.totalQuantity > 0)
              Positioned(
                right: Responsive.wp(1.5),
                top: Responsive.hp(0.8),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.wp(1.5),
                    vertical: Responsive.hp(0.3),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius:
                        BorderRadius.all(Radius.circular(Responsive.sp(10))),
                  ),
                  child: Text(
                    controller.totalQuantity.toString(),
                    style: TextStyle(
                      fontSize: Responsive.smallFontSize,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _getCurrentAppBar(),
      drawer: currentIndex == 0 ||
              // currentIndex == 1 ||
              currentIndex == 2 ||
              currentIndex == 3 ||
              currentIndex == 4
          ? Drawer(
              child: Container(
                color: backgroundColor,
                child: FutureBuilder<Map<String, String?>>(
                  future: _getUserData(),
                  builder: (context, snapshot) {
                    final userData = snapshot.data ?? {};
                    final userName = userData['name'] ?? "ব্যবহারকারী";
                    final userPhoto = userData['photo'];

                    return ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        DrawerHeader(
                          decoration: BoxDecoration(color: appbarColor),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 60,
                                width: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(100),
                                  child:
                                      userPhoto != null && userPhoto.isNotEmpty
                                          ? Image.network(
                                              userPhoto,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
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
                              SizedBox(height: 10),
                              Text(
                                userName,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        ListTile(
                          leading: Icon(Icons.home, color: primaryColor),
                          title: Text('হোম'),
                          onTap: () {
                            Navigator.pop(context);
                            setState(() => currentIndex = 0);
                          },
                        ),
                        // ListTile(
                        //   leading:
                        //       Icon(Icons.shopping_bag, color: primaryColor),
                        //   title: Text('পণ্য'),
                        //   onTap: () {
                        //     Navigator.pop(context);
                        //     setState(() => currentIndex = 1);
                        //   },
                        // ),
                        ListTile(
                          leading: Icon(Icons.receipt, color: primaryColor),
                          title: Text('অর্ডার'),
                          onTap: () {
                            Navigator.pop(context);
                            setState(() => currentIndex = 2);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.gavel, color: primaryColor),
                          title: Text('নিলাম'),
                          onTap: () {
                            Navigator.pop(context);
                            setState(() => currentIndex = 3);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.list_alt, color: primaryColor),
                          title: Text('বিড'),
                          onTap: () {
                            Navigator.pop(context);
                            setState(() => currentIndex = 4);
                          },
                        ),
                        Divider(),
                        ListTile(
                          leading: Icon(Icons.logout, color: Colors.red),
                          title: Text('লগ আউট'),
                          onTap: () {
                            Navigator.pop(context);
                            _handleLogout();
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            )
          : null,
      body: IndexedStack(
        index: currentIndex,
        children: [
          _NoAppBarWrapper(child: HomeScreen()),
          // DirectProductPurchaseScreen(),
          _NoAppBarWrapper(child: MyOrder()),
          _NoAppBarWrapper(child: MyAuction()),
          _NoAppBarWrapper(child: MyBid()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: navbarColor,
        selectedItemColor: navbarSelectColor,
        unselectedItemColor: navbarUnSelectColor,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/navbarhomeicon.png",
              height: Responsive.mediumIconSize,
              color:
                  currentIndex == 0 ? navbarSelectColor : navbarUnSelectColor,
            ),
            label: "হোম",
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(
          //     Icons.shopping_bag,
          //     size: Responsive.mediumIconSize,
          //     color:
          //         currentIndex == 1 ? navbarSelectColor : navbarUnSelectColor,
          //   ),
          //   label: "পণ্য",
          // ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/navbarordericon.png",
              height: Responsive.mediumIconSize,
              color:
                  currentIndex == 2 ? navbarSelectColor : navbarUnSelectColor,
            ),
            label: "অর্ডার",
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/navbarbidicon.png",
              height: Responsive.mediumIconSize,
              color:
                  currentIndex == 3 ? navbarSelectColor : navbarUnSelectColor,
            ),
            label: "নিলাম",
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/navbarmybidicon.png",
              height: Responsive.mediumIconSize,
              color:
                  currentIndex == 4 ? navbarSelectColor : navbarUnSelectColor,
            ),
            label: "বিড",
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    try {
      // Call logout API to clear tokens
      await _customerApi.logout();

      // Navigate to login screen and remove all previous routes
      Get.offAllNamed(AppRoutes.LOGINSCREEN);
    } catch (e) {
      // Even if logout fails, we should still navigate to login
      Get.offAllNamed(AppRoutes.LOGINSCREEN);
    }
  }

  Future<Map<String, String?>> _getUserData() async {
    final name = await TokenStorage.getUserName();
    final photo = await TokenStorage.getUserPhoto();
    return {
      'name': name,
      'photo': photo,
    };
  }
}

// Wrapper to hide AppBar from child screens
class _NoAppBarWrapper extends StatelessWidget {
  final Widget child;

  const _NoAppBarWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: child,
    );
  }
}
