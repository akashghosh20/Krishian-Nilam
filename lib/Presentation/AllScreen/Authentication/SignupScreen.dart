import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../Core/AppRoutes.dart';
import '../../../Core/api_exception.dart';
import '../../../Core/appData.dart';
import '../../../Data/api/customer_api.dart';
import '../../../Data/models/register_models.dart';

enum SignupStep {
  sector,
  phone,
  otp,
  nidInfo,
  area,
  password,
  nidFront,
  nidBack,
  selfie,
  pending,
}

class SignupScreen extends StatefulWidget {
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final CustomerApi _customerApi = CustomerApi();
  final ImagePicker _imagePicker = ImagePicker();

  SignupStep _step = SignupStep.sector;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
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

  final TextEditingController nameController = TextEditingController();
  final TextEditingController fatherNameController = TextEditingController();
  final TextEditingController motherNameController = TextEditingController();
  final TextEditingController nidController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController hatBazarController = TextEditingController();
  final TextEditingController currentAddressController =
      TextEditingController();
  final TextEditingController companyController = TextEditingController();
  bool _termsAccepted = false;

  RegisterMetadata? _metadata;
  RegisterType? _selectedType;
  RegisterDistrict? _selectedDistrict;
  RegisterPoliceStation? _selectedPoliceStation;
  RegisterUnion? _selectedUnion;
  bool _isMetadataLoading = true;
  bool _isBusy = false;
  String? _otpId;
  String? _phoneVerificationToken;
  String? _phoneNumber; // Store phone number when sending OTP

  DateTime? _selectedDob;
  final DateFormat _dobFormatter = DateFormat('dd/MM/yyyy');

  File? _nidFrontImage;
  File? _nidBackImage;
  File? _selfieImage;

  @override
  void initState() {
    super.initState();
    _loadRegisterMetadata();
  }

