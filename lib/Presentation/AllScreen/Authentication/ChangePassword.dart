import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:http/http.dart' as http;
import '../../../Core/AppRoutes.dart';
import '../../../main.dart';
import '../../ad_helper.dart';

class ChangePassword extends StatefulWidget {

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  TextEditingController oldpasswordTextEditingController = TextEditingController();
  // TextEditingController emailTextEditingController = TextEditingController();

  TextEditingController newpasswordTextEditingController = TextEditingController();
  TextEditingController confirmpasswordTextEditingController = TextEditingController();
  TextEditingController OTPEditingController = TextEditingController();

  bool load = false;
  bool passwordVisible = true;
  bool password2Visible = true;
  bool password3Visible = true;
  String otp = "";


  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xffFF7F00),
        centerTitle: false,
        title:
        Text(
          "Change Password",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        automaticallyImplyLeading: false,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: Center(
            child: Container(
              width: context.width > 550 ? 550 : double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 15.0,
                  ),
                  Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 5.0,
                        ),
                        TextField(
                          controller: oldpasswordTextEditingController,
                          keyboardType: TextInputType.text,
                          obscuringCharacter: "*",
                          obscureText: passwordVisible,
                          decoration: InputDecoration(
                            labelText: "Current Password",
                            labelStyle: TextStyle(fontSize: 18.0),
                            border: OutlineInputBorder(),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 10.0,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                // Based on passwordVisible state choose the icon
                                passwordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Theme.of(context).primaryColorDark,
                              ),
                              onPressed: () {
                                // Update the state i.e. toogle the state of passwordVisible variable
                                setState(() {
                                  passwordVisible = !passwordVisible;
                                });
                              },
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 14.0,
                          ),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        TextField(
                          controller: OTPEditingController,
                          keyboardType: TextInputType.number,
                          // obscuringCharacter: "*",
                          // obscureText: passwordVisible,
                          decoration: InputDecoration(
                            labelText: "Verification Code",
                            labelStyle: TextStyle(fontSize: 18.0),
                            border: OutlineInputBorder(),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 10.0,
                            ),
                            // suffixIcon: IconButton(
                            //   icon: Icon(
                            //     // Based on passwordVisible state choose the icon
                            //     passwordVisible
                            //         ? Icons.visibility
                            //         : Icons.visibility_off,
                            //     color: Theme.of(context).primaryColorDark,
                            //   ),
                            //   onPressed: () {
                            //     // Update the state i.e. toogle the state of passwordVisible variable
                            //     setState(() {
                            //       passwordVisible = !passwordVisible;
                            //     });
                            //   },
                            // ),
                          ),
                          style: TextStyle(
                            fontSize: 14.0,
                          ),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        TextField(
                          controller: newpasswordTextEditingController,
                          keyboardType: TextInputType.text,
                          obscuringCharacter: "*",
                          obscureText: password2Visible,
                          decoration: InputDecoration(
                            labelText: "New Password",
                            labelStyle: TextStyle(fontSize: 18.0),
                            border: OutlineInputBorder(),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 10.0,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                // Based on passwordVisible state choose the icon
                                password2Visible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Theme.of(context).primaryColorDark,
                              ),
                              onPressed: () {
                                // Update the state i.e. toogle the state of passwordVisible variable
                                setState(() {
                                  password2Visible = !password2Visible;
                                });
                              },
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 14.0,
                          ),
                        ),
                        SizedBox(
                          height: 10.0,
                        ),
                        TextField(
                          controller: confirmpasswordTextEditingController,
                          keyboardType: TextInputType.text,
                          obscuringCharacter: "*",
                          obscureText: password3Visible,
                          decoration: InputDecoration(
                            labelText: "Confirm Password",
                            labelStyle: TextStyle(fontSize: 18.0),
                            border: OutlineInputBorder(),
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: 10.0,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                // Based on passwordVisible state choose the icon
                                password3Visible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Theme.of(context).primaryColorDark,
                              ),
                              onPressed: () {
                                // Update the state i.e. toogle the state of passwordVisible variable
                                setState(() {
                                  password3Visible = !password3Visible;
                                });
                              },
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 14.0,
                          ),
                        ),
                        SizedBox(
                          height: 20.0,
                        ),
                        load ? CircularProgressIndicator() : InkWell(
                          child: Container(
                            decoration: BoxDecoration(
                                borderRadius: new BorderRadius.circular(10.0),
                                color: Colors.deepOrange
                            ),
                            height: 50.0,
                            child: Center(
                              child: Text(
                                "Submit",
                                style: TextStyle(
                                    fontSize: 18.0,
                                    fontFamily: "bolt-semibold",
                                    color: Colors.white
                                ),
                              ),
                            ),
                          ),
                          onTap: () async {
                            if (newpasswordTextEditingController.text.length < 6) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(
                                    "Week Password!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),),
                                ),
                              );
                            } else if (oldpasswordTextEditingController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(
                                    "Invalid old password!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),),
                                ),
                              );
                            }
                            else {
                              if(otp == OTPEditingController.text){
                                if(newpasswordTextEditingController.text == confirmpasswordTextEditingController.text){
                                  setState(() {
                                    load = true;
                                  });
                                }
                                else{
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: Colors.red,
                                      content: Text(
                                        "New password and Confirm password must be same!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),),
                                    ),
                                  );
                                }
                              }
                              else{
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.red,
                                    content: Text(
                                      "Invalid OTP!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),),
                                  ),
                                );
                              }
                            }
                            print("clicked reset button");
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
