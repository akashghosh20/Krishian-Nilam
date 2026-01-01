import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:krishianarot/Core/appData.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../Core/AppRoutes.dart';
import 'Home/HomeScreen.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  PageController pageController = PageController();
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: primaryColor,
        selectedItemColor: Colors.white,
        onTap: (index) {
          pageController.jumpToPage(index);
          setState(() {
            currentIndex = index;
          });
          // pageController.animateToPage(index, duration: Duration(seconds: 0), curve: Curves.ease);
        },
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.rss_feed),
            label: "Feed",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.bloodtype),
            label: "Blood",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: "Team",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.card_membership),
            label: "Card",
          ),
        ],
      ),
      body: PageView(
        controller: pageController,
        children: [
          HomeScreen(),
          HomeScreen(),
          HomeScreen(),
          HomeScreen(),
        ],
        physics: NeverScrollableScrollPhysics(),
      ),
    );
  }
}
