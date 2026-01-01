import 'package:http/http.dart' as http;

import '../../Core/api_client.dart';
import '../../Core/api_exception.dart';
import '../../Core/token_storage.dart';
import '../models/auth_models.dart';
import '../models/auction_models.dart';
import '../models/catalog_models.dart';
import '../models/order_models.dart';
import '../models/register_models.dart';
import '../models/requisition_models.dart';

class CustomerApi {
  CustomerApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<RegisterMetadata> fetchRegisterMetadata() async {
    final json = await _client.get('/register', requiresAuth: false);
    return RegisterMetadata.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<SendOtpResponse> sendOtp({required String phone}) async {
    final json = await _client.post(
      '/send-otp',
      requiresAuth: false,
      body: {'phone': phone},
    );
    final data = SendOtpResponse.fromJson(json['data'] as Map<String, dynamic>);
    await TokenStorage.setOtpId(data.otpId);
    return data;
  }

  Future<ValidateOtpResponse> validateOtp({
    required String phone,
    required String otp,
    String? otpId,
  }) async {
    final trimmedPhone = phone.trim();
    if (trimmedPhone.isEmpty) {
      throw ApiException(
        message: 'Phone number is required.',
      );
    }
    final trimmedOtp = otp.trim();
    if (trimmedOtp.isEmpty) {
      throw ApiException(
        message: 'OTP is required.',
      );
    }
    final resolvedOtpId = otpId ?? await TokenStorage.getOtpId();
    if (resolvedOtpId == null || resolvedOtpId.isEmpty) {
      throw ApiException(
        message: 'OTP session missing. Please request a new OTP.',
      );
    }
    final json = await _client.post(
      '/validate-otp',
      requiresAuth: false,
      body: {
        'phone': trimmedPhone,
        'otp_id': resolvedOtpId,
        'otp': trimmedOtp,
      },
    );
    final data =
        ValidateOtpResponse.fromJson(json['data'] as Map<String, dynamic>);
    await TokenStorage.setPhoneVerificationToken(data.phoneVerificationToken);
    return data;
  }

  Future<NidVerificationResponse> verifyNid({
    required String nid,
    String? dob,
  }) async {
    final json = await _client.post(
      '/nid-verification',
      requiresAuth: false,
      body: {
        'nid': nid,
        if (dob != null) 'dob': dob,
      },
    );
    return NidVerificationResponse.fromJson(
        json['data'] as Map<String, dynamic>);
  }

  Future<void> register({
    required RegisterSubmitRequest request,
  }) async {
    final phoneToken = await TokenStorage.getPhoneVerificationToken();
    if (phoneToken == null || phoneToken.isEmpty) {
      throw ApiException(
        message: 'Phone number not verified. Please verify OTP first.',
      );
    }

    final fields = request.toFields(phoneToken: phoneToken);
    final files = (await request.toFiles())
        .whereType<http.MultipartFile>()
        .toList(growable: false);

    final response = await _client.multipart(
      '/register',
      requiresAuth: false,
      fields: fields,
      files: files,
    );

    final token = response is Map<String, dynamic>
        ? ((response['data'] as Map<String, dynamic>?)?['token'] as String?)
        : null;
    if (token != null && token.isNotEmpty) {
      await TokenStorage.setAuthToken(token);
    }
  }

  Future<RequestPasswordOtpResponse> requestPasswordResetOtp({
    required String phone,
  }) async {
    final json = await _client.post(
      '/request/password-reset/otp',
      requiresAuth: false,
      body: {'phone': phone},
    );
    return RequestPasswordOtpResponse.fromJson(
        json['data'] as Map<String, dynamic>);
  }

  Future<VerifyPasswordOtpResponse> verifyPasswordResetOtp({
    required String otp,
    required String otpId,
  }) async {
    final json = await _client.post(
      '/verify/password-reset/otp',
      requiresAuth: false,
      body: {
        'otp_id': otpId,
        'otp': otp,
      },
    );
    final data = VerifyPasswordOtpResponse.fromJson(
        json['data'] as Map<String, dynamic>);
    await TokenStorage.setOtpVerificationToken(data.otpVerificationToken);
    return data;
  }

  Future<void> resetPassword({
    required String newPassword,
    String? otpVerificationToken,
  }) async {
    final token =
        otpVerificationToken ?? await TokenStorage.getOtpVerificationToken();
    if (token == null || token.isEmpty) {
      throw ApiException(
        message: 'Password reset token missing. Verify OTP again.',
      );
    }
    await _client.post(
      '/password-reset',
      requiresAuth: false,
      body: {
        'password': newPassword,
        'token': token,
      },
    );
  }

  Future<LoginResponse> login({
    required String phone,
    required String password,
  }) async {
    final json = await _client.post(
      '/login',
      requiresAuth: false,
      body: {
        'phone': phone,
        'password': password,
      },
    );
    final data = LoginResponse.fromJson(json['data'] as Map<String, dynamic>);

    // Check if user is approved before storing token
    if (data.isApproved == false) {
      throw ApiException(
        message:
            'আপনার অ্যাকাউন্ট এখনও অনুমোদিত হয়নি। অনুগ্রহ করে অ্যাডমিন অনুমোদনের জন্য অপেক্ষা করুন।',
      );
    }

    await TokenStorage.setAuthToken(data.token);
    await TokenStorage.setUserPhone(phone); // Store phone number
    if (data.userName != null && data.userName!.isNotEmpty) {
      await TokenStorage.setUserName(data.userName!);
    }
    if (data.userPhoto != null && data.userPhoto!.isNotEmpty) {
      await TokenStorage.setUserPhoto(data.userPhoto!);
    }
    return data;
  }

  Future<void> logout() async {
    await TokenStorage.clearAll();
  }

  Future<CategoryListResponse> fetchCategories() async {
    final json = await _client.get('/category');
    return CategoryListResponse.fromJson(json['data']);
  }

  Future<ProductListResponse> fetchProducts({
    String? categoryId,
  }) async {
    final json = await _client.get(
      '/product',
      queryParameters: {
        if (categoryId != null && categoryId.isNotEmpty)
          'category_id': categoryId,
      },
    );
    return ProductListResponse.fromJson(json['data']);
  }

  Future<AuctionListResponse> fetchAuctions({
    String? productId,
    String? districtId,
    String? policeStationId,
    String? unionId,
    String? auctionNo,
  }) async {
    final json = await _client.get(
      '/auction',
      queryParameters: {
        if (productId != null) 'product_id': productId,
        if (districtId != null) 'district_id': districtId,
        if (policeStationId != null) 'police_station_id': policeStationId,
        if (unionId != null) 'union_id': unionId,
        if (auctionNo != null) 'auction_no': auctionNo,
      },
    );
    return AuctionListResponse.fromJson(json['data']);
  }

  Future<AuctionDetailResponse> fetchAuctionDetail(int auctionId) async {
    final json = await _client.get('/auction/$auctionId');
    return AuctionDetailResponse.fromJson(json['data']);
  }

  Future<BidListResponse> fetchBids({
    required int auctionId,
  }) async {
    final json = await _client.get('/auction/$auctionId/bid');
    return BidListResponse.fromJson(json['data']);
  }

  Future<BidListResponse> fetchMyBids() async {
    final json = await _client.get('/bid');
    return BidListResponse.fromJson(json['data']);
  }

  Future<void> createBid({
    required int auctionId,
    required BidSubmitRequest request,
  }) async {
    await _client.post(
      '/auction/$auctionId/bid',
      body: request.toJson(),
    );
  }

  Future<void> updateBid({
    required int auctionId,
    required int bidId,
    required BidSubmitRequest request,
  }) async {
    await _client.put(
      '/auction/$auctionId/bid/$bidId',
      body: request.toJson(),
    );
  }

  Future<void> cancelBid({
    required int auctionId,
    required int bidId,
  }) async {
    await _client.patch(
      '/auction/$auctionId/bid/$bidId/cancel',
    );
  }

  Future<void> deleteBid({
    required int auctionId,
    required int bidId,
  }) async {
    await _client.delete('/auction/$auctionId/bid/$bidId');
  }

  Future<BidDetailResponse> fetchBidDetail({
    required int auctionId,
    required int bidId,
  }) async {
    final json = await _client.get('/auction/$auctionId/bid/$bidId');
    return BidDetailResponse.fromJson(json['data']);
  }

  Future<RequisitionListResponse> fetchRequisitions({
    String? productId,
    String? districtId,
    String? policeStationId,
    String? unionId,
    String? auctionNo,
  }) async {
    final json = await _client.get(
      '/requisition',
      queryParameters: {
        if (productId != null) 'product_id': productId,
        if (districtId != null) 'district_id': districtId,
        if (policeStationId != null) 'police_station_id': policeStationId,
        if (unionId != null) 'union_id': unionId,
        if (auctionNo != null) 'auction_no': auctionNo,
      },
    );
    return RequisitionListResponse.fromJson(json['data']);
  }

  Future<RequisitionFormResponse> fetchRequisitionCreateForm() async {
    final json = await _client.get('/requisition/create');
    return RequisitionFormResponse.fromJson(json['data']);
  }

  Future<void> createRequisition({
    required RequisitionSubmitRequest request,
  }) async {
    await _client.post(
      '/requisition',
      body: request.toJson(),
    );
  }

  Future<RequisitionDetailResponse> fetchRequisitionDetail(int id) async {
    final json = await _client.get('/requisition/$id');
    return RequisitionDetailResponse.fromJson(json['data']);
  }

  Future<RequisitionFormResponse> fetchRequisitionEditForm(int id) async {
    final json = await _client.get('/requisition/$id/edit');
    return RequisitionFormResponse.fromJson(json['data']);
  }

  Future<void> updateRequisition({
    required int id,
    required RequisitionSubmitRequest request,
  }) async {
    await _client.put(
      '/requisition/$id',
      body: request.toJson(),
    );
  }

  Future<void> deleteRequisition(int id) async {
    await _client.delete('/requisition/$id');
  }

  Future<void> cancelRequisition(int id) async {
    await _client.patch('/requisition/$id/cancel');
  }

  // Order APIs
  Future<OrderListResponse> fetchOrders({String? status}) async {
    final json = await _client.get(
      '/order',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return OrderListResponse.fromJson(json['data']);
  }

  Future<OrderFormResponse> fetchOrderCreateForm() async {
    final json = await _client.get('/order/create');
    return OrderFormResponse.fromJson(json['data']);
  }

  Future<void> createOrder({required OrderSubmitRequest request}) async {
    await _client.post(
      '/order',
      body: request.toJson(),
    );
  }

  Future<OrderDetailResponse> fetchOrderDetail(int id) async {
    final json = await _client.get('/order/$id');
    return OrderDetailResponse.fromJson(json['data']);
  }

  Future<void> cancelOrder(int id) async {
    await _client.patch('/order/$id/cancel');
  }
}
