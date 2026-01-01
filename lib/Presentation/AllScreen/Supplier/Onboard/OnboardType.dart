import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:krishianarot/Core/AppRoutes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:readmore/readmore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../AllWidgets/mainAppBar.dart';
import '../../../../AllWidgets/mainDrawer.dart';
import '../../../../Core/appData.dart';

class SupplierOnboardType extends StatefulWidget {
  @override
  State<SupplierOnboardType> createState() => _SupplierOnboardTypeState();
}

class _SupplierOnboardTypeState extends State<SupplierOnboardType> {
  bool logoutLoader = false;

  TextEditingController bidPrice = TextEditingController();
  TextEditingController bidQuantity = TextEditingController();
  TextEditingController bidDetails = TextEditingController();

  int hour = 0;
  int min = 0;
  int sec = 0;

  int groupValue = 1;

  @override
  void initState() {
    super.initState();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      key: _scaffoldKey,
      drawer: buildDrawer(context),
      appBar: AppBar(
        backgroundColor: appbarColor,
        centerTitle: true,
        title: MainAppBar(onMenuPressed: _openDrawer),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "সরবরাহকারীর ধরন সিলেক্ট করুন",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: fontColor),
                  ),
                ],
              ),
              SizedBox(
                height: 30,
              ),
              Container(
                // color: Colors.red,
                width: Get.width / 1.5,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Radio(
                          focusColor: Theme.of(context).primaryColor,
                          hoverColor: Theme.of(context).primaryColor,
                          value: 1,
                          groupValue: groupValue,
                          onChanged: (value) {
                            setState(() {
                              groupValue = value!;
                              print(value);
                            });
                          },
                        ),
                        Text(
                          "কৃষক (উৎপাদনকারী)",
                          style: TextStyle(
                              fontSize: 14,
                              color: groupValue == 2
                                  ? Colors.black
                                  : primaryColor),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Radio(
                          value: 2,
                          groupValue: groupValue,
                          onChanged: (value) {
                            setState(() {
                              groupValue = value!;
                              print(value);
                            });
                          },
                        ),
                        Text(
                          "ব্যাপারী/আড়ৎদার",
                          style: TextStyle(
                              fontSize: 14,
                              color: groupValue == 1
                                  ? Colors.black
                                  : primaryColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 60,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                      width: Get.width / 3,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: primaryColor),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.grey.shade400,
                              blurRadius: 5,
                              spreadRadius: 0,
                              offset: Offset(0, 3))
                        ],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_back_ios,
                            color: primaryColor,
                            size: 14,
                          ),
                          Text(
                            " পেছনে যান",
                            style: TextStyle(
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                                color: primaryColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  InkWell(
                    onTap: () {
                      if (groupValue == 1) {
                        Get.toNamed(AppRoutes.FARMERONBOARD);
                      } else {
                        Get.toNamed(AppRoutes.BEPARIONBOARD);
                      }
                    },
                    child: Container(
                      width: Get.width / 3,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        border: Border.all(color: buttonColor),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.grey.shade400,
                              blurRadius: 5,
                              spreadRadius: 0,
                              offset: Offset(0, 3))
                        ],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "পরবর্তী ধাপ ",
                            style: TextStyle(
                                fontWeight: FontWeight.normal,
                                fontSize: 14,
                                color: Colors.white),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          )),
    );
  }
}
