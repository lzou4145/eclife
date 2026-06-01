import 'package:eclife/base/NetworkManager.dart';

class Api {
  static NetworkParams getCodeFromEmail() {
    // 获取验证码
    return NetworkParams(
      'app/consumer/auth/sendVerificationCodeForRegister',
      'post',
      isForm: false,
    );
  }

  static NetworkParams loginWithEmail() {
    return NetworkParams('app/consumer/auth/login', 'post');
  }

  static NetworkParams loginWithGoogle() {
    return NetworkParams('app/consumer/auth/google', 'post');
  }

  static NetworkParams loginWithApple() {
    return NetworkParams('app/consumer/auth/apple', 'post');
  }

  static NetworkParams getPolicy() {
    return NetworkParams('app/policy/getPolicy', 'get');
  }

  static NetworkParams registerWithEmail() {//邮箱注册
    return NetworkParams('app/consumer/auth/register', 'post');
  }

  static NetworkParams registerWith3rd() {
    return NetworkParams('app/consumer/auth/third/register', 'post');
  }

  static NetworkParams verifyEmailCode() {
    //APP校验邮箱验证码_注册
    return NetworkParams(
      '/app/consumer/auth/validVerificationCodeForRegister',
      'post',
    );
  }

  static NetworkParams getCodeForForgotPassword() {
    //忘记密码_获取验证码
    return NetworkParams(
      '/app/consumer/auth/sendVerificationCodeForResetPwd',
      'post',
    );
  }

  static NetworkParams verifyEmailCodeForResetPwd() {
    /// 忘记密码_校验邮箱验证码
    return NetworkParams(
      '/app/consumer/auth/validVerificationCodeForResetPwd',
      'post',
    );
  }

  static NetworkParams resetPassword() {
    //忘记密码_重置密码
    return NetworkParams('/app/consumer/auth/changePassword', 'post');
  }

  static NetworkParams getFollowingList() {
    //获取关注列表
    return NetworkParams('app/home/following/page', 'post');
  }

  static NetworkParams getExploreList() { //获取探索列表
    return NetworkParams('app/home/explore/page', 'post');
  }

  static NetworkParams getBanner() {
    return NetworkParams('app/home/banner', 'get');
  }

  static NetworkParams getCategoryFirst() {
    return NetworkParams('app/shop/categories/first', 'get');
  }

  static NetworkParams getCategorySecond() {
    return NetworkParams('app/shop/categories/second', 'get');
  }

  static NetworkParams getSkusByFirstCategory() {
    return NetworkParams('app/shop/skus/by-first-category', 'get');
  }

  static NetworkParams getSkusBySecondCategory() {
    return NetworkParams('app/shop/skus/by-second-category', 'get');
  }

  static NetworkParams getTagItemListByTagCode() {
    return NetworkParams('app/tagItem/listByTagCode', 'get');
  }

  static NetworkParams getTrendingList() {
    return NetworkParams('app/shop/skus/trending', 'get');
  }

  static NetworkParams getFeaturedList() {
    return NetworkParams('app/shop/skus/featured', 'get');
  }

  static NetworkParams getProductDetail(String skuCode) {
    return NetworkParams('app/shop/skus/$skuCode/detail', 'get');
  }

  static NetworkParams getProductExternalDetail(String skuCode) {
    return NetworkParams('app/shop/skus/$skuCode/recommend-detail', 'get');
  }

  static NetworkParams getProductColorsBySecondCategory() {
    return NetworkParams('app/shop/skus/by-second-category/colors', 'get');
  }

  static NetworkParams searchProducts() {
    return NetworkParams('app/shop/skus/search', 'get');
  }

  static NetworkParams getReviewSummary(String skuCode) {
    return NetworkParams('app/shop/skus/$skuCode/review-summary', 'get');
  }

  static NetworkParams getReviews(String skuCode) {
    return NetworkParams('app/shop/skus/$skuCode/reviews', 'get');
  }

  static NetworkParams getRelatedProductList(String skuCode) {
    return NetworkParams('app/shop/skus/$skuCode/relatedProductList', 'get');
  }

  static NetworkParams getSolutionDetail() {
    return NetworkParams('app/solution/detailById', 'get');
  }

  static NetworkParams getSolutionCommentsTree() {
    return NetworkParams('app/solution/comments/tree', 'get');
  }

  static NetworkParams likeSolutionCommentOrReply() {
    return NetworkParams('app/solution/comment/like', 'post');
  }

  static NetworkParams likeSolution() {
    return NetworkParams('app/solution/like', 'post');
  }

  static NetworkParams favoriteSolution() {
    return NetworkParams('app/solution/collect', 'post');
  }

  static NetworkParams commentSolution() {
    return NetworkParams('app/solution/comment', 'post');
  }

  static NetworkParams followUser(String? userId) { //关注作者
    return NetworkParams('app/rel/$userId/follow', 'post');
  }

  static NetworkParams unfollowUser(String? userId) { //取消关注作者
    return NetworkParams('app/rel/$userId/follow', 'delete');
  }

  static NetworkParams getTrendingWord() { //获取热搜词
    return NetworkParams('app/search/trendingWord', 'get');
  }

