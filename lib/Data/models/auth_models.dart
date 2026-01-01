class RequestPasswordOtpResponse {
  RequestPasswordOtpResponse({
    required this.otpId,
    this.resendAt,
  });

  final String otpId;
  final String? resendAt;

  factory RequestPasswordOtpResponse.fromJson(Map<String, dynamic> json) {
    return RequestPasswordOtpResponse(
      otpId: json['otp_id']?.toString() ?? '',
      resendAt: json['resend']?.toString(),
    );
  }
}

class VerifyPasswordOtpResponse {
  VerifyPasswordOtpResponse({
    required this.otpVerificationToken,
  });

  final String otpVerificationToken;

  factory VerifyPasswordOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyPasswordOtpResponse(
      otpVerificationToken: json['otp_verification_token']?.toString() ?? '',
    );
  }
}

class LoginResponse {
  LoginResponse({
    required this.token,
    required this.expiresAt,
    this.status,
    this.isApproved,
    this.userName,
    this.userPhoto,
  });

  final String token;
  final String expiresAt;
  final String? status;
  final bool? isApproved;
  final String? userName;
  final String? userPhoto;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    // Extract user data if present
    Map<String, dynamic>? userData;
    if (json['user'] is Map<String, dynamic>) {
      userData = json['user'] as Map<String, dynamic>;
    }

    // Check for approval status - can be 'status', 'is_approved', or 'approved'
    bool? approved;
    if (json.containsKey('is_approved')) {
      final value = json['is_approved'];
      if (value is bool) {
        approved = value;
      } else if (value is int) {
        approved = value == 1;
      } else if (value is String) {
        approved = value == '1' || value.toLowerCase() == 'true';
      }
    } else if (json.containsKey('approved')) {
      final value = json['approved'];
      if (value is bool) {
        approved = value;
      } else if (value is int) {
        approved = value == 1;
      } else if (value is String) {
        approved = value == '1' || value.toLowerCase() == 'true';
      }
    } else if (json.containsKey('status')) {
      final status = json['status']?.toString().toLowerCase();
      // Common status values: 'approved', 'pending', 'rejected', '1', '0'
      approved = status == 'approved' || status == '1' || status == 'active';
    } else if (userData != null && userData.containsKey('status')) {
      final status = userData['status']?.toString().toLowerCase();
      approved = status == 'approved' || status == '1' || status == 'active';
    }

    return LoginResponse(
      token: json['token']?.toString() ?? '',
      expiresAt: json['expires_at']?.toString() ?? '',
      status: json['status']?.toString(),
      isApproved: approved,
      userName: json['name']?.toString() ??
          json['user_name']?.toString() ??
          (userData != null
              ? (userData['name']?.toString() ??
                  userData['user_name']?.toString())
              : null),
      userPhoto: userData != null ? userData['photo']?.toString() : null,
    );
  }
}
