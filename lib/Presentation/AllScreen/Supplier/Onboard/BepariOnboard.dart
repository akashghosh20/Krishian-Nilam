import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:krishianarot/AllWidgets/mainAppBar.dart';
import 'package:krishianarot/Core/AppRoutes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:readmore/readmore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../AllWidgets/mainDrawer.dart';
import '../../../../Core/appData.dart';


class BepariOnboard extends StatefulWidget {
  @override
  State<BepariOnboard> createState() => _BepariOnboardState();
}

class _BepariOnboardState extends State<BepariOnboard> {


  String status = "phone";

  TextEditingController otp1TextEditingController = TextEditingController();
  TextEditingController otp2TextEditingController = TextEditingController();
  TextEditingController otp3TextEditingController = TextEditingController();
  TextEditingController otp4TextEditingController = TextEditingController();

  final FocusNode otp1Focus = FocusNode();
  final FocusNode otp2Focus = FocusNode();
  final FocusNode otp3Focus = FocusNode();
  final FocusNode otp4Focus = FocusNode();

  File? nidFrontImage;
  File? nidBackImage;
  File? selfieImage;

  TextEditingController nameTextEditingController = TextEditingController();
  TextEditingController fatherNameTextEditingController = TextEditingController();
  TextEditingController motherNameTextEditingController = TextEditingController();
  TextEditingController addressTextEditingController = TextEditingController();
  TextEditingController nidTextEditingController = TextEditingController();

  String dob = "";

  List<String> districtList = ["জেলা", "ঢাকা", "চট্টগ্রাম", "সিলেট", "খুলনা", "রাজশাহী", "বরিশাল", "রংপুর", "ময়মনসিংহ"];
  String selectedDistrict = "জেলা";

  List<String> thanaList = ["থানা", "ঢাকা", "চট্টগ্রাম", "সিলেট", "খুলনা", "রাজশাহী", "বরিশাল", "রংপুর", "ময়মনসিংহ"];
  String selectedThana = "থানা";

  List<String> wardList = ["ওয়ার্ড / ইউনিয়ন", "ঢাকা", "চট্টগ্রাম", "সিলেট", "খুলনা", "রাজশাহী", "বরিশাল", "রংপুর", "ময়মনসিংহ"];
  String selectedWard = "ওয়ার্ড / ইউনিয়ন";

