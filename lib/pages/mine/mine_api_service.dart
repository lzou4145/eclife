import 'package:dio/dio.dart';
import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/app_image_url.dart';
import 'package:eclife/common/app_loading.dart';
import 'package:eclife/pages/checkout/model/OrderModel.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';

class MineApiException implements Exception {
  final String message;

  MineApiException(this.message);

  @override
  String toString() => message;
}

class MineApiService {
  MineApiService._();

  static final MineApiService instance = MineApiService._();

  Future<dynamic> _request(
    String path, {
    String method = 'get',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool showLoading = true,
  }) async {
    final response = showLoading
        ? await AppLoading.wrap(
            NetworkManager().sendRequest(
              path: path,
              data: data,
              method: method,
              queryParameters: queryParameters,
            ),
          )
        : await NetworkManager().sendRequest(
            path: path,
            data: data,
            method: method,
            queryParameters: queryParameters,
          );
    if (response == null) {
      throw MineApiException('Network error. Please try again later.');
    }
    if (response['code'] != 200) {
      throw MineApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Request failed.',
      );
    }
    return response['result'];
  }

  Future<ProfileSummary> fetchProfileSummary({bool showLoading = true}) async {
    final result = await _request(
      'app/profile/summary',
      showLoading: showLoading,
    );
    return ProfileSummary.fromMap(_asMap(result));
  }

  Future<ProfileInfo> fetchProfileInfo({bool showLoading = true}) async {
    final result = await _request('app/profile/info', showLoading: showLoading);
    return ProfileInfo.fromMap(_asMap(result));
  }

  Future<void> updateBirthday({
    required String birthday,
    required bool showAgeOnProfile,
  }) async {
    await _request(
      'app/profile/birthday',
      method: 'post',
      data: {
        'birthday': birthday,
        'showAgeOnProfile': showAgeOnProfile ? 1 : 0,
      },
    );
  }

  Future<void> updatePhone(String phoneE164, {bool showLoading = true}) async {
    await _request(
      'app/profile/phone',
      method: 'post',
      data: {'phoneE164': phoneE164},
      showLoading: showLoading,
    );
  }

  Future<void> updateAvatar(String avatar) async {
    await _request(
      'app/profile/avatar',
      method: 'post',
      data: {'avatar': avatar},
    );
  }

  Future<String> uploadAvatar(String filePath) async {
    final response = await AppLoading.wrap(
      NetworkManager().sendRequest(
        path: 'app/common/upload/image?biz=profile&module=avatar',
        data: {'file': await MultipartFile.fromFile(filePath)},
        method: 'post',
        isForm: true,
      ),
    );
    if (response == null) {
      throw MineApiException('Image upload failed. Please try again later.');
    }
    if (response['code'] != 200) {
      throw MineApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Image upload failed.',
      );
    }
    final result = response['result'];
    if (result == null || result.toString().trim().isEmpty) {
      throw MineApiException('Image upload failed: missing image URL.');
    }
    return result.toString();
  }

  Future<void> updateGender(String gender) async {
    await _request(
      'app/profile/gender',
      method: 'post',
      data: {'gender': gender},
    );
  }

  Future<void> updateBio(String bio) async {
    await _request('app/profile/bio', method: 'post', data: {'bio': bio});
  }

  Future<void> updateNickname(
    String nickname, {
    bool showLoading = true,
  }) async {
    await _request(
      'app/profile/name',
      method: 'post',
      data: {'nickname': nickname},
      showLoading: showLoading,
    );
  }

  Future<void> updateLocation({
    required String country,
    required String state,
    required String city,
    required bool showOnProfile,
    bool showLoading = true,
  }) async {
    await _request(
      'app/profile/location',
      method: 'post',
      data: {
        'country': country,
        'state': state,
        'city': city,
        'showOnProfile': showOnProfile ? 1 : 0,
      },
      showLoading: showLoading,
    );
  }

  Future<List<AddressItem>> fetchAddresses({bool showLoading = true}) async {
    final result = await _request('app/address/list', showLoading: showLoading);
    return _asList(
      result,
    ).map((item) => AddressItem.fromMap(_asMap(item))).toList();
  }

  Future<AddressItem> fetchAddressDetail(
    String id, {
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/address/detail',
      queryParameters: {'id': id},
      showLoading: showLoading,
    );
    return AddressItem.fromMap(_asMap(result));
  }

  Future<AddressItem?> fetchDefaultShippingAddress() async {
    final result = await _request('app/address/defaultShipping');
    if (result == null) return null;
    return AddressItem.fromMap(_asMap(result));
  }

  Future<AddressItem?> fetchDefaultBillingAddress() async {
    final result = await _request('app/address/defaultBilling');
    if (result == null) return null;
    return AddressItem.fromMap(_asMap(result));
  }

  Future<void> saveAddress(
    AddressItem item, {
    required bool isEdit,
    bool showLoading = true,
  }) async {
    await _request(
      isEdit ? 'app/address/edit' : 'app/address/add',
      method: 'post',
      data: item.toRequestMap(),
      showLoading: showLoading,
    );
  }

  Future<void> deleteAddress(String id) async {
    await _request(
      'app/address/delete',
      method: 'post',
      queryParameters: {'id': id},
    );
  }

  Future<void> setDefaultAddress(String id) async {
    await _request(
      'app/address/setDefault',
      method: 'post',
      queryParameters: {'id': id},
    );
  }

  Future<String> fetchPolicyContent(String code) async {
    final response = await NetworkManager().sendRequest(
      path: 'app/policy/getPolicy',
      method: 'get',
      queryParameters: {'code': code},
    );
    if (response == null) {
      throw MineApiException('Network error. Please try again later.');
    }
    final apiCode = response['code'];
    final success =
        apiCode == 200 || apiCode == 0 || response['success'] == true;
    if (!success) {
      throw MineApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Request failed.',
      );
    }
    final content = (response['message'] ?? response['result'] ?? '')
        .toString();
    if (content.trim().isEmpty) {
      throw MineApiException('No policy content available.');
    }
    return content;
  }

  Future<PaymentCreateV2Resp> createOrderPayment(String orderNumber) async {
    final response = await NetworkManager().sendRequest(
      path: 'app/payment/create/biz/v2',
      method: 'post',
      data: {'bizId': orderNumber, 'bizType': 'ORDER'},
    );
    if (response == null) {
      throw MineApiException('Network error. Please try again later.');
    }
    final apiCode = response['code'];
    final success =
        apiCode == 200 || apiCode == 0 || response['success'] == true;
    if (!success) {
      throw MineApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Unable to create the payment order.',
      );
    }
    return PaymentCreateV2Resp.fromJson(_asMap(response['result']));
  }

  Future<CouponPage> fetchCoupons({
    required String status,
    int pageNo = 1,
    int pageSize = 20,
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/coupon/list',
      queryParameters: {
        'status': status,
        'pageNo': pageNo,
        'pageSize': pageSize,
      },
      showLoading: showLoading,
    );
    return CouponPage.fromMap(_asMap(result));
  }

  Future<void> redeemCoupon({
    required String code,
    required String deviceId,
    bool showLoading = true,
  }) async {
    await _request(
      'app/coupon/redeem',
      method: 'post',
      data: {'code': code, 'deviceId': deviceId},
      showLoading: showLoading,
    );
  }

  Future<PointsSummary> fetchPointsSummary() async {
    final result = await _request('app/points/summary');
    return PointsSummary.fromMap(_asMap(result));
  }

  Future<int> fetchAvailablePoints({bool showLoading = true}) async {
    final result = await _request(
      'app/points/available',
      showLoading: showLoading,
    );
    return _asInt(result);
  }

  Future<List<PointsRuleItem>> fetchPointsRules() async {
    final result = await _request('app/points/rules');
    return _asList(
      result,
    ).map((item) => PointsRuleItem.fromMap(_asMap(item))).toList();
  }

  Future<PointsLedgerPage> fetchPointsLedger({
    String? type,
    int pageNo = 1,
    int pageSize = 20,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageNo': pageNo,
      'pageSize': pageSize,
    };
    if ((type ?? '').isNotEmpty) {
      queryParameters['type'] = type;
    }
    final result = await _request(
      'app/points/ledger',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return PointsLedgerPage.fromMap(_asMap(result));
  }

  Future<GiftOrderPage> fetchGiftOrders({
    int pageNo = 1,
    int pageSize = 20,
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/gift/redeem/orders',
      queryParameters: {'pageNo': pageNo, 'pageSize': pageSize},
      showLoading: showLoading,
    );
    return GiftOrderPage.fromMap(_asMap(result));
  }

  Future<GiftItemPage> fetchGiftItems({
    String? category,
    String keyword = '',
    int pageNo = 1,
    int pageSize = 20,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageNo': pageNo,
      'pageSize': pageSize,
    };
    if ((category ?? '').isNotEmpty) {
      queryParameters['category'] = category;
    }
    if (keyword.trim().isNotEmpty) {
      queryParameters['keyword'] = keyword.trim();
    }
    final result = await _request(
      'app/gift/items',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return GiftItemPage.fromMap(_asMap(result));
  }

  Future<GiftItem> fetchGiftItemDetail(
    String id, {
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/gift/items/$id',
      showLoading: showLoading,
    );
    return GiftItem.fromMap(_asMap(result));
  }

  Future<RedeemSubmitResult> submitGiftRedeem({
    required GiftRedeemSubmitRequest request,
  }) async {
    final result = await _request(
      'app/gift/redeem/submit',
      method: 'post',
      data: request.toMap(),
    );
    return RedeemSubmitResult.fromMap(_asMap(result));
  }

  Future<GiftOrderDetail> fetchGiftOrderDetail(String id) async {
    final result = await _request('app/gift/redeem/orders/$id');
    return GiftOrderDetail.fromMap(_asMap(result));
  }

  Future<GiftOrderStatusSummary> fetchGiftOrderStatusSummary() async {
    final result = await _request('app/gift/redeem/status/summary');
    return GiftOrderStatusSummary.fromMap(_asMap(result));
  }

  Future<OrderPage> fetchOrders({
    int pageNo = 1,
    int pageSize = 20,
    int? orderStatus,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageNo': pageNo,
      'pageSize': pageSize,
    };
    if (orderStatus != null) {
      queryParameters['orderStatus'] = orderStatus;
    }
    final result = await _request(
      'app/order/list',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return OrderPage.fromMap(_asMap(result));
  }

  Future<OrderDetail> fetchOrderDetail(
    String orderNumber, {
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/order/detail',
      queryParameters: {'orderNumber': orderNumber},
      showLoading: showLoading,
    );
    return OrderDetail.fromMap(_asMap(result));
  }

  Future<void> cancelOrder(String orderNumber) async {
    await _request(
      'app/order/cancel',
      method: 'post',
      queryParameters: {'orderNumber': orderNumber},
    );
  }

  Future<void> submitReview({
    required String orderNumber,
    required String orderItemId,
    required int score,
    required String content,
    List<String> images = const [],
  }) async {
    await _request(
      'app/order/reviews',
      method: 'post',
      data: {
        'orderNumber': orderNumber,
        'items': [
          {
            'orderItemId': orderItemId,
            'score': score,
            'content': content,
            'images': images,
          },
        ],
      },
    );
  }

  Future<InviteOverview> fetchInviteOverview({bool showLoading = true}) async {
    final result = await _request(
      'app/inviteCode/overview',
      showLoading: showLoading,
    );
    return InviteOverview.fromMap(_asMap(result));
  }

  Future<InviteRecordPage> fetchInviteRecords({
    int pageNo = 1,
    int pageSize = 20,
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/inviteCode/records',
      queryParameters: {'pageNo': pageNo, 'pageSize': pageSize},
      showLoading: showLoading,
    );
    return InviteRecordPage.fromMap(_asMap(result));
  }

  Future<List<HelpCategory>> fetchHelpCategories({
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/helpCenter/faq/category/list',
      showLoading: showLoading,
    );
    final list = result is Map
        ? _asList(_asMap(result)['records'] ?? _asMap(result)['list'] ?? result)
        : _asList(result);
    return list.map((item) => HelpCategory.fromMap(_asMap(item))).toList();
  }

  Future<List<HelpQuestion>> fetchHelpQuestions(
    String categoryId, {
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/helpCenter/faq/question/list',
      queryParameters: {'categoryId': categoryId},
      showLoading: showLoading,
    );
    final list = result is Map
        ? _asList(_asMap(result)['records'] ?? _asMap(result)['list'] ?? result)
        : _asList(result);
    return list.map((item) => HelpQuestion.fromMap(_asMap(item))).toList();
  }

  Future<HelpQuestionDetail> fetchHelpQuestionDetail(String id) async {
    final result = await _request(
      'app/helpCenter/faq/detail',
      queryParameters: {'id': id},
    );
    return HelpQuestionDetail.fromMap(_asMap(result));
  }

  Future<NotificationSettings> fetchNotificationSettings({
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/notify/setting',
      showLoading: showLoading,
    );
    return NotificationSettings.fromMap(_asMap(result));
  }

  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    await _request(
      'app/notify/setting',
      method: 'post',
      data: settings.toRequestMap(),
    );
  }

  Future<QrCodeInfo> fetchMyQrCode({bool showLoading = true}) async {
    final result = await _request('app/qrcode/me', showLoading: showLoading);
    return QrCodeInfo.fromMap(_asMap(result));
  }

  Future<void> scanQrLoginScene({
    required String sceneId,
    required String type,
    required String ts,
    required String nonce,
    required String v,
    required String sig,
    bool showLoading = true,
  }) async {
    await _request(
      'app/consumer/qrLogin/scene/$sceneId/scan',
      method: 'post',
      queryParameters: {
        'type': type,
        'ts': ts,
        'nonce': nonce,
        'v': v,
        'sig': sig,
      },
      showLoading: showLoading,
    );
  }

  Future<void> confirmQrLoginScene({
    required String sceneId,
    required String type,
    required String ts,
    required String nonce,
    required String v,
    required String sig,
    bool showLoading = true,
  }) async {
    await _request(
      'app/consumer/qrLogin/scene/$sceneId/confirm',
      method: 'post',
      queryParameters: {
        'type': type,
        'ts': ts,
        'nonce': nonce,
        'v': v,
        'sig': sig,
      },
      showLoading: showLoading,
    );
  }

  Future<CursorContentPage> fetchDrafts({
    String type = 'POST',
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/draft/pageList',
      queryParameters: {'type': type},
      showLoading: showLoading,
    );
    return CursorContentPage.fromMap(_asMap(result));
  }

  Future<CursorContentPage> fetchHistory({
    String userId = '',
    String cursor = '',
    int limit = 20,
    int? pageSize,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'limit': limit,
      'pageSize': pageSize ?? limit,
    };
    if (userId.trim().isNotEmpty) {
      queryParameters['userId'] = userId.trim();
    }
    if (cursor.trim().isNotEmpty) {
      queryParameters['cursor'] = cursor.trim();
    }
    final result = await _request(
      'app/profile/history/pageList',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return CursorContentPage.fromMap(_asMap(result));
  }

  Future<CursorContentPage> fetchIdeas({
    String userId = '',
    String sessionId = '',
    String cursor = '',
    int pageSize = 20,
    bool refresh = true,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageSize': pageSize,
      'refresh': refresh,
    };
    if (userId.trim().isNotEmpty) {
      queryParameters['userId'] = userId.trim();
    }
    if (sessionId.trim().isNotEmpty) {
      queryParameters['sessionId'] = sessionId.trim();
    }
    if (cursor.trim().isNotEmpty) {
      queryParameters['cursor'] = cursor.trim();
    }
    final result = await _request(
      'app/profile/ideas/pageList',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return CursorContentPage.fromMap(_asMap(result));
  }

  Future<CursorContentPage> fetchPosts({
    String userId = '',
    String sessionId = '',
    String cursor = '',
    int pageSize = 20,
    bool refresh = true,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageSize': pageSize,
      'refresh': refresh,
    };
    if (userId.trim().isNotEmpty) {
      queryParameters['userId'] = userId.trim();
    }
    if (sessionId.trim().isNotEmpty) {
      queryParameters['sessionId'] = sessionId.trim();
    }
    if (cursor.trim().isNotEmpty) {
      queryParameters['cursor'] = cursor.trim();
    }
    final result = await _request(
      'app/profile/post/pageList',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return CursorContentPage.fromMap(_asMap(result));
  }

  Future<CursorContentPage> fetchCollections({
    String userId = '',
    String cursor = '',
    int limit = 20,
    int? pageSize,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'limit': limit,
      'pageSize': pageSize ?? limit,
    };
    if (userId.trim().isNotEmpty) {
      queryParameters['userId'] = userId.trim();
    }
    if (cursor.trim().isNotEmpty) {
      queryParameters['cursor'] = cursor.trim();
    }
    final result = await _request(
      'app/profile/collect/pageList',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return CursorContentPage.fromMap(_asMap(result));
  }

  Future<FollowUserPage> fetchFollowingUsers({
    String consumerId = '',
    String search = '',
    int pageNo = 1,
    int pageSize = 10,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageNo': pageNo,
      'pageSize': pageSize,
    };
    if (consumerId.trim().isNotEmpty) {
      queryParameters['consumerId'] = consumerId.trim();
    }
    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }
    final result = await _request(
      'app/profile/follower/following',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return FollowUserPage.fromMap(_asMap(result));
  }

  Future<FollowUserPage> fetchFollowerUsers({
    String consumerId = '',
    String search = '',
    int pageNo = 1,
    int pageSize = 10,
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{
      'pageNo': pageNo,
      'pageSize': pageSize,
    };
    if (consumerId.trim().isNotEmpty) {
      queryParameters['consumerId'] = consumerId.trim();
    }
    if (search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }
    final result = await _request(
      'app/profile/follower/fans',
      queryParameters: queryParameters,
      showLoading: showLoading,
    );
    return FollowUserPage.fromMap(_asMap(result));
  }

  Future<CartPageData> fetchCartPage({
    String sessionId = '',
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{};
    if (sessionId.trim().isNotEmpty) {
      queryParameters['sessionId'] = sessionId.trim();
    }
    final result = await _request(
      'app/cart/items',
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
      showLoading: showLoading,
    );
    return CartPageData.fromMap(_asMap(result));
  }

  Future<CartSummary> fetchCartSummary({
    String sessionId = '',
    bool showLoading = true,
  }) async {
    final queryParameters = <String, dynamic>{};
    if (sessionId.trim().isNotEmpty) {
      queryParameters['sessionId'] = sessionId.trim();
    }
    final result = await _request(
      'app/cart/items/summary',
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
      showLoading: showLoading,
    );
    return CartSummary.fromMap(_asMap(result));
  }

  Future<void> updateCartItemChecked({
    required String id,
    required bool checked,
    bool showLoading = true,
  }) async {
    await _request(
      'app/cart/items/$id/checked',
      method: 'put',
      data: {'checked': checked ? 1 : 0},
      showLoading: showLoading,
    );
  }

  Future<void> updateCartAllChecked(
    bool checked, {
    bool showLoading = true,
  }) async {
    await _request(
      'app/cart/items/checked',
      method: 'put',
      data: {'checked': checked ? 1 : 0},
      showLoading: showLoading,
    );
  }

  Future<void> updateCartItemQuantity({
    required String id,
    required int quantity,
    bool showLoading = true,
  }) async {
    await _request(
      'app/cart/items/$id/quantity',
      method: 'put',
      data: {'quantity': quantity},
      showLoading: showLoading,
    );
  }

  Future<void> deleteCartItem(String id, {bool showLoading = true}) async {
    await _request(
      'app/cart/items/$id',
      method: 'delete',
      showLoading: showLoading,
    );
  }

  Future<List<RegionOption>> fetchCountries({
    String keyword = '',
    int limit = 50,
  }) async {
    final result = await _request(
      'app/region/countries',
      queryParameters: {'keyword': keyword, 'limit': limit},
      showLoading: false,
    );
    return _asList(
      result,
    ).map((item) => RegionOption.fromMap(_asMap(item))).toList();
  }

  Future<List<RegionOption>> fetchStates({
    required int countryId,
    String keyword = '',
    int limit = 50,
  }) async {
    final result = await _request(
      'app/region/states',
      queryParameters: {
        'countryId': countryId,
        'keyword': keyword,
        'limit': limit,
      },
      showLoading: false,
    );
    return _asList(
      result,
    ).map((item) => RegionOption.fromMap(_asMap(item))).toList();
  }

  Future<List<RegionOption>> fetchCities({
    required int stateId,
    String keyword = '',
    int limit = 50,
  }) async {
    final result = await _request(
      'app/region/cities',
      queryParameters: {'stateId': stateId, 'keyword': keyword, 'limit': limit},
      showLoading: false,
    );
    return _asList(
      result,
    ).map((item) => RegionOption.fromMap(_asMap(item))).toList();
  }

  Future<List<PhoneCodeOption>> fetchPhoneCodes({
    String keyword = '',
    int limit = 50,
    bool showLoading = true,
  }) async {
    final result = await _request(
      'app/region/phoneCodes',
      queryParameters: {'keyword': keyword, 'limit': limit},
      showLoading: showLoading,
    );
    return _asList(
      result,
    ).map((item) => PhoneCodeOption.fromMap(_asMap(item))).toList();
  }

  Future<void> sendBindPhoneCode(
    String phoneE164, {
    bool showLoading = true,
  }) async {
    await _request(
      'app/consumer/auth/sendVerificationCodeForBindPhone',
      method: 'post',
      data: {'phoneE164': phoneE164, 'clientType': 'APP', 'locale': 'en_US'},
      showLoading: showLoading,
    );
  }

  Future<void> bindPhone({
    required String phoneE164,
    required String verifyCode,
    bool showLoading = true,
  }) async {
    await _request(
      'app/consumer/auth/bindPhone',
      method: 'post',
      data: {'phoneE164': phoneE164, 'verifyCode': verifyCode},
      showLoading: showLoading,
    );
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    bool showLoading = true,
  }) async {
    await _request(
      'app/consumer/auth/changePasswordByOldPassword',
      method: 'post',
      data: {'oldPassword': oldPassword, 'newPassword': newPassword},
      showLoading: showLoading,
    );
  }

  Future<AppVersionInfo> checkAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final buildNumber = int.tryParse(packageInfo.buildNumber) ?? 0;
    final platform = defaultTargetPlatform == TargetPlatform.iOS
        ? 'IOS'
        : 'ANDROID';
    final response = await NetworkManager().sendRequest(
      path: 'app/version/check',
      method: 'post',
      data: {
        'platform': platform,
        'currentVersionCode': buildNumber,
        'language': 'en_US',
      },
    );
    if (response == null) {
      throw MineApiException('Network error. Please try again later.');
    }
    final code = response['code'];
    if (code != 0 && code != 200) {
      throw MineApiException(
        (response['message'] as String?)?.trim().isNotEmpty == true
            ? response['message'] as String
            : 'Request failed.',
      );
    }
    final result = response['data'] ?? response['result'];
    return AppVersionInfo.fromMap(_asMap(result));
  }
}

class ProfileSummary {
  final String username;
  final String avatar;
  final String bio;
  final String location;
  final String gender;
  final int age;
  final int followers;
  final int following;
  final int pointSum;
  final int cartSum;
  final int draftSum;
  final String link;

  ProfileSummary({
    required this.username,
    required this.avatar,
    required this.bio,
    required this.location,
    required this.gender,
    required this.age,
    required this.followers,
    required this.following,
    required this.pointSum,
    required this.cartSum,
    required this.draftSum,
    required this.link,
  });

  factory ProfileSummary.fromMap(Map<String, dynamic> map) {
    return ProfileSummary(
      username: _asString(map['username']),
      avatar: _asString(map['avatar']),
      bio: _asString(map['bio']),
      location: _asString(map['location']),
      gender: _asString(map['gender']),
      age: _asInt(map['age']),
      followers: _asInt(map['followers']),
      following: _asInt(map['following']),
      pointSum: _asInt(map['pointSum']),
      cartSum: _asInt(map['cartSum']),
      draftSum: _asInt(map['draftSum']),
      link: _asString(map['link']),
    );
  }

  ProfileSummary copyWith({
    String? username,
    String? avatar,
    String? bio,
    String? location,
    String? gender,
    int? age,
    int? followers,
    int? following,
    int? pointSum,
    int? cartSum,
    int? draftSum,
    String? link,
  }) {
    return ProfileSummary(
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      pointSum: pointSum ?? this.pointSum,
      cartSum: cartSum ?? this.cartSum,
      draftSum: draftSum ?? this.draftSum,
      link: link ?? this.link,
    );
  }
}

class ProfileInfo {
  final String username;
  final String avatar;
  final String email;
  final String gender;
  final String phone;
  final String birth;
  final bool showLocation;
  final String location;
  final bool showBirth;
  final String bio;

  ProfileInfo({
    required this.username,
    required this.avatar,
    required this.email,
    required this.gender,
    required this.phone,
    required this.birth,
    required this.showLocation,
    required this.location,
    required this.showBirth,
    required this.bio,
  });

  factory ProfileInfo.fromMap(Map<String, dynamic> map) {
    return ProfileInfo(
      username: _asString(map['username']),
      avatar: _asString(map['avatar']),
      email: _asString(map['email']),
      gender: _asString(map['gender']),
      phone: _asString(
        map['phone'] ??
            map['phoneE164'] ??
            map['phoneNumber'] ??
            map['mobile'] ??
            map['mobilePhone'],
      ),
      birth: _asString(map['birth']),
      showLocation: _asBool(map['showLocation']),
      location: _asString(map['location']),
      showBirth: _asBool(map['showBirth']),
      bio: _asString(map['bio']),
    );
  }

  factory ProfileInfo.fromSummary(ProfileSummary summary) {
    return ProfileInfo(
      username: summary.username,
      avatar: summary.avatar,
      bio: summary.bio,
      location: summary.location,
      gender: summary.gender,
      email: '',
      phone: '',
      birth: '',
      showLocation: false,
      showBirth: false,
    );
  }

  ProfileInfo copyWith({
    String? username,
    String? avatar,
    String? email,
    String? gender,
    String? phone,
    String? birth,
    bool? showLocation,
    String? location,
    bool? showBirth,
    String? bio,
  }) {
    return ProfileInfo(
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      birth: birth ?? this.birth,
      showLocation: showLocation ?? this.showLocation,
      location: location ?? this.location,
      showBirth: showBirth ?? this.showBirth,
      bio: bio ?? this.bio,
    );
  }
}

class AddressItem {
  final String id;
  final String recipientName;
  final String phone;
  final String company;
  final String country;
  final String state;
  final String city;
  final String detail;
  final String detail1;
  final String postcode;
  final String mail;
  final bool isDefaultBilling;
  final bool isDefaultShipping;

  AddressItem({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.company,
    required this.country,
    required this.state,
    required this.city,
    required this.detail,
    required this.detail1,
    required this.postcode,
    required this.mail,
    required this.isDefaultBilling,
    required this.isDefaultShipping,
  });

  String get fullAddress => [
    detail,
    detail1,
    city,
    state,
    country,
    postcode,
  ].where((item) => item.trim().isNotEmpty).join(', ');

  factory AddressItem.fromMap(Map<String, dynamic> map) {
    return AddressItem(
      id: _asString(map['id']),
      recipientName: _asString(map['recipientName']),
      phone: _asString(map['phone']),
      company: _asString(map['company']),
      country: _asString(map['country']),
      state: _asString(map['state']),
      city: _asString(map['city']),
      detail: _asString(map['detail']),
      detail1: _asString(map['detail1']),
      postcode: _asString(map['postcode']),
      mail: _asString(map['mail']),
      isDefaultBilling: _asBool(map['isDefaultBilling']),
      isDefaultShipping: _asBool(map['isDefaultShipping']),
    );
  }

  Map<String, dynamic> toRequestMap() {
    return {
      'id': id,
      'recipientName': recipientName,
      'phone': phone,
      'company': company,
      'country': country,
      'state': state,
      'city': city,
      'detail': detail,
      'detail1': detail1,
      'postcode': postcode,
      'mail': mail,
      'isDefaultBilling': isDefaultBilling ? 1 : 0,
      'isDefaultShipping': isDefaultShipping ? 1 : 0,
    };
  }
}

class CouponPage {
  final List<CouponItem> records;
  final int total;

  CouponPage({required this.records, required this.total});

  factory CouponPage.fromMap(Map<String, dynamic> map) {
    return CouponPage(
      records: _asList(
        map['records'],
      ).map((item) => CouponItem.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
    );
  }
}

class CouponItem {
  final String userCouponId;
  final String code;
  final String templateName;
  final String type;
  final String status;
  final String discountDescription;
  final String minimumSpendHint;
  final String maxDiscountHint;
  final String validFrom;
  final String validTo;

  CouponItem({
    required this.userCouponId,
    required this.code,
    required this.templateName,
    required this.type,
    required this.status,
    required this.discountDescription,
    required this.minimumSpendHint,
    required this.maxDiscountHint,
    required this.validFrom,
    required this.validTo,
  });

  factory CouponItem.fromMap(Map<String, dynamic> map) {
    return CouponItem(
      userCouponId: _asString(map['userCouponId']),
      code: _asString(map['code']),
      templateName: _asString(map['templateName']),
      type: _asString(map['type']),
      status: _asString(map['status']),
      discountDescription: _asString(map['discountDescription']),
      minimumSpendHint: _asString(map['minimumSpendHint']),
      maxDiscountHint: _asString(map['maxDiscountHint']),
      validFrom: _asString(map['validFrom']),
      validTo: _asString(map['validTo']),
    );
  }
}

class PointsSummary {
  final int availablePoints;
  final String expireDate;
  final int expireAmountOnDate;

  PointsSummary({
    required this.availablePoints,
    required this.expireDate,
    required this.expireAmountOnDate,
  });

  factory PointsSummary.fromMap(Map<String, dynamic> map) {
    return PointsSummary(
      availablePoints: _asInt(map['availablePoints']),
      expireDate: _asString(map['expireDate']),
      expireAmountOnDate: _asInt(map['expireAmountOnDate']),
    );
  }
}

class PointsRuleItem {
  final String behaviorDesc;
  final String meta;
  final String pointsDesc;
  final String limitDesc;
  final String linkUrl;

  PointsRuleItem({
    required this.behaviorDesc,
    required this.meta,
    required this.pointsDesc,
    required this.limitDesc,
    required this.linkUrl,
  });

  factory PointsRuleItem.fromMap(Map<String, dynamic> map) {
    return PointsRuleItem(
      behaviorDesc: _asString(map['behaviorDesc']),
      meta: _asString(map['meta']),
      pointsDesc: _asString(map['pointsDesc']),
      limitDesc: _asString(map['limitDesc']),
      linkUrl: _asString(map['linkUrl']),
    );
  }
}

class PointsLedgerPage {
  final List<PointsLedgerItem> records;
  final int total;

  PointsLedgerPage({required this.records, required this.total});

  factory PointsLedgerPage.fromMap(Map<String, dynamic> map) {
    return PointsLedgerPage(
      records: _asList(
        map['records'],
      ).map((item) => PointsLedgerItem.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
    );
  }
}

class PointsLedgerItem {
  final String id;
  final String action;
  final String bizType;
  final String behaviorDesc;
  final String delta;
  final int balanceAfter;
  final String occurTime;
  final String expireAt;
  final String refId;
  final String remark;

  PointsLedgerItem({
    required this.id,
    required this.action,
    required this.bizType,
    required this.behaviorDesc,
    required this.delta,
    required this.balanceAfter,
    required this.occurTime,
    required this.expireAt,
    required this.refId,
    required this.remark,
  });

  factory PointsLedgerItem.fromMap(Map<String, dynamic> map) {
    return PointsLedgerItem(
      id: _asString(map['id']),
      action: _asString(map['action']),
      bizType: _asString(map['bizType']),
      behaviorDesc: _asString(map['behaviorDesc']),
      delta: _asString(map['delta']),
      balanceAfter: _asInt(map['balanceAfter']),
      occurTime: _asString(map['occurTime']),
      expireAt: _asString(map['expireAt']),
      refId: _asString(map['refId']),
      remark: _asString(map['remark']),
    );
  }
}

class GiftOrderPage {
  final List<GiftOrderItem> records;
  final int total;

  GiftOrderPage({required this.records, required this.total});

  factory GiftOrderPage.fromMap(Map<String, dynamic> map) {
    return GiftOrderPage(
      records: _asList(
        map['records'],
      ).map((item) => GiftOrderItem.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
    );
  }
}

class GiftItemPage {
  final List<GiftItem> records;
  final int total;

  GiftItemPage({required this.records, required this.total});

  factory GiftItemPage.fromMap(Map<String, dynamic> map) {
    return GiftItemPage(
      records: _asList(
        map['records'],
      ).map((item) => GiftItem.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
    );
  }
}

class GiftItem {
  final String id;
  final String itemId;
  final String categoryId;
  final String name;
  final String subName;
  final String imageUrl;
  final String listImageUrl;
  final int needPointsOriginal;
  final int needPoints;
  final double cashPrice;
  final int stock;
  final int displayOrder;
  final int levelRequired;
  final int shippingFreePointsThreshold;
  final double shippingFlatFee;
  final String deliveryCycleNote;
  final String status;
  final int userAvailablePoints;
  final bool monthlyLimitReached;
  final double listPrice;

  GiftItem({
    required this.id,
    required this.itemId,
    required this.categoryId,
    required this.name,
    required this.subName,
    required this.imageUrl,
    required this.listImageUrl,
    required this.needPointsOriginal,
    required this.needPoints,
    required this.cashPrice,
    required this.stock,
    required this.displayOrder,
    required this.levelRequired,
    required this.shippingFreePointsThreshold,
    required this.shippingFlatFee,
    required this.deliveryCycleNote,
    required this.status,
    required this.userAvailablePoints,
    required this.monthlyLimitReached,
    required this.listPrice,
  });

  factory GiftItem.fromMap(Map<String, dynamic> map) {
    return GiftItem(
      id: _asString(map['id']).isNotEmpty
          ? _asString(map['id'])
          : _asString(map['itemId']),
      itemId: _asString(map['itemId']).isNotEmpty
          ? _asString(map['itemId'])
          : _asString(map['id']),
      categoryId: _asString(map['categoryId']),
      name: _asString(map['name']),
      subName: _asString(map['subName']),
      imageUrl: _asString(map['imageUrl']),
      listImageUrl: _asString(map['listImageUrl']),
      needPointsOriginal: _asInt(map['needPointsOriginal']),
      needPoints: _asInt(map['needPoints']),
      cashPrice: _asDouble(map['cashPrice']),
      stock: _asInt(map['stock']),
      displayOrder: _asInt(map['displayOrder']),
      levelRequired: _asInt(map['levelRequired']),
      shippingFreePointsThreshold: _asInt(map['shippingFreePointsThreshold']),
      shippingFlatFee: _asDouble(map['shippingFlatFee']),
      deliveryCycleNote: _asString(map['deliveryCycleNote']),
      status: _asString(map['status']),
      userAvailablePoints: _asInt(map['userAvailablePoints']),
      monthlyLimitReached: _asBool(map['monthlyLimitReached']),
      listPrice: _asDouble(map['listPrice']),
    );
  }
}

class GiftRedeemSubmitRequest {
  final String itemId;
  final String recipientName;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String zip;
  final String country;
  final String email;
  final String phone;
  final String payoutType;
  final String payoutAccount;
  final double cashAmount;
  final int? usePointsForShipping;

  GiftRedeemSubmitRequest({
    required this.itemId,
    this.recipientName = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.city = '',
    this.state = '',
    this.zip = '',
    this.country = '',
    this.email = '',
    this.phone = '',
    this.payoutType = '',
    this.payoutAccount = '',
    this.cashAmount = 0,
    this.usePointsForShipping,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'recipientName': recipientName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'state': state,
      'zip': zip,
      'country': country,
      'email': email,
      'phone': phone,
      'payoutType': payoutType,
      'payoutAccount': payoutAccount,
      'cashAmount': cashAmount,
      'usePointsForShipping': usePointsForShipping,
    };
  }
}

class RedeemSubmitResult {
  final String orderId;
  final String paymentUrl;

  RedeemSubmitResult({required this.orderId, required this.paymentUrl});

  factory RedeemSubmitResult.fromMap(Map<String, dynamic> map) {
    return RedeemSubmitResult(
      orderId: _asString(map['orderId']),
      paymentUrl: _asString(map['paymentUrl']),
    );
  }
}

class GiftOrderItem {
  final String orderId;
  final String itemId;
  final String giftName;
  final String imageUrl;
  final int quantity;
  final int needPoints;
  final String status;
  final String orderNo;
  final String createdAt;
  final String categoryId;

  GiftOrderItem({
    required this.orderId,
    required this.itemId,
    required this.giftName,
    required this.imageUrl,
    required this.quantity,
    required this.needPoints,
    required this.status,
    required this.orderNo,
    required this.createdAt,
    required this.categoryId,
  });

  factory GiftOrderItem.fromMap(Map<String, dynamic> map) {
    return GiftOrderItem(
      orderId: _asString(map['orderId']),
      itemId: _asString(map['itemId']),
      giftName: _asString(map['giftName']),
      imageUrl: _asString(map['imageUrl']),
      quantity: _asInt(map['quantity']),
      needPoints: _asInt(map['needPoints']),
      status: _asString(map['status']),
      orderNo: _asString(map['orderNo']),
      createdAt: _asString(map['createdAt']),
      categoryId: _asString(map['categoryId']),
    );
  }
}

class GiftOrderDetail {
  final String orderId;
  final String itemId;
  final String giftName;
  final String imageUrl;
  final int quantity;
  final int needPoints;
  final String status;
  final String logisticsNo;
  final String logisticsStatus;
  final String logisticsCarrier;
  final String logisticsTrackJson;
  final String deliveryCycleNote;
  final String orderNo;
  final String createdAt;
  final String consumerUsername;
  final String consumerName;
  final String categoryId;
  final String voucherCode;
  final String fulfillNote;
  final String fulfillAt;
  final String payoutTxId;
  final String payoutType;
  final String payoutAccount;
  final String refundReason;
  final double cashAmount;
  final double cashRefundAmount;
  final String cashRefundTxId;
  final String recipientName;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String zip;
  final String country;

  GiftOrderDetail({
    required this.orderId,
    required this.itemId,
    required this.giftName,
    required this.imageUrl,
    required this.quantity,
    required this.needPoints,
    required this.status,
    required this.logisticsNo,
    required this.logisticsStatus,
    required this.logisticsCarrier,
    required this.logisticsTrackJson,
    required this.deliveryCycleNote,
    required this.orderNo,
    required this.createdAt,
    required this.consumerUsername,
    required this.consumerName,
    required this.categoryId,
    required this.voucherCode,
    required this.fulfillNote,
    required this.fulfillAt,
    required this.payoutTxId,
    required this.payoutType,
    required this.payoutAccount,
    required this.refundReason,
    required this.cashAmount,
    required this.cashRefundAmount,
    required this.cashRefundTxId,
    required this.recipientName,
    required this.addressLine1,
    required this.addressLine2,
    required this.city,
    required this.state,
    required this.zip,
    required this.country,
  });

  factory GiftOrderDetail.fromMap(Map<String, dynamic> map) {
    return GiftOrderDetail(
      orderId: _asString(map['orderId']),
      itemId: _asString(map['itemId']),
      giftName: _asString(map['giftName']),
      imageUrl: _asString(map['imageUrl']),
      quantity: _asInt(map['quantity']),
      needPoints: _asInt(map['needPoints']),
      status: _asString(map['status']),
      logisticsNo: _asString(map['logisticsNo']),
      logisticsStatus: _asString(map['logisticsStatus']),
      logisticsCarrier: _asString(map['logisticsCarrier']),
      logisticsTrackJson: _asString(map['logisticsTrackJson']),
      deliveryCycleNote: _asString(map['deliveryCycleNote']),
      orderNo: _asString(map['orderNo']),
      createdAt: _asString(map['createdAt']),
      consumerUsername: _asString(map['consumerUsername']),
      consumerName: _asString(map['consumerName']),
      categoryId: _asString(map['categoryId']),
      voucherCode: _asString(map['voucherCode']),
      fulfillNote: _asString(map['fulfillNote']),
      fulfillAt: _asString(map['fulfillAt']),
      payoutTxId: _asString(map['payoutTxId']),
      payoutType: _asString(map['payoutType']),
      payoutAccount: _asString(map['payoutAccount']),
      refundReason: _asString(map['refundReason']),
      cashAmount: _asDouble(map['cashAmount']),
      cashRefundAmount: _asDouble(map['cashRefundAmount']),
      cashRefundTxId: _asString(map['cashRefundTxId']),
      recipientName: _asString(map['recipientName']),
      addressLine1: _asString(map['addressLine1']),
      addressLine2: _asString(map['addressLine2']),
      city: _asString(map['city']),
      state: _asString(map['state']),
      zip: _asString(map['zip']),
      country: _asString(map['country']),
    );
  }
}

class GiftOrderStatusSummary {
  final int shipped;
  final int cancelled;
  final int pending;
  final int success;

  GiftOrderStatusSummary({
    required this.shipped,
    required this.cancelled,
    required this.pending,
    required this.success,
  });

  factory GiftOrderStatusSummary.fromMap(Map<String, dynamic> map) {
    return GiftOrderStatusSummary(
      shipped: _asInt(map['Shipped']),
      cancelled: _asInt(map['Cancelled']),
      pending: _asInt(map['Pending']),
      success: _asInt(map['Success']),
    );
  }
}

class AppVersionInfo {
  final bool hasUpdate;
  final int versionCode;
  final String versionName;
  final String updateType;
  final String downloadUrl;
  final String releaseNotes;
  final String ignoreVersion;

  AppVersionInfo({
    required this.hasUpdate,
    required this.versionCode,
    required this.versionName,
    required this.updateType,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.ignoreVersion,
  });

  factory AppVersionInfo.fromMap(Map<String, dynamic> map) {
    return AppVersionInfo(
      hasUpdate: _asBool(map['hasUpdate']),
      versionCode: _asInt(map['versionCode']),
      versionName: _asString(map['versionName']),
      updateType: _asString(map['updateType']),
      downloadUrl: _asString(map['downloadUrl']),
      releaseNotes: _asString(map['releaseNotes']),
      ignoreVersion: _asString(map['ignoreVersion']),
    );
  }
}

class OrderPage {
  final List<OrderSummaryItem> records;
  final int total;

  OrderPage({required this.records, required this.total});

  factory OrderPage.fromMap(Map<String, dynamic> map) {
    return OrderPage(
      records: _asList(
        map['records'],
      ).map((item) => OrderSummaryItem.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
    );
  }
}

class OrderSummaryItem {
  final String id;
  final String orderNumber;
  final int orderStatus;
  final String createTime;
  final double realisticAmount;
  final String currencyCode;
  final List<String> skuImages;
  final int totalAmount;

  OrderSummaryItem({
    required this.id,
    required this.orderNumber,
    required this.orderStatus,
    required this.createTime,
    required this.realisticAmount,
    required this.currencyCode,
    required this.skuImages,
    required this.totalAmount,
  });

  factory OrderSummaryItem.fromMap(Map<String, dynamic> map) {
    return OrderSummaryItem(
      id: _asString(map['id']),
      orderNumber: _asString(map['orderNumber']),
      orderStatus: _asInt(map['orderStatus']),
      createTime: _asString(map['createTime']),
      realisticAmount: _asDouble(map['realisticAmount']),
      currencyCode: _asString(map['currencyCode'], fallback: 'USD'),
      skuImages: AppImageUrl.resolveOrderProductPreviewUrls(
        _asList(map['skuImages']).map((item) => _asString(item)),
      ),
      totalAmount: _asInt(map['totalAmount']),
    );
  }
}

class OrderDetail {
  final String id;
  final String orderNumber;
  final int orderStatus;
  final String orderStatusLabel;
  final String createTime;
  final int payStatus;
  final String currencyCode;
  final String shippingUserName;
  final String shippingCountry;
  final String shippingState;
  final String shippingCity;
  final String shippingDetail;
  final String shippingDetail2;
  final String shippingTel;
  final String shippingZipCode;
  final String billingUserName;
  final String billingCountry;
  final String billingState;
  final String billingCity;
  final String billingDetail;
  final String billingDetail2;
  final String billingTel;
  final String billingZipCode;
  final bool billingSameAsShipping;
  final int itemsCount;
  final double productSubtotalAmount;
  final double discountAmount;
  final double couponAmount;
  final double shippingHandlingAmount;
  final double taxAmount;
  final double subtotalAmount;
  final double totalAmount;
  final bool canPayNow;
  final bool payProcessing;
  final List<String> skuImages;
  final List<OrderDetailItem> orderItems;

  OrderDetail({
    required this.id,
    required this.orderNumber,
    required this.orderStatus,
    required this.orderStatusLabel,
    required this.createTime,
    required this.payStatus,
    required this.currencyCode,
    required this.shippingUserName,
    required this.shippingCountry,
    required this.shippingState,
    required this.shippingCity,
    required this.shippingDetail,
    required this.shippingDetail2,
    required this.shippingTel,
    required this.shippingZipCode,
    required this.billingUserName,
    required this.billingCountry,
    required this.billingState,
    required this.billingCity,
    required this.billingDetail,
    required this.billingDetail2,
    required this.billingTel,
    required this.billingZipCode,
    required this.billingSameAsShipping,
    required this.itemsCount,
    required this.productSubtotalAmount,
    required this.discountAmount,
    required this.couponAmount,
    required this.shippingHandlingAmount,
    required this.taxAmount,
    required this.subtotalAmount,
    required this.totalAmount,
    required this.canPayNow,
    required this.payProcessing,
    required this.skuImages,
    required this.orderItems,
  });

  factory OrderDetail.fromMap(Map<String, dynamic> map) {
    return OrderDetail(
      id: _asString(map['id']),
      orderNumber: _asString(map['orderNumber']),
      orderStatus: _asInt(map['orderStatus']),
      orderStatusLabel: _asString(map['orderStatusLabel']),
      createTime: _asString(map['createTime']),
      payStatus: _asInt(map['payStatus']),
      currencyCode: _asString(map['currencyCode'], fallback: 'USD'),
      shippingUserName: _asString(map['shippingUserName']),
      shippingCountry: _asString(map['shippingCountry']),
      shippingState: _asString(map['shippingState']),
      shippingCity: _asString(map['shippingCity']),
      shippingDetail: _asString(map['shippingDetail']),
      shippingDetail2: _asString(map['shippingDetail2']),
      shippingTel: _asString(map['shippingTel']),
      shippingZipCode: _asString(map['shippingZipCode']),
      billingUserName: _asString(map['billingUserName']),
      billingCountry: _asString(map['billingCountry']),
      billingState: _asString(map['billingState']),
      billingCity: _asString(map['billingCity']),
      billingDetail: _asString(map['billingDetail']),
      billingDetail2: _asString(map['billingDetail2']),
      billingTel: _asString(map['billingTel']),
      billingZipCode: _asString(map['billingZipCode']),
      billingSameAsShipping: _asBool(map['billingSameAsShipping']),
      itemsCount: _asInt(map['itemsCount']),
      productSubtotalAmount: _asDouble(map['productSubtotalAmount']),
      discountAmount: _asDouble(map['discountAmount']),
      couponAmount: _asDouble(map['couponAmount']),
      shippingHandlingAmount: _asDouble(map['shippingHandlingAmount']),
      taxAmount: _asDouble(map['taxAmount']),
      subtotalAmount: _asDouble(map['subtotalAmount']),
      totalAmount: _asDouble(map['totalAmount']),
      canPayNow: _asBool(map['canPayNow']),
      payProcessing: _asBool(map['payProcessing']),
      skuImages: AppImageUrl.resolveOrderProductPreviewUrls(
        _asList(map['skuImages']).map((item) => _asString(item)),
      ),
      orderItems: _asList(
        map['orderItems'],
      ).map((item) => OrderDetailItem.fromMap(_asMap(item))).toList(),
    );
  }
}

class OrderDetailItem {
  final String id;
  final String sku;
  final String skuImg;
  final String productColorImg;
  final List<String> previewImageUrls;
  final String enRemark;
  final int amount;
  final String size;
  final double price;
  final double linedPrice;

  OrderDetailItem({
    required this.id,
    required this.sku,
    required this.skuImg,
    required this.productColorImg,
    required this.previewImageUrls,
    required this.enRemark,
    required this.amount,
    required this.size,
    required this.price,
    required this.linedPrice,
  });

  factory OrderDetailItem.fromMap(Map<String, dynamic> map) {
    final previewImageUrls = _collectOrderItemPreviewUrls(map);
    final skuImg = previewImageUrls.isNotEmpty
        ? previewImageUrls.first
        : _extractOrderItemImageUrl(map);
    return OrderDetailItem(
      id: _asString(map['id']),
      sku: _asString(map['sku'] ?? map['skuId'] ?? map['skuCode']),
      skuImg: skuImg,
      previewImageUrls: previewImageUrls,
      productColorImg: AppImageUrl.resolve(
        () {
          final colorImg = _asString(map['productColorImg']);
          if (colorImg.isNotEmpty) {
            return colorImg;
          }
          return _asString(map['colorImageUrl']);
        }(),
      ),
      enRemark: _asString(map['enRemark'] ?? map['skuName'] ?? map['title']),
      amount: _asInt(map['amount']),
      size: _asString(
        map['size'] ?? map['spec'] ?? map['specValue'] ?? map['skuSpec'],
      ),
      price: _asDouble(map['price'] ?? map['salePrice']),
      linedPrice: _asDouble(map['linedPrice'] ?? map['originalPrice']),
    );
  }
}

class InviteOverview {
  final String inviteCode;
  final bool canFillInviteCode;

  InviteOverview({required this.inviteCode, required this.canFillInviteCode});

  factory InviteOverview.fromMap(Map<String, dynamic> map) {
    return InviteOverview(
      inviteCode: _asString(map['inviteCode']),
      canFillInviteCode: _asBool(map['canFillInviteCode']),
    );
  }
}

class InviteRecordPage {
  final List<InviteRecord> records;
  final int total;

  InviteRecordPage({required this.records, required this.total});

  factory InviteRecordPage.fromMap(Map<String, dynamic> map) {
    return InviteRecordPage(
      records: _asList(
        map['records'],
      ).map((item) => InviteRecord.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
    );
  }
}

class InviteRecord {
  final String username;
  final String name;
  final String inviteTime;

  InviteRecord({
    required this.username,
    required this.name,
    required this.inviteTime,
  });

  factory InviteRecord.fromMap(Map<String, dynamic> map) {
    return InviteRecord(
      username: _asString(map['username']),
      name: _asString(map['name']),
      inviteTime: _asString(map['inviteTime']),
    );
  }
}

class HelpCategory {
  final String id;
  final String name;

  HelpCategory({required this.id, required this.name});

  factory HelpCategory.fromMap(Map<String, dynamic> map) {
    return HelpCategory(
      id: _asString(map['id'] ?? map['categoryId'] ?? map['value']),
      name: _asString(map['name'] ?? map['categoryName'] ?? map['label']),
    );
  }
}

class HelpQuestion {
  final String id;
  final String question;

  HelpQuestion({required this.id, required this.question});

  factory HelpQuestion.fromMap(Map<String, dynamic> map) {
    return HelpQuestion(
      id: _asString(map['id'] ?? map['questionId'] ?? map['value']),
      question: _asString(
        map['question'] ?? map['title'] ?? map['name'] ?? map['label'],
      ),
    );
  }
}

class HelpQuestionDetail {
  final String id;
  final String categoryId;
  final String question;
  final String answerText;

  HelpQuestionDetail({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.answerText,
  });

  factory HelpQuestionDetail.fromMap(Map<String, dynamic> map) {
    return HelpQuestionDetail(
      id: _asString(map['id'] ?? map['questionId']),
      categoryId: _asString(map['categoryId'] ?? map['faqCategoryId']),
      question: _asString(
        map['question'] ?? map['title'] ?? map['name'] ?? map['label'],
      ),
      answerText: _asString(
        map['answerText'] ??
            map['answer'] ??
            map['content'] ??
            map['detail'] ??
            map['description'],
      ),
    );
  }
}

class NotificationSettings {
  final bool pushEnabled;
  final bool notifyEnabled;
  final bool messageEnabled;
  final bool likeEnabled;
  final bool commentEnabled;
  final bool followEnabled;
  final bool privateChatEnabled;
  final bool strangerChatEnabled;
  final bool contentRecommendationEnabled;
  final bool recommendUsersEnabled;
  final bool followAuthorUpdatesEnabled;
  final bool eventEnabled;
  final bool orderStatusEnabled;
  final bool systemAnnouncementsEnabled;

  NotificationSettings({
    required this.pushEnabled,
    required this.notifyEnabled,
    required this.messageEnabled,
    required this.likeEnabled,
    required this.commentEnabled,
    required this.followEnabled,
    required this.privateChatEnabled,
    required this.strangerChatEnabled,
    required this.contentRecommendationEnabled,
    required this.recommendUsersEnabled,
    required this.followAuthorUpdatesEnabled,
    required this.eventEnabled,
    required this.orderStatusEnabled,
    required this.systemAnnouncementsEnabled,
  });

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      pushEnabled: _asBool(map['pushEnabled']),
      notifyEnabled: _asBool(map['notifyEnabled']),
      messageEnabled: _asBool(map['messageEnabled']),
      likeEnabled: _asBool(map['likeEnabled']),
      commentEnabled: _asBool(map['commentEnabled']),
      followEnabled: _asBool(map['followEnabled']),
      privateChatEnabled: _asBool(map['privateChatEnabled']),
      strangerChatEnabled: _asBool(map['strangerChatEnabled']),
      contentRecommendationEnabled: _asBool(
        map['contentRecommendationEnabled'],
      ),
      recommendUsersEnabled: _asBool(map['recommendUsersEnabled']),
      followAuthorUpdatesEnabled: _asBool(map['followAuthorUpdatesEnabled']),
      eventEnabled: _asBool(map['eventEnabled']),
      orderStatusEnabled: _asBool(map['orderStatusEnabled']),
      systemAnnouncementsEnabled: _asBool(map['systemAnnouncementsEnabled']),
    );
  }

  NotificationSettings copyWith({
    bool? pushEnabled,
    bool? notifyEnabled,
    bool? messageEnabled,
    bool? likeEnabled,
    bool? commentEnabled,
    bool? followEnabled,
    bool? privateChatEnabled,
    bool? strangerChatEnabled,
    bool? contentRecommendationEnabled,
    bool? recommendUsersEnabled,
    bool? followAuthorUpdatesEnabled,
    bool? eventEnabled,
    bool? orderStatusEnabled,
    bool? systemAnnouncementsEnabled,
  }) {
    return NotificationSettings(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      notifyEnabled: notifyEnabled ?? this.notifyEnabled,
      messageEnabled: messageEnabled ?? this.messageEnabled,
      likeEnabled: likeEnabled ?? this.likeEnabled,
      commentEnabled: commentEnabled ?? this.commentEnabled,
      followEnabled: followEnabled ?? this.followEnabled,
      privateChatEnabled: privateChatEnabled ?? this.privateChatEnabled,
      strangerChatEnabled: strangerChatEnabled ?? this.strangerChatEnabled,
      contentRecommendationEnabled:
          contentRecommendationEnabled ?? this.contentRecommendationEnabled,
      recommendUsersEnabled:
          recommendUsersEnabled ?? this.recommendUsersEnabled,
      followAuthorUpdatesEnabled:
          followAuthorUpdatesEnabled ?? this.followAuthorUpdatesEnabled,
      eventEnabled: eventEnabled ?? this.eventEnabled,
      orderStatusEnabled: orderStatusEnabled ?? this.orderStatusEnabled,
      systemAnnouncementsEnabled:
          systemAnnouncementsEnabled ?? this.systemAnnouncementsEnabled,
    );
  }

  Map<String, dynamic> toRequestMap() {
    return {
      'pushEnabled': pushEnabled ? 1 : 0,
      'notifyEnabled': notifyEnabled ? 1 : 0,
      'messageEnabled': messageEnabled ? 1 : 0,
      'likeEnabled': likeEnabled ? 1 : 0,
      'commentEnabled': commentEnabled ? 1 : 0,
      'followEnabled': followEnabled ? 1 : 0,
      'privateChatEnabled': privateChatEnabled ? 1 : 0,
      'strangerChatEnabled': strangerChatEnabled ? 1 : 0,
      'contentRecommendationEnabled': contentRecommendationEnabled ? 1 : 0,
      'recommendUsersEnabled': recommendUsersEnabled ? 1 : 0,
      'followAuthorUpdatesEnabled': followAuthorUpdatesEnabled ? 1 : 0,
      'eventEnabled': eventEnabled ? 1 : 0,
      'orderStatusEnabled': orderStatusEnabled ? 1 : 0,
      'systemAnnouncementsEnabled': systemAnnouncementsEnabled ? 1 : 0,
    };
  }
}

class QrCodeInfo {
  final String avatar;
  final String name;
  final String inviteCode;
  final String qrCode;

  QrCodeInfo({
    required this.avatar,
    required this.name,
    required this.inviteCode,
    required this.qrCode,
  });

  factory QrCodeInfo.fromMap(Map<String, dynamic> map) {
    return QrCodeInfo(
      avatar: _asString(map['avatar']),
      name: _asString(map['name']),
      inviteCode: _asString(map['inviteCode']),
      qrCode: _asString(map['qrCode']),
    );
  }
}

class CursorContentPage {
  final String sessionId;
  final String nextCursor;
  final bool hasMore;
  final List<ContentCardItem> list;

  CursorContentPage({
    required this.sessionId,
    required this.nextCursor,
    required this.hasMore,
    required this.list,
  });

  factory CursorContentPage.fromMap(Map<String, dynamic> map) {
    final nextCursor = _asString(map['nextCursor']);
    return CursorContentPage(
      sessionId: _asString(map['sessionId']),
      nextCursor: nextCursor,
      hasMore: _asBool(
        map['hasMore'] ?? map['hasNext'] ?? map['hasMorePage'],
        fallback: nextCursor.isNotEmpty,
      ),
      list: _asList(
        map['list'],
      ).map((item) => ContentCardItem.fromMap(_asMap(item))).toList(),
    );
  }
}

class ContentCardItem {
  final ContentCover cover;
  final String title;
  final String authorAvatar;
  final String authorName;
  final int likeCount;
  final String contentType;
  final String bizId;
  final bool isLiked;
  final String createTime;
  final String videoUrl;
  final int durationSeconds;

  ContentCardItem({
    required this.cover,
    required this.title,
    required this.authorAvatar,
    required this.authorName,
    required this.likeCount,
    required this.contentType,
    required this.bizId,
    required this.isLiked,
    required this.createTime,
    required this.videoUrl,
    required this.durationSeconds,
  });

  ContentCardItem copyWith({
    ContentCover? cover,
    String? title,
    String? authorAvatar,
    String? authorName,
    int? likeCount,
    String? contentType,
    String? bizId,
    bool? isLiked,
    String? createTime,
    String? videoUrl,
    int? durationSeconds,
  }) {
    return ContentCardItem(
      cover: cover ?? this.cover,
      title: title ?? this.title,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      authorName: authorName ?? this.authorName,
      likeCount: likeCount ?? this.likeCount,
      contentType: contentType ?? this.contentType,
      bizId: bizId ?? this.bizId,
      isLiked: isLiked ?? this.isLiked,
      createTime: createTime ?? this.createTime,
      videoUrl: videoUrl ?? this.videoUrl,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  factory ContentCardItem.fromMap(Map<String, dynamic> map) {
    // 兼容多种封面图字段格式
    ContentCover cover;
    final coverData = map['cover'];
    if (coverData is Map) {
      cover = ContentCover.fromMap(_asMap(coverData));
    } else {
      // 如果没有 cover 对象，尝试从其他字段获取封面图URL
      final coverUrl = _asString(
        map['coverUrl'] ??
            map['coverImage'] ??
            map['imageUrl'] ??
            map['thumbUrl'] ??
            map['mainImage'] ??
            '',
      );
      cover = ContentCover(type: 'IMAGE', url: coverUrl, width: '', height: '');
    }
    // 如果 cover.url 为空，再尝试从 mediaList 中获取第一张图
    if (cover.url.isEmpty) {
      final mediaList = map['mediaList'];
      if (mediaList is List && mediaList.isNotEmpty) {
        final firstMedia = mediaList.first;
        if (firstMedia is Map) {
          final mediaUrl = _asString(
            firstMedia['thumbUrl'] ??
                firstMedia['url'] ??
                firstMedia['imageUrl'] ??
                '',
          );
          if (mediaUrl.isNotEmpty) {
            cover = ContentCover(
              type: 'IMAGE',
              url: mediaUrl,
              width: _asString(firstMedia['width']),
              height: _asString(firstMedia['height']),
            );
          }
        }
      }
    }
    return ContentCardItem(
      cover: cover,
      title: _asString(map['title']),
      authorAvatar: _asString(map['authorAvatar']),
      authorName: _asString(map['authorName'], fallback: 'Unknown'),
      likeCount: _asInt(
        map['likeCount'] ??
            map['collectCount'] ??
            map['praiseCount'] ??
            map['thumbCount'],
      ),
      contentType: _asString(map['contentType']),
      bizId: _asString(map['bizId']),
      isLiked: _asBool(map['isLiked'] ?? map['likedByMe']),
      createTime: _asString(map['createTime']),
      videoUrl: _asString(map['videoUrl']),
      durationSeconds: _asInt(map['durationSeconds']),
    );
  }
}

class ContentCover {
  final String type;
  final String url;
  final String width;
  final String height;

  ContentCover({
    required this.type,
    required this.url,
    required this.width,
    required this.height,
  });

  factory ContentCover.fromMap(Map<String, dynamic> map) {
    return ContentCover(
      type: _asString(map['type']),
      url: _asString(map['url'] ?? map['coverUrl'] ?? ''),
      width: _asString(map['width'] ?? map['coverRatioWidth'] ?? ''),
      height: _asString(map['height'] ?? map['coverRatioHeight'] ?? ''),
    );
  }
}

class FollowUserPage {
  final List<FollowUserItem> records;
  final int total;
  final int current;
  final int size;
  final int pages;

  FollowUserPage({
    required this.records,
    required this.total,
    required this.current,
    required this.size,
    required this.pages,
  });

  bool get hasMore => current < pages;

  factory FollowUserPage.fromMap(Map<String, dynamic> map) {
    return FollowUserPage(
      records: _asList(
        map['records'] ?? map['list'] ?? map['items'],
      ).map((item) => FollowUserItem.fromMap(_asMap(item))).toList(),
      total: _asInt(map['total']),
      current: _asInt(map['current'] == 0 ? 1 : map['current']),
      size: _asInt(map['size']),
      pages: _asInt(map['pages']),
    );
  }
}

class FollowUserItem {
  final String consumerId;
  final String nickname;
  final String avatar;
  final String bio;
  final bool followedByMe;

  FollowUserItem({
    required this.consumerId,
    required this.nickname,
    required this.avatar,
    required this.bio,
    required this.followedByMe,
  });

  factory FollowUserItem.fromMap(Map<String, dynamic> map) {
    return FollowUserItem(
      consumerId: _asString(
        map['consumerId'] ??
            map['consumerID'] ??
            map['followerId'] ??
            map['fansId'] ??
            map['userId'] ??
            map['uid'] ??
            map['id'] ??
            map['peerConsumerId'] ??
            map['followConsumerId'] ??
            map['targetConsumerId'],
      ),
      nickname: _asString(
        map['nickname'] ??
            map['nickName'] ??
            map['consumerName'] ??
            map['followerName'] ??
            map['fansName'] ??
            map['username'] ??
            map['displayName'] ??
            map['name'] ??
            map['peerNickname'],
        fallback: 'Unknown',
      ),
      avatar: _asString(
        map['avatar'] ??
            map['avatarUrl'] ??
            map['headImage'] ??
            map['headImg'] ??
            map['peerAvatar'] ??
            map['consumerAvatar'],
      ),
      bio: _asString(map['bio'] ?? map['remark'] ?? map['signature']),
      followedByMe:
          _asBool(
            map['followedByMe'] ??
                map['isFollowing'] ??
                map['followed'] ??
                map['following'],
          ) ||
          _asString(map['relation']).toUpperCase() == 'FOLLOWING',
    );
  }
}

class CartPageData {
  final List<CartItem> items;
  final int totalQuantity;
  final int checkedQuantity;
  final double checkedTotalAmount;
  final double checkedTotalLinedAmount;
  final double checkedTotalDiscount;
  final double checkedShipping;
  final bool allChecked;

  CartPageData({
    required this.items,
    required this.totalQuantity,
    required this.checkedQuantity,
    required this.checkedTotalAmount,
    required this.checkedTotalLinedAmount,
    required this.checkedTotalDiscount,
    required this.checkedShipping,
    required this.allChecked,
  });

  factory CartPageData.fromMap(Map<String, dynamic> map) {
    return CartPageData(
      items: _asList(
        map['items'],
      ).map((item) => CartItem.fromMap(_asMap(item))).toList(),
      totalQuantity: _asInt(map['totalQuantity']),
      checkedQuantity: _asInt(map['checkedQuantity']),
      checkedTotalAmount: _asDouble(map['checkedTotalAmount']),
      checkedTotalLinedAmount: _asDouble(map['checkedTotalLinedAmount']),
      checkedTotalDiscount: _asDouble(map['checkedTotalDiscount']),
      checkedShipping: _asDouble(map['checkedShipping']),
      allChecked: _asBool(map['allChecked']),
    );
  }
}

class CartSummary {
  final int totalQuantity;
  final int checkedQuantity;
  final double checkedTotalAmount;
  final double checkedTotalLinedAmount;
  final double checkedTotalDiscount;
  final double checkedShipping;
  final bool allChecked;

  CartSummary({
    required this.totalQuantity,
    required this.checkedQuantity,
    required this.checkedTotalAmount,
    required this.checkedTotalLinedAmount,
    required this.checkedTotalDiscount,
    required this.checkedShipping,
    required this.allChecked,
  });

  factory CartSummary.fromMap(Map<String, dynamic> map) {
    return CartSummary(
      totalQuantity: _asInt(map['totalQuantity']),
      checkedQuantity: _asInt(map['checkedQuantity']),
      checkedTotalAmount: _asDouble(map['checkedTotalAmount']),
      checkedTotalLinedAmount: _asDouble(map['checkedTotalLinedAmount']),
      checkedTotalDiscount: _asDouble(map['checkedTotalDiscount']),
      checkedShipping: _asDouble(map['checkedShipping']),
      allChecked: _asBool(map['allChecked']),
    );
  }
}

class CartItem {
  final String id;
  final String sku;
  final String title;
  final String color;
  final String imageUrl;
  final int quantity;
  final bool isChecked;
  final double price;
  final double linedPrice;
  final bool valid;

  CartItem({
    required this.id,
    required this.sku,
    required this.title,
    required this.color,
    required this.imageUrl,
    required this.quantity,
    required this.isChecked,
    required this.price,
    required this.linedPrice,
    required this.valid,
  });

  CartItem copyWith({int? quantity, bool? isChecked}) {
    return CartItem(
      id: id,
      sku: sku,
      title: title,
      color: color,
      imageUrl: imageUrl,
      quantity: quantity ?? this.quantity,
      isChecked: isChecked ?? this.isChecked,
      price: price,
      linedPrice: linedPrice,
      valid: valid,
    );
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: _asString(map['id']),
      sku: _asString(map['sku'] ?? map['skuId']),
      title: _asString(
        map['title'] ?? map['enRemark'] ?? map['skuName'],
        fallback: 'Product',
      ),
      color: _asString(
        map['color'] ?? map['colorName'] ?? map['variantName'],
        fallback: 'Default',
      ),
      imageUrl: _asString(
        map['imgUrl'] ?? map['renderingImage'] ?? map['colorImageUrl'],
      ),
      quantity: _asInt(map['quantity']),
      isChecked: _asBool(map['isChecked']),
      price: _asDouble(map['price']),
      linedPrice: _asDouble(map['linedPrice'] ?? map['addTimeListPrice']),
      valid: map['valid'] == null ? true : _asBool(map['valid']),
    );
  }
}

class RegionOption {
  final int value;
  final String label;
  final bool leaf;
  final String code;

  RegionOption({
    required this.value,
    required this.label,
    required this.leaf,
    required this.code,
  });

  factory RegionOption.fromMap(Map<String, dynamic> map) {
    return RegionOption(
      value: _asInt(map['value']),
      label: _asString(map['label']),
      leaf: _asBool(map['leaf']),
      code: _asString(map['code']),
    );
  }
}

class PhoneCodeOption {
  final int countryId;
  final String countryName;
  final String iso2;
  final String phoneCode;
  final String displayPhoneCode;

  PhoneCodeOption({
    required this.countryId,
    required this.countryName,
    required this.iso2,
    required this.phoneCode,
    required this.displayPhoneCode,
  });

  factory PhoneCodeOption.fromMap(Map<String, dynamic> map) {
    return PhoneCodeOption(
      countryId: _asInt(map['countryId']),
      countryName: _asString(map['countryName']),
      iso2: _asString(map['iso2']),
      phoneCode: _asString(map['phoneCode']),
      displayPhoneCode: _asString(map['displayPhoneCode']),
    );
  }
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return <String, dynamic>{};
}

List<dynamic> _asList(dynamic value) {
  if (value is List) return value;
  return const [];
}

String _asString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString();
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(_asString(value)) ?? 0;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(_asString(value)) ?? 0;
}

bool _asBool(dynamic value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  final normalized = _asString(value).toLowerCase();
  if (normalized == '1' || normalized == 'true') return true;
  if (normalized == '0' || normalized == 'false') return false;
  return fallback;
}

List<String> _collectOrderItemPreviewUrls(Map<String, dynamic> map) {
  final urls = <String>[];

  void absorb(dynamic value) {
    if (value == null) {
      return;
    }
    if (value is List) {
      for (final item in value) {
        absorb(item);
      }
      return;
    }
    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString().toLowerCase();
        if (key.contains('img') ||
            key.contains('image') ||
            key.contains('thumb') ||
            key.contains('cover')) {
          absorb(entry.value);
        }
      }
      return;
    }
    if (!AppImageUrl.isOrderProductPreviewUrl(value)) {
      return;
    }
    final normalized = AppImageUrl.resolve(value);
    if (normalized.isNotEmpty && !urls.contains(normalized)) {
      urls.add(normalized);
    }
  }

  absorb(map['skuImages']);
  for (final key in const [
    'skuImg',
    'productColorImg',
    'colorImageUrl',
    'renderingImage',
    'imageUrl',
    'mainImage',
    'coverImage',
    'imgUrl',
    'thumbUrl',
  ]) {
    absorb(map[key]);
  }
  absorb(_asMap(map['product']));
  absorb(_asMap(map['skuInfo']));
  absorb(_asMap(map['spu']));
  return urls;
}

String _extractOrderItemImageUrl(Map<String, dynamic> map) {
  final previews = _collectOrderItemPreviewUrls(map);
  if (previews.isNotEmpty) {
    return previews.first;
  }
  final product = _asMap(map['product']);
  final skuInfo = _asMap(map['skuInfo']);
  final spu = _asMap(map['spu']);

  final candidates = <dynamic>[
    map['skuImg'],
    map['imageUrl'],
    map['skuImage'],
    map['imgUrl'],
    map['renderingImage'],
    map['colorImageUrl'],
    map['productColorImg'],
    map['coverImage'],
    map['mainImage'],
    map['skuImages'],
    map['cover'],
    map['image'],
    product['skuImg'],
    product['productColorImg'],
    product['imageUrl'],
    product['skuImage'],
    product['imgUrl'],
    product['renderingImage'],
    product['coverImage'],
    product['mainImage'],
    product['skuImages'],
    product['cover'],
    product['image'],
    skuInfo['skuImg'],
    skuInfo['imageUrl'],
    skuInfo['skuImage'],
    skuInfo['imgUrl'],
    skuInfo['renderingImage'],
    skuInfo['coverImage'],
    skuInfo['mainImage'],
    skuInfo['skuImages'],
    skuInfo['cover'],
    skuInfo['image'],
    spu['skuImg'],
    spu['imageUrl'],
    spu['skuImage'],
    spu['imgUrl'],
    spu['renderingImage'],
    spu['coverImage'],
    spu['mainImage'],
    spu['skuImages'],
    spu['cover'],
    spu['image'],
  ];

  for (final candidate in candidates) {
    final url = _normalizeImageUrl(candidate);
    if (url.isNotEmpty) {
      return url;
    }
  }
  return '';
}

String _normalizeImageUrl(dynamic value) {
  if (value == null) return '';
  if (value is List) {
    for (final item in value) {
      final url = _normalizeImageUrl(item);
      if (url.isNotEmpty) {
        return url;
      }
    }
    return '';
  }
  if (value is Map) {
    return _normalizeImageUrl(
      value['url'] ??
          value['imgUrl'] ??
          value['imageUrl'] ??
          value['coverImage'] ??
          value['skuImg'] ??
          value['renderingImage'],
    );
  }

  final raw = value.toString().trim();
  if (raw.isEmpty) return '';
  if (raw.startsWith('http://') ||
      raw.startsWith('https://') ||
      raw.startsWith('file://')) {
    return AppImageUrl.resolve(raw);
  }
  if (raw.startsWith('//')) {
    return AppImageUrl.resolve('https:$raw');
  }

  String baseUrl = '';
  try {
    baseUrl = NetworkManager().dio.options.baseUrl.trim();
  } catch (_) {
    baseUrl = '';
  }
  final baseUri = Uri.tryParse(baseUrl);
  if (baseUri == null || baseUri.scheme.isEmpty || baseUri.host.isEmpty) {
    return raw;
  }

  final origin =
      '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}';
  if (raw.startsWith('/')) {
    return AppImageUrl.resolve('$origin$raw');
  }
  return AppImageUrl.resolve('$origin/$raw');
}

String formatCurrency(double amount, {String currencyCode = 'USD'}) {
  final value = amount.toStringAsFixed(2);
  if (currencyCode.toUpperCase() == 'USD') {
    return '\$$value';
  }
  return '$currencyCode $value';
}

String maskInviteUsername(String value) {
  if (value.isEmpty) return value;
  if (value.contains('@')) {
    final parts = value.split('@');
    final name = parts.first;
    if (name.length <= 2) return value;
    return '${name.substring(0, 1)}***@${parts.last}';
  }
  if (value.length <= 2) return value;
  return '${value.substring(0, 1)}***${value.substring(value.length - 1)}';
}

void logMineError(Object error) {
  debugPrint('mine api error: $error');
}
