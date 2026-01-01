import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  TokenStorage._();

  static const _authTokenKey = 'customer_auth_token';
  static const _phoneVerificationTokenKey = 'customer_phone_verification_token';
  static const _otpIdKey = 'customer_otp_id';
  static const _otpVerificationTokenKey = 'customer_otp_verification_token';
  static const _userPhoneKey = 'customer_user_phone';
  static const _userNameKey = 'customer_user_name';
  static const _userPhotoKey = 'customer_user_photo';

  static Future<void> setAuthToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_authTokenKey);
    } else {
      await prefs.setString(_authTokenKey, token);
    }
  }

  static Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  static Future<void> setPhoneVerificationToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_phoneVerificationTokenKey);
    } else {
      await prefs.setString(_phoneVerificationTokenKey, token);
    }
  }

  static Future<String?> getPhoneVerificationToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneVerificationTokenKey);
  }

  static Future<void> setOtpId(String? otpId) async {
    final prefs = await SharedPreferences.getInstance();
    if (otpId == null || otpId.isEmpty) {
      await prefs.remove(_otpIdKey);
    } else {
      await prefs.setString(_otpIdKey, otpId);
    }
  }

  static Future<String?> getOtpId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_otpIdKey);
  }

  static Future<void> setOtpVerificationToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_otpVerificationTokenKey);
    } else {
      await prefs.setString(_otpVerificationTokenKey, token);
    }
  }

  static Future<String?> getOtpVerificationToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_otpVerificationTokenKey);
  }

  static Future<void> setUserPhone(String? phone) async {
    final prefs = await SharedPreferences.getInstance();
    if (phone == null || phone.isEmpty) {
      await prefs.remove(_userPhoneKey);
    } else {
      await prefs.setString(_userPhoneKey, phone);
    }
  }

  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userPhoneKey);
  }

  static Future<void> setUserName(String? name) async {
    final prefs = await SharedPreferences.getInstance();
    if (name == null || name.isEmpty) {
      await prefs.remove(_userNameKey);
    } else {
      await prefs.setString(_userNameKey, name);
    }
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<void> setUserPhoto(String? photo) async {
    final prefs = await SharedPreferences.getInstance();
    if (photo == null || photo.isEmpty) {
      await prefs.remove(_userPhotoKey);
    } else {
      await prefs.setString(_userPhotoKey, photo);
    }
  }

  static Future<String?> getUserPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userPhotoKey);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
    await prefs.remove(_phoneVerificationTokenKey);
    await prefs.remove(_otpIdKey);
    await prefs.remove(_otpVerificationTokenKey);
    await prefs.remove(_userPhoneKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userPhotoKey);
  }
}