  TextEditingController hatBazarTextEditingController = TextEditingController();
  TextEditingController currentDetailedAddressTextEditingController = TextEditingController();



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
          padding: const EdgeInsets.all(20.0),
          child:
          status == "phone" ? Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: (Get.width - 40),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text("ব্যাপারীর  মোবাইল নাম্বার", style: TextStyle(color: fontColor, fontWeight: FontWeight.normal, fontSize: 12),),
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
              SizedBox(height: 50,),
              InkWell(
                onTap: (){
                  setState(() {
                    status = "otp";
                  });
                },
                child: Container(width: Get.width/3, height: 40,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    border: Border.all(color: buttonColor),
                    boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row( mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("ও টি পি পাঠান", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.white),),
                      // Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14,),
                    ],
                  ),),
              ),
            ],
          ) :
          status == "otp" ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 30,),
                Text("ব্যাপারীর মোবাইল নাম্বারে ও টি পি পাঠানো হয়েছে\n৪ সংখ্যার ওটিপি দিন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black), textAlign: TextAlign.center,),
                SizedBox(height: 30,),
                Container(
                  width: Get.width / 1.5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildOtpBox(
                        controller: otp1TextEditingController,
                        focusNode: otp1Focus,
                        nextFocusNode: otp2Focus,
                      ),
                      _buildOtpBox(
                        controller: otp2TextEditingController,
                        focusNode: otp2Focus,
                        nextFocusNode: otp3Focus,
                        prevFocusNode: otp1Focus,
                      ),
                      _buildOtpBox(
                        controller: otp3TextEditingController,
                        focusNode: otp3Focus,
                        nextFocusNode: otp4Focus,
                        prevFocusNode: otp2Focus,
                      ),
                      _buildOtpBox(
                        controller: otp4TextEditingController,
                        focusNode: otp4Focus,
                        prevFocusNode: otp3Focus,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30,),
                Text("পুনরায় ও টি পি পাঠান", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: primaryColor),),
                SizedBox(height: 30,),
                InkWell(
                  onTap: (){
                    //if otp verified successfully
                    setState(() {
                      status = "nidFront";
                    });
                  },
                  child: Container(width: Get.width/3, height: 40,
                    decoration: BoxDecoration(
                      color: buttonColor,
                      border: Border.all(color: buttonColor),
                      boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(child: Text("ভেরিফাই করুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.white),)),),
                ),
              ],
            ),
          ) :
          status == "nidFront" ? Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("আপনার জাতীয় পরিচয়পত্রের সামনের পেইজ স্ক্যান করুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
              SizedBox(height: 60,),
              Container(width: Get.width/1.5, height: Get.width/3,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: primaryColor),
                  boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: nidFrontImage == null ? SizedBox() : ClipRRect(borderRadius: BorderRadius.circular(5.5), child: Image.file(nidFrontImage!, fit: BoxFit.cover,)),
              ),
              SizedBox(height: 30,),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () async {
                      var pickedFile = await ImagePicker()
                          .pickImage(source: ImageSource.gallery);
                      if (pickedFile != null) {
                        setState(() {
                          nidFrontImage = File(pickedFile.path);
                        });
                      }
                    },
                    child: Column(
                      children: [
                        Image.asset("assets/imageuploadicon.png", height: 60,),
                        Text("আপলোড করুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: primaryColor),),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      var pickedFile = await ImagePicker()
                          .pickImage(source: ImageSource.camera);
                      if (pickedFile != null) {
                        setState(() {
                          nidFrontImage = File(pickedFile.path);
                        });
                      }
                    },
                    child: Column(
                      children: [
                        Image.asset("assets/imagecaptureicon.png", height: 60,),
                        Text("ছবি তুলুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: primaryColor),),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30,),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: (){
                      setState(() {
                        status = "otp";
                      });
                    },
                    child: Container(width: Get.width/3, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: buttonColor),
                        boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(Icons.arrow_back_ios, color: Colors.black, size: 14,),
                          Text("পেছনে যান ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                          Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                        ],
                      ),),
                  ),
                  InkWell(
                    onTap: (){
                      setState(() {
                        status = "nidBack";
                      });
                    },
                    child: Container(width: Get.width/3, height: 40,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        border: Border.all(color: buttonColor),
                        boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                          Text("পরবর্তী ধাপ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.white),),
                          Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14,),
                        ],
                      ),),
                  ),
                ],
              ),
            ],
          ) :
          status == "nidBack" ? Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("আপনার জাতীয় পরিচয়পত্রের পেছনের পেইজ স্ক্যান করুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
              SizedBox(height: 60,),
              Container(width: Get.width/1.5, height: Get.width/3,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: primaryColor),
                  boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: nidBackImage == null ? SizedBox() : ClipRRect(borderRadius: BorderRadius.circular(5.5), child: Image.file(nidBackImage!, fit: BoxFit.cover,)),
              ),
              SizedBox(height: 30,),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: () async {
                      var pickedFile = await ImagePicker()
                          .pickImage(source: ImageSource.gallery);
                      if (pickedFile != null) {
                        setState(() {
                          nidBackImage = File(pickedFile.path);
                        });
                      }
                    },
                    child: Column(
                      children: [
                        Image.asset("assets/imageuploadicon.png", height: 60,),
                        Text("আপলোড করুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: primaryColor),),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      var pickedFile = await ImagePicker()
                          .pickImage(source: ImageSource.camera);
                      if (pickedFile != null) {
                        setState(() {
                          nidBackImage = File(pickedFile.path);
                        });
                      }
                    },
                    child: Column(
                      children: [
                        Image.asset("assets/imagecaptureicon.png", height: 60,),
                        Text("ছবি তুলুন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: primaryColor),),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30,),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  InkWell(
                    onTap: (){
                      setState(() {
                        status = "nidFront";
                      });
                    },
                    child: Container(width: Get.width/3, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: buttonColor),
                        boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(Icons.arrow_back_ios, color: Colors.black, size: 14,),
                          Text("পেছনে যান ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                          Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                        ],
                      ),),
                  ),
                  InkWell(
                    onTap: (){
                      setState(() {
                        status = "nidInfo";
                      });
                    },
                    child: Container(width: Get.width/3, height: 40,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        border: Border.all(color: buttonColor),
                        boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                          Text("পরবর্তী ধাপ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.white),),
                          Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14,),
                        ],
                      ),),
                  ),
                ],
              ),
            ],
          ) :
          status == "nidInfo" ? SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 20,),
                Container(
                    width: Get.width/1.2,
                    child: Center(child: Text(" বিস্তারিত ঠিকানা দিন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),))),
                SizedBox(height: 20,),
                SingleChildScrollView(
                  child: Column(mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                          width: Get.width/1.2,
                          child: Text("নাম", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: nameTextEditingController,
                          keyboardType: TextInputType.name,
                          decoration: InputDecoration(
                            hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                          ),
                        ),
                      ),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("পিতার নাম", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: fatherNameTextEditingController,
                          keyboardType: TextInputType.name,
                          decoration: InputDecoration(
                            hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                          ),
                        ),
                      ),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("মাতার নাম", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: motherNameTextEditingController,
                          keyboardType: TextInputType.name,
                          decoration: InputDecoration(
                            hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                          ),
                        ),
                      ),
                      // SizedBox(height: 10,),
                      // Container(
                      //     width: Get.width/1.2,
                      //     child: Text("ঠিকানা", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      // SizedBox(height: 4,),
                      // Container(width: Get.width/1.2,
                      //   decoration: BoxDecoration(
                      //     color: Colors.white,
                      //     border: Border.all(color: primaryColor),
                      //     boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                      //     borderRadius: BorderRadius.circular(6),
                      //   ),
                      //   child: TextField(
                      //     minLines: 3, maxLines: 3,
                      //     controller: addressTextEditingController,
                      //     keyboardType: TextInputType.streetAddress,
                      //     decoration: InputDecoration(
                      //       hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                      //       border: InputBorder.none,
                      //       contentPadding: EdgeInsets.only(left: 10),
                      //     ),
                      //   ),
                      // ),
                      // SizedBox(height: 10,),
                      // Container(
                      //     width: Get.width/1.2,
                      //     child: Text("জন্ম তারিখ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      // SizedBox(height: 4,),
                      // Container(width: Get.width/1.2,
                      //   decoration: BoxDecoration(
                      //     color: Colors.white,
                      //     border: Border.all(color: primaryColor),
                      //     boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                      //     borderRadius: BorderRadius.circular(6),
                      //   ),
                      //   child: InkWell(
                      //     onTap: () async {
                      //       final DateTime? picked = await showDatePicker(
                      //         context: context,
                      //         initialDate: DateTime.now(),
                      //         firstDate: DateTime(1900),
                      //         lastDate: DateTime.now(),
                      //       );
                      //       if (picked != null) {
                      //         setState(() {
                      //           dob = picked.millisecondsSinceEpoch.toString();
                      //         });
                      //       }
                      //     },
                      //     child: Container(
                      //       height: 40,
                      //       child: Center(child: Text(dob == "" ? "তারিখ নির্বাচন করুন" : "${DateTime.fromMillisecondsSinceEpoch(int.parse(dob)).day}-${DateTime.fromMillisecondsSinceEpoch(int.parse(dob)).month}-${DateTime.fromMillisecondsSinceEpoch(int.parse(dob)).year}", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("জাতীয় পরিচয়পত্র নাম্বার", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: nidTextEditingController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                          ),
                        ),
                      ),
                      SizedBox(height: 60,),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          InkWell(
                            onTap: (){
                              setState(() {
                                status = "nidBack";
                              });
                            },
                            child: Container(width: Get.width/3, height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: buttonColor),
                                boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Icon(Icons.arrow_back_ios, color: Colors.black, size: 14,),
                                  Text("পেছনে যান ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                                  Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                                ],
                              ),),
                          ),
                          InkWell(
                            onTap: (){
                              setState(() {
                                status = "area";
                              });
                            },
                            child: Container(width: Get.width/3, height: 40,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                border: Border.all(color: buttonColor),
                                boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                                  Text("পরবর্তী ধাপ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.white),),
                                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14,),
                                ],
                              ),),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20,),
              ],
            ),
          ) :
          status == "area" ? Column(
            children: [
              SizedBox(height: 20,),
              Container(
                  width: Get.width/1.2,
                  child: Center(child: Text("যে এলাকায় কাজ করতে চান তার বিস্তারিত", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),))),
              SizedBox(height: 20,),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                          width: Get.width/1.2,
                          child: Text("জেলা", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: DropdownButton<String>(
                            underline: Container(),
                            isExpanded: true,
                            value: selectedDistrict,
                            icon: const Icon(Icons.keyboard_arrow_down),
                            iconSize: 24,
                            elevation: 16,
                            style: const TextStyle(color: Colors.black),
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedDistrict = newValue!;
                              });
                            },
                            items: districtList
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                              );
                            }).toList(),
                          ),
                        ),),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("থানা", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: DropdownButton<String>(
                            underline: Container(),
                            isExpanded: true,
                            value: selectedThana,
                            icon: const Icon(Icons.keyboard_arrow_down),
                            iconSize: 24,
                            elevation: 16,
                            style: const TextStyle(color: Colors.black),
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedThana = newValue!;
                              });
                            },
                            items: thanaList
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                              );
                            }).toList(),
                          ),
                        ),),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("ওয়ার্ড / ইউনিয়ন", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: selectedWard,
                            icon: const Icon(Icons.keyboard_arrow_down),
                            iconSize: 24,
                            elevation: 16,
                            underline: Container(),
                            style: const TextStyle(color: Colors.black),
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedWard = newValue!;
                              });
                            },
                            items: wardList
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                              );
                            }).toList(),
                          ),
                        ),),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("নিকটস্থ বাজার অথবা হাট", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          controller: hatBazarTextEditingController,
                          keyboardType: TextInputType.text,
                          decoration: InputDecoration(
                            hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                          ),
                        ),
                      ),
                      SizedBox(height: 10,),
                      Container(
                          width: Get.width/1.2,
                          child: Text("বিস্তারিত ঠিকানা", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),)),
                      SizedBox(height: 4,),
                      Container(width: Get.width/1.2,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: primaryColor),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: TextField(
                          minLines: 3, maxLines: 3,
                          controller: currentDetailedAddressTextEditingController,
                          keyboardType: TextInputType.streetAddress,
                          decoration: InputDecoration(
                            hintStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                          ),
                        ),
                      ),
                      SizedBox(height: 30,),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          InkWell(
                            onTap: (){
                              setState(() {
                                status = "nidInfo";
                              });
                            },
                            child: Container(width: Get.width/3, height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: buttonColor),
                                boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Icon(Icons.arrow_back_ios, color: Colors.black, size: 14,),
                                  Text("পেছনে যান ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.black),),
                                  Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                                ],
                              ),),
                          ),
                          InkWell(
                            onTap: (){
                              Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
                            },
                            child: Container(width: Get.width/3, height: 40,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                border: Border.all(color: buttonColor),
                                boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 5, spreadRadius: 0, offset: Offset(0, 3))],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row( mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Icon(Icons.arrow_forward_ios, color: Colors.transparent, size: 14,),
                                  Text("পরবর্তী ধাপ", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: Colors.white),),
                                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14,),
                                ],
                              ),),
                          ),
                        ],
                      ),
                      SizedBox(height: 20,)
                    ],
                  ),
                ),
              ),
            ],
          ) :
              SizedBox()
      ),
    );
  }

  Widget _buildOtpBox({
    required TextEditingController controller,
    required FocusNode focusNode,
    FocusNode? nextFocusNode,
    FocusNode? prevFocusNode,
  }) {
    return Container(
      width: Get.width / 8,
      height: Get.width / 8,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: primaryColor), // Use your primaryColor
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            spreadRadius: 0,
            offset: Offset(0, 3),
          )
        ],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            counterText: "", // Hides the length counter
            border: InputBorder.none,
          ),
          onChanged: (value) {
            // Move to next if a digit is entered
            if (value.length == 1 && nextFocusNode != null) {
              FocusScope.of(context).requestFocus(nextFocusNode);
            }
            // If user deletes the character, go back to the previous field
            else if (value.isEmpty && prevFocusNode != null) {
              FocusScope.of(context).requestFocus(prevFocusNode);
            }
          },
        ),
      ),
    );
  }
}
