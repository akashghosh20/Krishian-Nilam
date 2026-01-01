import 'dart:io';

import 'package:http/http.dart' as http;

class RegisterMetadata {
  RegisterMetadata({
    required this.types,
    required this.districts,
    required this.policeStations,
    required this.unions,
  });

  final List<RegisterType> types;
  final List<RegisterDistrict> districts;
  final List<RegisterPoliceStation> policeStations;
  final List<RegisterUnion> unions;

  factory RegisterMetadata.fromJson(Map<String, dynamic> json) {
    final rawTypes = json['types'] as Map<String, dynamic>? ?? {};
    return RegisterMetadata(
      types: rawTypes.entries
          .map((e) => RegisterType(id: e.key, name: e.value?.toString() ?? ''))
          .where((type) => type.name.isNotEmpty)
          .toList(),
      districts: _parseList(
        json['districts'],
        (item) => RegisterDistrict.fromJson(item),
      ),
      policeStations: _parseList(
        json['police_stations'],
        (item) => RegisterPoliceStation.fromJson(item),
      ),
      unions: _parseList(
        json['unions'],
        (item) => RegisterUnion.fromJson(item),
      ),
    );
  }

  static List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) mapper,
  ) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(mapper)
          .toList(growable: false);
    }
    return <T>[];
  }
}

class RegisterType {
  RegisterType({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class RegisterDistrict {
  RegisterDistrict({
    required this.id,
    required this.title,
    required this.status,
  });

  final String id;
  final String title;
  final int status;

  factory RegisterDistrict.fromJson(Map<String, dynamic> json) {
    return RegisterDistrict(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      status: _parseInt(json['status']),
    );
  }
}

class RegisterPoliceStation {
  RegisterPoliceStation({
    required this.id,
    required this.districtId,
    required this.title,
    required this.status,
  });

  final String id;
  final String districtId;
  final String title;
  final int status;

  factory RegisterPoliceStation.fromJson(Map<String, dynamic> json) {
    return RegisterPoliceStation(
      id: json['id']?.toString() ?? '',
      districtId: json['district_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      status: _parseInt(json['status']),
    );
  }
}

class RegisterUnion {
  RegisterUnion({
    required this.id,
    required this.districtId,
    required this.policeStationId,
    required this.title,
    required this.status,
  });

  final String id;
  final String districtId;
  final String policeStationId;
  final String title;
  final int status;

  factory RegisterUnion.fromJson(Map<String, dynamic> json) {
    return RegisterUnion(
      id: json['id']?.toString() ?? '',
      districtId: json['district_id']?.toString() ?? '',
      policeStationId: json['police_station_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      status: _parseInt(json['status']),
    );
  }
}

class SendOtpResponse {
  SendOtpResponse({
    required this.otpId,
    this.resendAt,
  });

  final String otpId;
  final String? resendAt;

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      otpId: json['otp_id']?.toString() ?? '',
      resendAt: json['resend']?.toString(),
    );
  }
}

class ValidateOtpResponse {
  ValidateOtpResponse({
    required this.phoneVerificationToken,
  });

  final String phoneVerificationToken;

  factory ValidateOtpResponse.fromJson(Map<String, dynamic> json) {
    return ValidateOtpResponse(
      phoneVerificationToken:
          json['phone_verification_token']?.toString() ?? '',
    );
  }
}

class NidVerificationResponse {
  NidVerificationResponse({
    required this.nid,
    required this.name,
    required this.fatherName,
    required this.motherName,
    required this.permanentAddress,
    required this.dob,
  });

  final String nid;
  final String name;
  final String fatherName;
  final String motherName;
  final String permanentAddress;
  final String dob;

  factory NidVerificationResponse.fromJson(Map<String, dynamic> json) {
    return NidVerificationResponse(
      nid: json['nid']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      fatherName: json['father_name']?.toString() ?? '',
      motherName: json['mother_name']?.toString() ?? '',
      permanentAddress: json['permanent_address']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
    );
  }
}

class RegisterSubmitRequest {
  RegisterSubmitRequest({
    required this.phone,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.typeId,
    required this.districtId,
    required this.company,
    required this.address,
    required this.market,
    required this.termsAccepted,
    this.policeStationId,
    this.unionId,
    this.name,
    this.fatherName,
    this.motherName,
    this.nid,
    this.dob,
    this.nidFrontImage,
    this.nidBackImage,
    this.profileImage,
  });

  final String phone;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String typeId;
  final String districtId;
  final String company;
  final String address;
  final String market;
  final bool termsAccepted;
  final String? policeStationId;
  final String? unionId;
  final String? name;
  final String? fatherName;
  final String? motherName;
  final String? nid;
  final String? dob;
  final File? nidFrontImage;
  final File? nidBackImage;
  final File? profileImage;

  Map<String, String> toFields({required String phoneToken}) {
    // Ensure phone is always included and not empty
    final phoneValue = phone.trim();
    if (phoneValue.isEmpty) {
      throw ArgumentError('Phone number is required');
    }

    // Ensure terms is always included
    if (!termsAccepted) {
      throw ArgumentError('Terms and conditions must be accepted');
    }

    // Ensure email is always included and not empty
    final emailValue = email.trim();
    if (emailValue.isEmpty) {
      throw ArgumentError('Email is required');
    }

    return {
      'phone': phoneValue, // Always include phone
      'email': emailValue, // Always include email
      'password': password,
      'password_confirmation': passwordConfirmation,
      'type': typeId, // Changed from type_id to type
      'district_id': districtId,
      'company': company,
      'address': address, // Changed from current_address to address
      'market': market, // Changed from hat_bazar to market
      'terms':
          '1', // Laravel accepted rule expects '1', 'true', 'yes', 'on', or 'accepted'
      'phone_verification_token': phoneToken,
      if (policeStationId != null && policeStationId!.isNotEmpty)
        'police_station_id': policeStationId!,
      if (unionId != null && unionId!.isNotEmpty) 'union_id': unionId!,
      if (name != null && name!.isNotEmpty) 'name': name!,
      if (fatherName != null && fatherName!.isNotEmpty)
        'father_name': fatherName!,
      if (motherName != null && motherName!.isNotEmpty)
        'mother_name': motherName!,
      if (nid != null && nid!.isNotEmpty) 'nid': nid!,
      if (dob != null && dob!.isNotEmpty) 'dob': dob!,
    };
  }

  Future<List<http.MultipartFile?>> toFiles() async {
    final files = <http.MultipartFile?>[];
    if (nidFrontImage != null && await nidFrontImage!.exists()) {
      files.add(await http.MultipartFile.fromPath(
        'nid_front',
        nidFrontImage!.path,
      ));
    }
    if (nidBackImage != null && await nidBackImage!.exists()) {
      files.add(await http.MultipartFile.fromPath(
        'nid_back',
        nidBackImage!.path,
      ));
    }
    if (profileImage != null && await profileImage!.exists()) {
      files.add(await http.MultipartFile.fromPath(
        'photo', // Changed from profile_photo to photo
        profileImage!.path,
      ));
    }
    return files;
  }
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  return int.tryParse(value.toString()) ?? 0;
}
