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

import '../../../AllWidgets/mainAppBar.dart';
import '../../../AllWidgets/mainDrawer.dart';
import '../../../Core/appData.dart';

class UpdatePrice extends StatefulWidget {
  @override
  State<UpdatePrice> createState() => _UpdatePriceState();
}

class _UpdatePriceState extends State<UpdatePrice> {


  bool logoutLoader = false;

  TextEditingController bidPrice = TextEditingController();
  TextEditingController bidQuantity = TextEditingController();
  TextEditingController bidDetails = TextEditingController();

  int hour = 0;
  int min = 0;
  int sec = 0;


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
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 10,),
                Container(
                  width: Get.width-22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: primaryColor,  width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        Row(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("আপনার অনবোর্ড করা পণ্য সমূহ", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: fontColor),),
                          ],
                        ),
                        SizedBox(height: 35,),
                        Row(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: (Get.width - 40)/3,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\nপণ্য ১ঃ", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12),),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidPrice,
                                        keyboardType: TextInputType.text,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16,),
                            Container(
                              width: (Get.width - 40)/5,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("আজকের\nখুচরা মূল্য ", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12), textAlign: TextAlign.center,),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidQuantity,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16,),
                            Container(
                              width: (Get.width - 40)/5,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("আমার বিক্রয়\nমূল্য  ", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12), textAlign: TextAlign.center,),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidQuantity,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 1,),
                        Row(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: (Get.width - 40)/3,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\nপণ্য ২ঃ", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12),),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidPrice,
                                        keyboardType: TextInputType.text,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16,),
                            Container(
                              width: (Get.width - 40)/5,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\n", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12), textAlign: TextAlign.center,),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidQuantity,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16,),
                            Container(
                              width: (Get.width - 40)/5,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\n", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12), textAlign: TextAlign.center,),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidQuantity,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 1,),
                        Row(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: (Get.width - 40)/3,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\nপণ্য ৩ঃ", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12),),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidPrice,
                                        keyboardType: TextInputType.text,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16,),
                            Container(
                              width: (Get.width - 40)/5,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\n", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12), textAlign: TextAlign.center,),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidQuantity,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16,),
                            Container(
                              width: (Get.width - 40)/5,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text("\n", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12), textAlign: TextAlign.center,),
                                    ],
                                  ),
                                  SizedBox(height: 5,),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8.0),
                                        border: Border.all(color: primaryColor, width: 1)
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: TextField(
                                        // controller: bidQuantity,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: "",
                                          hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.normal, fontSize: 12),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 35,),
                        Row(mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: (){
                                Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
                              },
                              child: Container(
                                  height: 50,
                                  width: 150,
                                  decoration: BoxDecoration(
                                      color: primaryColor,
                                      borderRadius: BorderRadius.circular(8.0),
                                      border: Border.all(color: primaryColor, width: 1)
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    child: Center(child: Text("আপডেট ", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Colors.white), textAlign: TextAlign.center,)),
                                  )),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
      ),
    );
  }
}
