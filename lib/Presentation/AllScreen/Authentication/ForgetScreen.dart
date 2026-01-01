import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../Core/AppRoutes.dart';
import '../../../Core/api_exception.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';

enum ForgetStep { phone, otp, password }

class ForgetScreen extends StatefulWidget {
  @override
  State<ForgetScreen> createState() => _ForgetScreenState();
}

class _ForgetScreenState extends State<ForgetScreen> {
  final CustomerApi _customerApi = CustomerApi();

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final TextEditingController otp1Controller = TextEditingController();
  final TextEditingController otp2Controller = TextEditingController();
  final TextEditingController otp3Controller = TextEditingController();
  final TextEditingController otp4Controller = TextEditingController();

  final FocusNode otp1Focus = FocusNode();
  final FocusNode otp2Focus = FocusNode();
  final FocusNode otp3Focus = FocusNode();
  final FocusNode otp4Focus = FocusNode();

  ForgetStep _step = ForgetStep.phone;
  bool _isBusy = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  String? _otpId;
  String? _otpVerificationToken;

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    otp1Controller.dispose();
    otp2Controller.dispose();
    otp3Controller.dispose();
    otp4Controller.dispose();

    otp1Focus.dispose();
    otp2Focus.dispose();
    otp3Focus.dispose();
    otp4Focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
    ));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).padding.top,
            color: Colors.transparent,
          ),
          Expanded(child: _buildStepContent()),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case ForgetStep.phone:
        return _buildPhoneStep();
      case ForgetStep.otp:
        return _buildOtpStep();
      case ForgetStep.password:
        return _buildPasswordStep();
    }
  }

  Widget _buildPhoneStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: Get.height * 0.12),
          Image.asset("assets/roundedlogo.png", width: Get.width / 3),
          const SizedBox(height: 50),
          _buildLabel("মোবাইল নাম্বার"),
          const SizedBox(height: 6),
          _buildInputContainer(
            child: TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: "01XXXXXXXXX",
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 40),
          _buildActionButton(
            label: "ও টি পি পাঠান",
            onTap: _sendOtp,
            showLoader: _isBusy,
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildOtpStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: Get.height * 0.12),
          Image.asset("assets/roundedlogo.png", width: Get.width / 3),
          const SizedBox(height: 24),
          const Text(
            "আপনার মোবাইল নাম্বারে ও টি পি পাঠানো হয়েছে\n৪ সংখ্যার ওটিপি দিন",
            style: TextStyle(fontSize: 14, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: Get.width / 1.5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildOtpBox(
                  controller: otp1Controller,
                  focusNode: otp1Focus,
                  nextFocusNode: otp2Focus,
                ),
                _buildOtpBox(
                  controller: otp2Controller,
                  focusNode: otp2Focus,
                  nextFocusNode: otp3Focus,
                  prevFocusNode: otp1Focus,
                ),
                _buildOtpBox(
                  controller: otp3Controller,
                  focusNode: otp3Focus,
                  nextFocusNode: otp4Focus,
                  prevFocusNode: otp2Focus,
                ),
                _buildOtpBox(
                  controller: otp4Controller,
                  focusNode: otp4Focus,
                  prevFocusNode: otp3Focus,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _isBusy ? null : _sendOtp,
            child: Text(
              "পুনরায় ও টি পি পাঠান",
              style: TextStyle(
                color: _isBusy ? Colors.grey : primaryColor,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildActionButton(
            label: "ভেরিফাই করুন",
            onTap: _verifyOtp,
            showLoader: _isBusy,
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            label: "পেছনে যান",
            primary: false,
            onTap: () => setState(() {
              _step = ForgetStep.phone;
            }),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildPasswordStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: Get.height * 0.12),
          Image.asset("assets/roundedlogo.png", width: Get.width / 3),
          const SizedBox(height: 50),
          _buildLabel("নতুন পাসওয়ার্ড দিন"),
          const SizedBox(height: 6),
          _buildInputContainer(
            child: TextField(
              controller: passwordController,
              keyboardType: TextInputType.text,
              obscureText: !_passwordVisible,
              decoration: InputDecoration(
                border: InputBorder.none,
                suffixIcon: IconButton(
                  icon: Icon(
                    _passwordVisible ? Icons.visibility : Icons.visibility_off,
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
          const SizedBox(height: 12),
          _buildLabel("পুনরায় নতুন পাসওয়ার্ড দিন"),
          const SizedBox(height: 6),
          _buildInputContainer(
            child: TextField(
              controller: confirmPasswordController,
              keyboardType: TextInputType.text,
              obscureText: !_confirmPasswordVisible,
              decoration: InputDecoration(
                border: InputBorder.none,
                suffixIcon: IconButton(
                  icon: Icon(
                    _confirmPasswordVisible
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: primaryColor,
                  ),
                  onPressed: () {
                    setState(() {
                      _confirmPasswordVisible = !_confirmPasswordVisible;
                    });
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          _buildActionButton(
            label: "পাসওয়ার্ড পরিবর্তন করুন",
            onTap: _resetPassword,
            showLoader: _isBusy,
            widthFactor: 2,
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            label: "পেছনে যান",
            primary: false,
            onTap: () => setState(() {
              _step = ForgetStep.otp;
            }),
            widthFactor: 2.2,
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Colors.black),
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      width: Get.width / 1.5,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: primaryColor),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: child,
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onTap,
    bool primary = true,
    bool showLoader = false,
    double widthFactor = 3,
  }) {
    final bool enabled = !showLoader;
    final double width = Get.width / widthFactor;
    final Color background = primary ? buttonColor : Colors.white;
    final Color textColor = primary ? Colors.white : Colors.black;

    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: width,
        height: 42,
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: buttonColor),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade400,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: showLoader
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      primary ? Colors.white : buttonColor,
                    ),
                  ),
                )
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor,
                  ),
                ),
        ),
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
        border: Border.all(color: primaryColor),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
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
          decoration:
              const InputDecoration(counterText: "", border: InputBorder.none),
          onChanged: (value) {
            if (value.length == 1 && nextFocusNode != null) {
              FocusScope.of(context).requestFocus(nextFocusNode);
            } else if (value.isEmpty && prevFocusNode != null) {
              FocusScope.of(context).requestFocus(prevFocusNode);
            }
          },
        ),
      ),
    );
  }

  Future<void> _sendOtp() async {
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnack("দয়া করে মোবাইল নাম্বার লিখুন", true);
      return;
    }
    setState(() => _isBusy = true);
    try {
      final response = await _customerApi.requestPasswordResetOtp(phone: phone);
      if (!mounted) return;
      setState(() {
        _otpId = response.otpId;
        _step = ForgetStep.otp;
        _isBusy = false;
      });
      _showSnack("ওটিপি পাঠানো হয়েছে", false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showSnack(_extractError(error), true);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _collectOtp();
    if (otp.length < 4 || _otpId == null) {
      _showSnack("সম্পূর্ণ ওটিপি লিখুন", true);
      return;
    }
    setState(() => _isBusy = true);
    try {
      final response = await _customerApi.verifyPasswordResetOtp(
        otp: otp,
        otpId: _otpId!,
      );
      if (!mounted) return;
      setState(() {
        _otpVerificationToken = response.otpVerificationToken;
        _step = ForgetStep.password;
        _isBusy = false;
      });
      _showSnack("ওটিপি ভেরিফাই হয়েছে", false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showSnack(_extractError(error), true);
    }
  }

  Future<void> _resetPassword() async {
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (password.length < 6) {
      _showSnack("পাসওয়ার্ড অন্তত ৬ অক্ষরের হতে হবে", true);
      return;
    }
    if (password != confirmPassword) {
      _showSnack("পাসওয়ার্ড ও কনফার্ম পাসওয়ার্ড এক নয়", true);
      return;
    }
    if (_otpVerificationToken == null || _otpVerificationToken!.isEmpty) {
      _showSnack("ওটিপি ভেরিফাই করা হয়নি", true);
      return;
    }

    setState(() => _isBusy = true);
    try {
      await _customerApi.resetPassword(
        newPassword: password,
        otpVerificationToken: _otpVerificationToken,
      );
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showSnack("পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে", false);
      Get.offAllNamed(AppRoutes.LANDINGSCREEN);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      _showSnack(_extractError(error), true);
    }
  }

  String _collectOtp() {
    return [
      otp1Controller.text.trim(),
      otp2Controller.text.trim(),
      otp3Controller.text.trim(),
      otp4Controller.text.trim(),
    ].join();
  }

  void _showSnack(String message, bool isError) {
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
    return "কিছু ভুল হয়েছে, পুনরায় চেষ্টা করুন";
  }
}
