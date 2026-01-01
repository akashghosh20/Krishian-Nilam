import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../Core/AppRoutes.dart';
import '../../../Core/api_exception.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController phoneTextEditingController = TextEditingController();
  TextEditingController passwordTextEditingController = TextEditingController();

  final CustomerApi _customerApi = CustomerApi();
  bool _isBusy = false;
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
    ));
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).padding.top,
            color: Colors.transparent,
          ),
          Container(
            height: Get.height - MediaQuery.of(context).padding.top,
            width: Get.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/roundedlogo.png",
                  width: Get.width / 3,
                ),
                SizedBox(
                  height: 60,
                ),
                Container(
                    width: Get.width / 1.5,
                    child: Text(
                      "মোবাইল নাম্বার",
                      style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                          color: Colors.black),
                    )),
                SizedBox(
                  height: 4,
                ),
                Container(
                  width: Get.width / 1.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: primaryColor),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.shade300,
                          blurRadius: 5,
                          spreadRadius: 0,
                          offset: Offset(0, 3))
                    ],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: TextField(
                    controller: phoneTextEditingController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintStyle: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                          color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.only(left: 10),
                    ),
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
                Container(
                    width: Get.width / 1.5,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "পাসওয়ার্ড",
                          style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 14,
                              color: Colors.black),
                        ),
                        InkWell(
                            onTap: () {
                              // TODO: Implement forgot password screen
                              // For now, we can show a snackbar or dialog
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        "Forgot password functionality to be implemented")),
                              );
                            },
                            child: Text(
                              "পাসওয়ার্ড ভুলে গিয়েছেন?",
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: primaryColor),
                            )),
                      ],
                    )),
                SizedBox(
                  height: 4,
                ),
                Container(
                  width: Get.width / 1.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: primaryColor),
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
                  child: TextField(
                    controller: passwordTextEditingController,
                    keyboardType: TextInputType.text,
                    obscureText: !_passwordVisible,
                    decoration: InputDecoration(
                      hintStyle: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                          color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.only(left: 10, right: 10),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: primaryColor,
                        ),
                        onPressed: () {
                          setState(() {
                            _passwordVisible = !_passwordVisible;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 60,
                ),
                InkWell(
                  onTap: _isBusy ? null : _handleLogin,
                  child: Container(
                    width: Get.width / 3,
                    height: 40,
                    decoration: BoxDecoration(
                      color: buttonColor,
                      border: Border.all(color: buttonColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade400,
                          blurRadius: 5,
                          spreadRadius: 0,
                          offset: Offset(0, 3),
                        )
                      ],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: _isBusy
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              "লগইন করুন",
                              style: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 14,
                                  color: Colors.white),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogin() async {
    final phone = phoneTextEditingController.text.trim();
    final password = passwordTextEditingController.text.trim();

    if (phone.isEmpty) {
      _showSnack("দয়া করে মোবাইল নাম্বার দিন");
      return;
    }
    if (password.isEmpty) {
      _showSnack("দয়া করে পাসওয়ার্ড দিন");
      return;
    }

    setState(() {
      _isBusy = true;
    });
    try {
      await _customerApi.login(phone: phone, password: password);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });
      Get.offAllNamed(AppRoutes.BOTTOMNAVBAR);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });
      _showSnack(_extractError(error), isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : buttonColor,
      ),
    );
  }

  String _extractError(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return "লগইনে সমস্যা হয়েছে, পুনরায় চেষ্টা করুন";
  }
}