  @override
  void dispose() {
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    otp1Controller.dispose();
    otp2Controller.dispose();
    otp3Controller.dispose();
    otp4Controller.dispose();
    nameController.dispose();
    fatherNameController.dispose();
    motherNameController.dispose();
    nidController.dispose();
    addressController.dispose();
    hatBazarController.dispose();
    currentAddressController.dispose();
    companyController.dispose();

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
          Expanded(
            child: _isMetadataLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildStepContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    if (_metadata == null && _step != SignupStep.pending) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
                    children: [
            const Text(
              "রেজিস্ট্রেশন তথ্য লোড করা যায়নি",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              label: "পুনরায় চেষ্টা করুন",
              onTap: _loadRegisterMetadata,
              primary: false,
            ),
          ],
        ),
      );
    }

    switch (_step) {
      case SignupStep.sector:
        return _buildSectorStep();
      case SignupStep.phone:
        return _buildPhoneStep();
      case SignupStep.otp:
        return _buildOtpStep();
      case SignupStep.nidInfo:
        return _buildNidInfoStep();
      case SignupStep.area:
        return _buildAreaStep();
      case SignupStep.password:
        return _buildPasswordStep();
      case SignupStep.nidFront:
        return _buildNidImageStep(
          title: "আপনার জাতীয় পরিচয়পত্রের সামনের পেইজ স্ক্যান করুন",
          image: _nidFrontImage,
          onPickGallery: () => _pickImage(ImageSource.gallery, (file) {
                        setState(() {
              _nidFrontImage = file;
            });
          }),
          onPickCamera: () => _pickImage(ImageSource.camera, (file) {
            setState(() {
              _nidFrontImage = file;
            });
          }),
          onBack: () => _setStep(SignupStep.password),
          onNext: () {
            if (_nidFrontImage == null) {
              _showSnack("দয়া করে সামনের পেইজের ছবি আপলোড করুন", error: true);
              return;
            }
            _setStep(SignupStep.nidBack);
          },
        );
      case SignupStep.nidBack:
        return _buildNidImageStep(
          title: "আপনার জাতীয় পরিচয়পত্রের পেছনের পেইজ স্ক্যান করুন",
          image: _nidBackImage,
          onPickGallery: () => _pickImage(ImageSource.gallery, (file) {
            setState(() {
              _nidBackImage = file;
            });
          }),
          onPickCamera: () => _pickImage(ImageSource.camera, (file) {
            setState(() {
              _nidBackImage = file;
            });
          }),
          onBack: () => _setStep(SignupStep.nidFront),
          onNext: () {
            if (_nidBackImage == null) {
              _showSnack("দয়া করে পেছনের পেইজের ছবি আপলোড করুন", error: true);
              return;
            }
            _setStep(SignupStep.selfie);
          },
        );
      case SignupStep.selfie:
        return _buildSelfieStep();
      case SignupStep.pending:
        return _buildPendingStep();
    }
  }

  Widget _buildSectorStep() {
    final types = _metadata?.types ?? [];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: Get.height * 0.12),
          const Text(
            "যোগ দিন কৃষিয়ানের সাথে,\nইনকামের পাশাপাশী নিজ এলাকার কৃষি উন্নয়নে ভূমিকা রাখুন\n\nআপনি কৃষিয়ানের কোন সেক্টরের সাথে কাজ করতে চান?",
            style: TextStyle(fontSize: 14, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          if (types.isEmpty)
            const Text(
              "কোন সেক্টর পাওয়া যায়নি",
              style: TextStyle(fontSize: 14, color: Colors.red),
            ),
          ...types.map(
            (type) => RadioListTile<String>(
              value: type.id,
              groupValue: _selectedType?.id,
              activeColor: primaryColor,
              title: Text(
                type.name,
                style: const TextStyle(fontSize: 14, color: Colors.black),
              ),
              onChanged: (value) {
                    setState(() {
                  _selectedType = _findTypeById(value);
                    });
                  },
            ),
          ),
          const SizedBox(height: 40),
          _buildActionButton(
            label: "পরবর্তী ধাপ",
            primary: false,
            onTap: () {
              if (_selectedType == null) {
                _showSnack("দয়া করে একটি সেক্টর নির্বাচন করুন", error: true);
                return;
              }
              _setStep(SignupStep.phone);
            },
          ),
          SizedBox(height: Get.height * 0.1),
        ],
      ),
    );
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
          const SizedBox(height: 4),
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
          const SizedBox(height: 16),
          _buildLabel("ইমেইল"),
          const SizedBox(height: 4),
          _buildInputContainer(
            child: TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                hintText: "example@email.com",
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
          const SizedBox(height: 16),
          _buildActionButton(
            label: "পেছনে যান",
            primary: false,
            onTap: () => _setStep(SignupStep.sector),
          ),
          SizedBox(height: Get.height * 0.1),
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
            onPressed: _isBusy ? null : () => _sendOtp(isResend: true),
            child: Text(
              "পুনরায় ও টি পি পাঠান",
              style: TextStyle(
                fontSize: 14,
                color: _isBusy ? Colors.grey : primaryColor,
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
            onTap: () => _setStep(SignupStep.phone),
          ),
          SizedBox(height: Get.height * 0.1),
        ],
      ),
    );
  }

  Widget _buildNidInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildLabel("আপনার জাতীয় পরিচয়পত্রের তথ্য", center: true),
          const SizedBox(height: 16),
          _buildLabel("নাম"),
          const SizedBox(height: 4),
          _buildInputContainer(
                        child: TextField(
              controller: nameController,
                          keyboardType: TextInputType.name,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("পিতার নাম"),
          const SizedBox(height: 4),
          _buildInputContainer(
                        child: TextField(
              controller: fatherNameController,
                          keyboardType: TextInputType.name,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("মাতার নাম"),
          const SizedBox(height: 4),
          _buildInputContainer(
                        child: TextField(
              controller: motherNameController,
                          keyboardType: TextInputType.name,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("স্থায়ী ঠিকানা"),
          const SizedBox(height: 4),
          _buildInputContainer(
                        child: TextField(
              controller: addressController,
                          keyboardType: TextInputType.streetAddress,
              minLines: 3,
              maxLines: 3,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("জন্ম তারিখ"),
          const SizedBox(height: 4),
          _buildInputContainer(
                        child: InkWell(
              onTap: _pickDob,
              child: SizedBox(
                            height: 40,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _selectedDob == null
                        ? "তারিখ নির্বাচন করুন"
                        : _dobFormatter.format(_selectedDob!),
                    style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("জাতীয় পরিচয়পত্র নাম্বার"),
          const SizedBox(height: 4),
          _buildInputContainer(
                        child: TextField(
              controller: nidController,
                          keyboardType: TextInputType.number,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: _isBusy
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 1.8),
                    )
                  : const Icon(Icons.verified, color: Colors.green),
              label: const Text("এনআইডি যাচাই করুন"),
              onPressed: _isBusy ? null : _verifyNid,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
              _buildActionButton(
                label: "পেছনে যান",
                primary: false,
                onTap: () => _setStep(SignupStep.otp),
              ),
              _buildActionButton(
                label: "পরবর্তী ধাপ",
                onTap: () => _setStep(SignupStep.area),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAreaStep() {
    final districts = _metadata?.districts ?? [];
    final policeStations = _filteredPoliceStations;
    final unions = _filteredUnions;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
              children: [
          const SizedBox(height: 24),
          _buildLabel("যে এলাকায় কাজ করতে চান তার বিস্তারিত", center: true),
          const SizedBox(height: 16),
          _buildLabel("জেলা"),
          const SizedBox(height: 4),
          _buildInputContainer(
                            child: DropdownButton<String>(
              value: _selectedDistrict?.id,
                              isExpanded: true,
              underline: const SizedBox(),
              hint: const Text("জেলা নির্বাচন করুন"),
              items: districts
                  .map(
                    (district) => DropdownMenuItem<String>(
                      value: district.id,
                      child: Text(district.title),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                                setState(() {
                  _selectedDistrict = _findDistrictById(value);
                  _selectedPoliceStation = null;
                  _selectedUnion = null;
                                });
                              },
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("থানা"),
          const SizedBox(height: 4),
          _buildInputContainer(
                            child: DropdownButton<String>(
              value: _selectedPoliceStation?.id,
                              isExpanded: true,
              underline: const SizedBox(),
              hint: const Text("থানা নির্বাচন করুন"),
              items: policeStations
                  .map(
                    (station) => DropdownMenuItem<String>(
                      value: station.id,
                      child: Text(station.title),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                                setState(() {
                  _selectedPoliceStation = _findPoliceStationById(value);
                  _selectedUnion = null;
                                });
                              },
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("ওয়ার্ড / ইউনিয়ন"),
          const SizedBox(height: 4),
          _buildInputContainer(
                            child: DropdownButton<String>(
              value: _selectedUnion?.id,
                              isExpanded: true,
              underline: const SizedBox(),
              hint: const Text("ওয়ার্ড / ইউনিয়ন নির্বাচন করুন"),
              items: unions
                  .map(
                    (union) => DropdownMenuItem<String>(
                      value: union.id,
                      child: Text(union.title),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                                setState(() {
                  _selectedUnion = _findUnionById(value);
                                });
                              },
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("কোম্পানির নাম"),
          const SizedBox(height: 4),
          _buildInputContainer(
                          child: TextField(
              controller: companyController,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("নিকটস্থ বাজার অথবা হাট"),
          const SizedBox(height: 4),
          _buildInputContainer(
            child: TextField(
              controller: hatBazarController,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("বর্তমানের বিস্তারিত ঠিকানা"),
          const SizedBox(height: 4),
          _buildInputContainer(
                          child: TextField(
              controller: currentAddressController,
              minLines: 3,
              maxLines: 3,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
              _buildActionButton(
                label: "পেছনে যান",
                primary: false,
                onTap: () => _setStep(SignupStep.nidInfo),
              ),
              _buildActionButton(
                label: "পরবর্তী ধাপ",
                onTap: _goToPasswordStep,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPasswordStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
              children: [
          const SizedBox(height: 48),
          Image.asset("assets/roundedlogo.png", width: Get.width / 3),
          const SizedBox(height: 40),
          _buildLabel("নতুন পাসওয়ার্ড দিন"),
          const SizedBox(height: 4),
          _buildInputContainer(
                  child: TextField(
              controller: passwordController,
                    obscureText: true,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabel("পুনরায় নতুন পাসওয়ার্ড দিন"),
          const SizedBox(height: 4),
          _buildInputContainer(
                  child: TextField(
              controller: confirmPasswordController,
                    obscureText: true,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
              _buildActionButton(
                label: "পেছনে যান",
                primary: false,
                onTap: () => _setStep(SignupStep.area),
              ),
              _buildActionButton(
                label: "পরবর্তী ধাপ",
                onTap: () {
                  if (!_validatePasswords()) return;
                  _setStep(SignupStep.nidFront);
                },
              ),
            ],
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildNidImageStep({
    required String title,
    required File? image,
    required VoidCallback onPickGallery,
    required VoidCallback onPickCamera,
    required VoidCallback onBack,
    required VoidCallback onNext,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
              children: [
          SizedBox(height: Get.height * 0.12),
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            width: Get.width / 1.5,
            height: Get.width / 3,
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
            child: image == null
                ? const SizedBox()
                : ClipRRect(
                    borderRadius: BorderRadius.circular(5.5),
                    child: Image.file(image, fit: BoxFit.cover),
                  ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    InkWell(
                onTap: onPickGallery,
                      child: Column(
                        children: [
                    Image.asset("assets/imageuploadicon.png", height: 60),
                    const SizedBox(height: 6),
                    Text(
                      "আপলোড করুন",
                      style: TextStyle(fontSize: 14, color: primaryColor),
                    ),
                        ],
                      ),
                    ),
                    InkWell(
                onTap: onPickCamera,
                      child: Column(
                        children: [
                    Image.asset("assets/imagecaptureicon.png", height: 60),
                    const SizedBox(height: 6),
                    Text(
                      "ছবি তুলুন",
                      style: TextStyle(fontSize: 14, color: primaryColor),
                    ),
                        ],
                      ),
                    ),
                  ],
                ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
              _buildActionButton(
                label: "পেছনে যান",
                primary: false,
                onTap: onBack,
              ),
              _buildActionButton(
                label: "পরবর্তী ধাপ",
                onTap: onNext,
              ),
            ],
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildSelfieStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
              children: [
          SizedBox(height: Get.height * 0.12),
          const Text(
            "আপনার প্রোফাইলের ছবি নির্বাচন করুন",
            style: TextStyle(fontSize: 14, color: Colors.black),
          ),
          const SizedBox(height: 32),
          Container(
            width: Get.width / 1.5,
            height: Get.width / 1.5,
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
            child: _selfieImage == null
                ? const SizedBox()
                : ClipRRect(
                    borderRadius: BorderRadius.circular(5.5),
                    child: Image.file(_selfieImage!, fit: BoxFit.cover),
                  ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    InkWell(
                onTap: () => _pickImage(ImageSource.gallery, (file) {
                          setState(() {
                    _selfieImage = file;
                          });
                }),
                      child: Column(
                        children: [
                    Image.asset("assets/imageuploadicon.png", height: 60),
                    const SizedBox(height: 6),
                    Text(
                      "আপলোড করুন",
                      style: TextStyle(fontSize: 14, color: primaryColor),
                    ),
                        ],
                      ),
                    ),
                    InkWell(
                onTap: () => _pickImage(
                  ImageSource.camera,
                  (file) {
                          setState(() {
                      _selfieImage = file;
                          });
                      },
                  preferredCamera: CameraDevice.front,
                ),
                      child: Column(
                        children: [
                    Image.asset("assets/selfieicon.png", height: 60),
                    const SizedBox(height: 6),
                    Text(
                      "সেলফি উঠান",
                      style: TextStyle(fontSize: 14, color: primaryColor),
                    ),
                        ],
                      ),
                    ),
                  ],
                ),
          const SizedBox(height: 32),
          Row(
                  children: [
              Checkbox(
                value: _termsAccepted,
                onChanged: (value) {
                        setState(() {
                    _termsAccepted = value ?? false;
                        });
                      },
                activeColor: primaryColor,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                        setState(() {
                      _termsAccepted = !_termsAccepted;
                        });
                      },
                  child: const Text(
                    "আমি শর্তাবলী এবং নীতিমালা মেনে চলতে সম্মত",
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
              _buildActionButton(
                label: "পেছনে যান",
                primary: false,
                onTap: () => _setStep(SignupStep.nidBack),
              ),
              _buildActionButton(
                label: "রেজিস্ট্রেশন সম্পন্ন করুন",
                onTap: _submitRegistration,
                showLoader: _isBusy,
              ),
            ],
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildPendingStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
          SizedBox(height: Get.height * 0.12),
          const Text(
            "ধন্যবাদ, রেজিস্ট্রেশন করার জন্য",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            "আপনার রিকয়েস্টটি পেন্ডিং রয়েছে।",
            style: TextStyle(fontSize: 14, color: primaryColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            "আমাদের প্রতিনিধি দ্রুত সময়ের মধ্যে যাচাই করে আপ্রুভ করবেন।",
            style: TextStyle(fontSize: 14, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          const Text(
            "যেকোন সাপোর্টের জন্য কল করুন",
            style: TextStyle(fontSize: 14, color: Colors.black),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            "০৯৬১৩৪৪৫৫৬৬",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildActionButton(
            label: "হোমে যান",
            onTap: () => Get.offAllNamed(AppRoutes.BOTTOMNAVBAR),
          ),
          SizedBox(height: Get.height * 0.1),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool center = false}) {
    return Align(
      alignment: center ? Alignment.center : Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: Colors.black),
      ),
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      width: Get.width / 1.2,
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
    final isEnabled = !showLoader;
    final double width = Get.width / widthFactor;
    final Color background = primary ? buttonColor : Colors.white;
    final Color border = primary ? buttonColor : buttonColor;
    final Color textColor = primary ? Colors.white : Colors.black;

    return InkWell(
      onTap: isEnabled ? onTap : null,
      child: Container(
        width: width,
        height: 42,
                        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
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
                  height: 20,
                  width: 20,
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
                    fontWeight: FontWeight.normal,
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

  Future<void> _loadRegisterMetadata() async {
    setState(() {
      _isMetadataLoading = true;
    });
    try {
      final metadata = await _customerApi.fetchRegisterMetadata();
      if (!mounted) return;
      setState(() {
        _metadata = metadata;
        _selectedType = metadata.types.isNotEmpty ? metadata.types.first : null;
        _isMetadataLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isMetadataLoading = false;
        _metadata = null;
      });
      _showSnack(_extractError(error), error: true);
    }
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnack("দয়া করে মোবাইল নাম্বার লিখুন", error: true);
      return;
    }
    setState(() {
      _isBusy = true;
    });
    try {
      final response = await _customerApi.sendOtp(phone: phone);
      if (!mounted) return;
      setState(() {
        _otpId = response.otpId;
        _phoneNumber = phone; // Store phone number for validation
        _isBusy = false;
        _step = SignupStep.otp;
      });
      _showSnack(isResend ? "ওটিপি পুনরায় পাঠানো হয়েছে" : "ওটিপি পাঠানো হয়েছে");
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });
      _showSnack(_extractError(error), error: true);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _collectOtp();
    if (otp.length < 4) {
      _showSnack("সম্পূর্ণ ওটিপি লিখুন", error: true);
      return;
    }
    // Use stored phone number or fallback to controller
    final phone = _phoneNumber ?? phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnack("মোবাইল নাম্বার পাওয়া যায়নি", error: true);
      return;
    }
    setState(() {
      _isBusy = true;
    });
    try {
      final response = await _customerApi.validateOtp(
        phone: phone,
        otp: otp,
        otpId: _otpId ?? "",
      );
      if (!mounted) return;
      setState(() {
        _phoneVerificationToken = response.phoneVerificationToken;
        _isBusy = false;
        _step = SignupStep.nidInfo;
      });
      _showSnack("ওটিপি ভেরিফাই হয়েছে");
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });
      _showSnack(_extractError(error), error: true);
    }
  }

  Future<void> _verifyNid() async {
    final nid = nidController.text.trim();
    if (nid.isEmpty) {
      _showSnack("দয়া করে এনআইডি নাম্বার লিখুন", error: true);
      return;
    }
    setState(() {
      _isBusy = true;
    });
    try {
      final response = await _customerApi.verifyNid(
        nid: nid,
        dob: _selectedDob != null ? _dobFormatter.format(_selectedDob!) : null,
      );
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        if (response.name.isNotEmpty) {
          nameController.text = response.name;
        }
        if (response.fatherName.isNotEmpty) {
          fatherNameController.text = response.fatherName;
        }
        if (response.motherName.isNotEmpty) {
          motherNameController.text = response.motherName;
        }
        if (response.permanentAddress.isNotEmpty) {
          addressController.text = response.permanentAddress;
        }
        if (response.dob.isNotEmpty) {
          _selectedDob = _parseDob(response.dob);
        }
      });
      _showSnack("এনআইডি তথ্য আপডেট হয়েছে");
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });
      _showSnack(_extractError(error), error: true);
    }
  }

  Future<void> _submitRegistration() async {
    if (_phoneVerificationToken == null || _phoneVerificationToken!.isEmpty) {
      _showSnack("ওটিপি ভেরিফাই করা হয়নি", error: true);
      return;
    }
    if (!_validatePasswords()) {
      return;
    }
    if (_selectedType == null) {
      _showSnack("একটি সেক্টর নির্বাচন করুন", error: true);
      return;
    }
    if (_selectedDistrict == null) {
      _showSnack("দয়া করে জেলা নির্বাচন করুন", error: true);
      return;
    }
    final company = companyController.text.trim();
    if (company.isEmpty) {
      _showSnack("কোম্পানির নাম দিন", error: true);
      return;
    }
    final address = currentAddressController.text.trim();
    if (address.isEmpty) {
      _showSnack("বর্তমানের বিস্তারিত ঠিকানা দিন", error: true);
      return;
    }
    final market = hatBazarController.text.trim();
    if (market.isEmpty) {
      _showSnack("নিকটস্থ বাজার অথবা হাট দিন", error: true);
      return;
    }
    if (!_termsAccepted) {
      _showSnack("শর্তাবলী এবং নীতিমালা গ্রহণ করুন", error: true);
      return;
    }
    if (_nidFrontImage == null || _nidBackImage == null) {
      _showSnack("এনআইডির উভয় পৃষ্ঠার ছবি প্রয়োজন", error: true);
      return;
    }
    if (_selfieImage == null) {
      _showSnack("দয়া করে প্রোফাইলের ছবি আপলোড করুন", error: true);
      return;
    }

    // Use stored phone number or fallback to controller
    final phone = _phoneNumber ?? phoneController.text.trim();
    if (phone.isEmpty) {
      _showSnack("মোবাইল নাম্বার পাওয়া যায়নি", error: true);
      return;
    }

    final email = emailController.text.trim();
    if (email.isEmpty) {
      _showSnack("ইমেইল দিন", error: true);
      return;
    }
    // Basic email validation
    if (!email.contains('@') || !email.contains('.')) {
      _showSnack("সঠিক ইমেইল দিন", error: true);
      return;
    }

    final request = RegisterSubmitRequest(
      phone: phone, // Use stored phone number
      email: email,
      password: passwordController.text.trim(),
      passwordConfirmation: confirmPasswordController.text.trim(),
      typeId: _selectedType!.id,
      districtId: _selectedDistrict!.id,
      company: company,
      address: address,
      market: market,
      termsAccepted: _termsAccepted,
      policeStationId: _selectedPoliceStation?.id.isEmpty ?? true
          ? null
          : _selectedPoliceStation?.id,
      unionId: _selectedUnion?.id.isEmpty ?? true ? null : _selectedUnion?.id,
      name: nameController.text.trim().isEmpty
          ? null
          : nameController.text.trim(),
      fatherName: fatherNameController.text.trim().isEmpty
          ? null
          : fatherNameController.text.trim(),
      motherName: motherNameController.text.trim().isEmpty
          ? null
          : motherNameController.text.trim(),
      nid: nidController.text.trim().isEmpty ? null : nidController.text.trim(),
      dob: _selectedDob != null ? _dobFormatter.format(_selectedDob!) : null,
      nidFrontImage: _nidFrontImage,
      nidBackImage: _nidBackImage,
      profileImage: _selfieImage,
    );

    setState(() {
      _isBusy = true;
    });
    try {
      await _customerApi.register(request: request);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _step = SignupStep.pending;
      });
      _showSnack("রেজিস্ট্রেশন সম্পন্ন হয়েছে");
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
      });
      _showSnack(_extractError(error), error: true);
    }
  }

  void _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDob = picked;
      });
    }
  }

  void _goToPasswordStep() {
    if (_selectedDistrict == null) {
      _showSnack("দয়া করে জেলা নির্বাচন করুন", error: true);
      return;
    }
    _setStep(SignupStep.password);
  }

  bool _validatePasswords() {
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (password.length < 6) {
      _showSnack("পাসওয়ার্ড অন্তত ৬ অক্ষরের হওয়া প্রয়োজন", error: true);
      return false;
    }
    if (password != confirmPassword) {
      _showSnack("পাসওয়ার্ড ও কনফার্ম পাসওয়ার্ড এক নয়", error: true);
      return false;
    }
    return true;
  }

  void _pickImage(
    ImageSource source,
    Function(File file) onPicked, {
    CameraDevice preferredCamera = CameraDevice.rear,
  }) async {
    final pickedFile = await _imagePicker.pickImage(
      source: source,
      preferredCameraDevice: preferredCamera,
      imageQuality: 90,
    );
    if (pickedFile != null) {
      onPicked(File(pickedFile.path));
    }
  }

  void _setStep(SignupStep step) {
    setState(() {
      _step = step;
    });
  }

  String _collectOtp() {
    return [
      otp1Controller.text.trim(),
      otp2Controller.text.trim(),
      otp3Controller.text.trim(),
      otp4Controller.text.trim(),
    ].join();
  }

  RegisterType? _findTypeById(String? id) {
    if (id == null) return null;
    for (final type in _metadata?.types ?? []) {
      if (type.id == id) return type;
    }
    return null;
  }

  RegisterDistrict? _findDistrictById(String? id) {
    if (id == null) return null;
    for (final district in _metadata?.districts ?? []) {
      if (district.id == id) return district;
    }
    return null;
  }

  RegisterPoliceStation? _findPoliceStationById(String? id) {
    if (id == null) return null;
    for (final station in _metadata?.policeStations ?? []) {
      if (station.id == id) return station;
    }
    return null;
  }

  RegisterUnion? _findUnionById(String? id) {
    if (id == null) return null;
    for (final union in _metadata?.unions ?? []) {
      if (union.id == id) return union;
    }
    return null;
  }

  List<RegisterPoliceStation> get _filteredPoliceStations {
    if (_selectedDistrict == null) return const <RegisterPoliceStation>[];
    return (_metadata?.policeStations ?? [])
        .where((station) => station.districtId == _selectedDistrict!.id)
        .toList();
  }

  List<RegisterUnion> get _filteredUnions {
    if (_selectedDistrict == null) return const <RegisterUnion>[];
    return (_metadata?.unions ?? []).where((union) {
      final matchesDistrict = union.districtId == _selectedDistrict!.id;
      if (!matchesDistrict) return false;
      if (_selectedPoliceStation == null || union.policeStationId.isEmpty) {
        return true;
      }
      return union.policeStationId == _selectedPoliceStation!.id;
    }).toList();
  }

  DateTime? _parseDob(String dobString) {
    try {
      return _dobFormatter.parse(dobString);
    } catch (_) {
      return null;
    }
  }

  void _showSnack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : primaryColor,
      ),
    );
  }

  String _extractError(Object error) {
    if (error is ApiException) {
      // Show validation errors from errors array if available
      if (error.errors != null) {
        if (error.errors is List) {
          final errorsList = error.errors as List;
          if (errorsList.isNotEmpty) {
            return errorsList.first.toString();
          }
        } else if (error.errors is Map) {
          final errorsMap = error.errors as Map;
          if (errorsMap.isNotEmpty) {
            // Get first error value
            final firstError = errorsMap.values.first;
            if (firstError is List && firstError.isNotEmpty) {
              return firstError.first.toString();
            } else if (firstError is String) {
              return firstError;
            }
          }
        }
      }
      return error.message;
    }
    if (error is StateError) {
      return "API URL কনফিগার করা হয়নি। অনুগ্রহ করে ডেভেলপারের সাথে যোগাযোগ করুন।";
    }
    return error.toString().contains('CUSTOMER_BASE_URL')
        ? "API URL কনফিগার করা হয়নি। অনুগ্রহ করে ডেভেলপারের সাথে যোগাযোগ করুন।"
        : "কিছু ভুল হয়েছে। অনুগ্রহ করে পুনরায় চেষ্টা করুন।";
  }
}