  static NetworkParams getSearchSuggest() { //获取搜索联想
    return NetworkParams('app/search/suggest', 'post');
  }

  static NetworkParams getSearchOverallResult() { //获取搜索结果
    return NetworkParams('app/search/result', 'post');
  }

 /// cart start
  static NetworkParams getCartItems() { //获取购物车商品,包含图片，数量，价格
    return NetworkParams('app/cart/items', 'get');
  }

  static NetworkParams getCartItemsSummary() { //获取购物车汇总信息，仅汇总信息，没有其他商品信息
    return NetworkParams('app/cart/items/summary', 'get');
  }

  static NetworkParams setCartItemChecked(String id) { //设置购物车商品是否选中
    return NetworkParams('app/cart/items/$id/checked', 'put');
  }

  static NetworkParams setCartItemsChecked() { //设置购物车商品全选/全不选
    return NetworkParams('app/cart/items/checked', 'put');
  }

  static NetworkParams getCartItemsCount() { //获取购物车商品数量（角标显示）
    return NetworkParams('app/cart/items/count', 'get');
  }

  static NetworkParams setCartItemQuantity(String id) { //设置购物车商品数量
    return NetworkParams('app/cart/items/$id/quantity', 'put');
  }

  static NetworkParams addCartItem() { //添加购物车商品
    return NetworkParams('app/cart/items', 'post');
  }

  static NetworkParams deleteCartItem(String id) { //删除购物车商品
    return NetworkParams('app/cart/items/$id', 'delete');
  }

  static NetworkParams deleteCartItems() { //删除购物车多件商品
    return NetworkParams('app/cart/items', 'delete');
  }
/// cart end
  
  static NetworkParams getUsableCoupons() { //获取可用和不可用的优惠券
    return NetworkParams('app/cart/coupon/usable', 'post');
  }

  static NetworkParams getCouponPreview() { //获取优惠券预览
    return NetworkParams('app/cart/coupon/preview', 'post');
  }

  static NetworkParams redeemCoupon() { //兑换优惠券
    return NetworkParams('app/coupon/redeem', 'post');
  }

  static NetworkParams getCheckoutSummary() { //获取结算汇总信息
    return NetworkParams('app/cart/checkout/summary', 'post');
  }

  static NetworkParams getCheckoutPreviewDirect() { //获取结算预览信息（直接支付）
    return NetworkParams('app/checkout/preview/direct', 'post');
  }

  static NetworkParams getDefaultShippingAddress() { //获取默认收货地址
    return NetworkParams('app/address/defaultShipping', 'get');
  }

  static NetworkParams getDefaultBillingAddress() { //获取默认账单地址
    return NetworkParams('app/address/defaultBilling', 'get');
  }

  static NetworkParams getAddressList() { //获取收货地址列表
    return NetworkParams('app/address/list', 'get');
  }

  static NetworkParams getAddressDetail() { //获取收货地址详情
    return NetworkParams('app/address/detail', 'get');
  }

  static NetworkParams addAddress() { //添加收货地址
    return NetworkParams('app/address/add', 'post');
  }

  static NetworkParams editAddress() { //编辑收货地址
    return NetworkParams('app/address/edit', 'post');
  }

  static NetworkParams deleteAddress() { //删除收货地址
    return NetworkParams('app/address/delete', 'post');
  }

  static NetworkParams setDefaultAddress() { //设置默认收货地址
    return NetworkParams('app/address/setDefault', 'post');
  }

  static NetworkParams getRegionCountries() { //获取国家列表
    return NetworkParams('app/region/countries', 'get');
  }

  static NetworkParams getRegionStates() { //获取州/省列表
    return NetworkParams('app/region/states', 'get');
  }

  static NetworkParams getRegionCities() { //获取城市列表
    return NetworkParams('app/region/cities', 'get');
  }

  static NetworkParams createOrder() { //创建订单
    return NetworkParams('app/order/createOrder', 'post');
  }

  /// 创建支付订单 v2（PayPal Mobile SDK：`queryParameters` 可传 `mode`，缺省 PAYPAL）
  static NetworkParams createPaymentBizV2() {
    return NetworkParams('app/payment/create/biz/v2', 'post');
  }
  /// Apple Pay：提交 PassKit 结果，由后端 PayPal confirm-payment-source + capture。
  /// 若后端路径不同，仅改此处即可。
  static NetworkParams confirmApplePayPayment() {
    return NetworkParams('app/payment/confirm/apple-pay', 'post');
  }
  
  static NetworkParams confirmPayment() { //确认支付
    return NetworkParams('app/payment/confirm', 'post', isForm: true);
  }

  static NetworkParams getRecentFriends() { //获取最近好友
    return NetworkParams('app/im/conversation/recent-friends', 'get');
  }
  
  static NetworkParams reportBrowse() { //浏览
    return NetworkParams('app/browse/report', 'post');

  }

  static NetworkParams getConversationFriends() { //获取会话好友
    return NetworkParams('app/im/conversation/friends', 'get');
  }

  static NetworkParams sendMessage() { //发送消息
    return NetworkParams('app/im/message/messages/send', 'post');
  }
}

