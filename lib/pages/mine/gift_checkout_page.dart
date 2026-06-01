import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/gift_redeem_result_page.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_network_image.dart';

class GiftCheckoutPage extends StatefulWidget {
  const GiftCheckoutPage({super.key, required this.itemId});

  final String itemId;

  @override
  State<GiftCheckoutPage> createState() => _GiftCheckoutPageState();
}

class _GiftCheckoutPageState extends State<GiftCheckoutPage> {
  static Color get _pageBackground => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryText => AppColor.color191919;
  static Color get _secondaryText => AppColor.textButton;
  static const Color _accent = Color(0xFFE45B3A);

  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _address1Controller = TextEditingController();
  final TextEditingController _address2Controller = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _payoutController = TextEditingController();

  GiftItem? _item;
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  bool _usePointsForShipping = false;

  @override
  void initState() {
    super.initState();
    _payoutController.addListener(_handleFieldChanged);
    _recipientController.addListener(_handleFieldChanged);
    _address1Controller.addListener(_handleFieldChanged);
    _cityController.addListener(_handleFieldChanged);
    _stateController.addListener(_handleFieldChanged);
    _zipController.addListener(_handleFieldChanged);
    _countryController.addListener(_handleFieldChanged);
    _emailController.addListener(_handleFieldChanged);
    _phoneController.addListener(_handleFieldChanged);
    _loadDetail();
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _payoutController.dispose();
    super.dispose();
  }

  void _handleFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await MineApiService.instance.fetchGiftItemDetail(
        widget.itemId,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _item = item;
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  bool get _isCash => (_item?.categoryId ?? '').toUpperCase() == 'CASH';
  bool get _isPhysical => (_item?.categoryId ?? '').toUpperCase() == 'PHYSICAL';
  bool get _isVirtual => (_item?.categoryId ?? '').toUpperCase() == 'VIRTUAL';

  bool get _canSubmit {
    if (_submitting || _item == null) return false;
    if (_item!.monthlyLimitReached) return false;
    if (_item!.stock <= 0) return false;
    if (_item!.needPoints > _item!.userAvailablePoints) return false;
    if (_isCash) {
      return _payoutController.text.trim().isNotEmpty;
    }
    if (_isPhysical) {
      return _recipientController.text.trim().isNotEmpty &&
          _address1Controller.text.trim().isNotEmpty &&
          _cityController.text.trim().isNotEmpty &&
          _stateController.text.trim().isNotEmpty &&
          _zipController.text.trim().isNotEmpty &&
          _countryController.text.trim().isNotEmpty &&
          _phoneController.text.trim().isNotEmpty;
    }
    if (_isVirtual) {
      return _emailController.text.trim().isNotEmpty ||
          _phoneController.text.trim().isNotEmpty;
    }
    return false;
  }

  Future<void> _submit() async {
    final item = _item;
    if (!_canSubmit || item == null) return;
    setState(() {
      _submitting = true;
    });
    try {
      final result = await MineApiService.instance.submitGiftRedeem(
        request: GiftRedeemSubmitRequest(
          itemId: item.itemId,
          recipientName: _recipientController.text.trim(),
          addressLine1: _address1Controller.text.trim(),
          addressLine2: _address2Controller.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          zip: _zipController.text.trim(),
          country: _countryController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          payoutType: _isCash ? 'PAYPAL' : '',
          payoutAccount: _payoutController.text.trim(),
          cashAmount: _isCash ? item.cashPrice : 0,
          usePointsForShipping: _isPhysical
              ? (_usePointsForShipping ? 1 : 0)
              : null,
        ),
      );
      if (!mounted) return;
      if (result.orderId.trim().isNotEmpty) {
        final detail = await MineApiService.instance.fetchGiftOrderDetail(
          result.orderId,
        );
        if (!mounted) return;
        final refreshed = await Get.to<bool>(
          () => GiftRedeemResultPage(
            orderId: result.orderId,
            initialDetail: detail,
          ),
        );
        if (mounted && refreshed == true) {
          Get.back(result: true);
        }
      } else {
        Get.snackbar('Success', 'Redeem request submitted');
        Get.back(result: true);
      }
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 375;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            double s(double value) => value * scale;
            final bottomActionInset =
                MediaQuery.paddingOf(context).bottom + s(110);

            return Stack(
              children: [
                Positioned.fill(child: Container(color: _pageBackground)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MinePageHeader(
                      title: 'Checkout Confirm',
                      scale: scale,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(
                          bottom:
                              MediaQuery.viewInsetsOf(context).bottom +
                              bottomActionInset,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                constraints.maxHeight - s(92),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_loading)
                                Padding(
                                  padding: EdgeInsets.only(top: s(32)),
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else if (_error != null)
                                Padding(
                                  padding: EdgeInsets.all(s(16)),
                                  child: Text(
                                    _error!,
                                    style: TextStyle(
                                      fontSize: s(12),
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                )
                              else if (_item != null) ...[
                                SizedBox(height: s(12)),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: s(12)),
                                  child: _SummaryCard(scale: scale, item: _item!),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    s(12),
                                    s(12),
                                    s(12),
                                    0,
                                  ),
                                  child: Text(
                                    _checkoutHint(_item!),
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: s(12),
                                      height: 16 / 12,
                                      color: _secondaryText,
                                    ),
                                  ),
                                ),
                                SizedBox(height: s(12)),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: s(12)),
                                  child: _buildForm(scale),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: s(12),
                  right: s(12),
                  bottom: s(48),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _canSubmit ? _submit : null,
                    child: Container(
                      height: s(42),
                      decoration: BoxDecoration(
                        color: _canSubmit
                            ? _accent
                            : (isDark
                                  ? AppColor.textMuted
                                  : const Color(0xFFD9D9D9)),
                        borderRadius: BorderRadius.circular(s(30)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _submitting ? 'Submitting...' : 'Confirm',
                        style: TextStyle(
                          fontSize: s(16),
                          fontWeight: FontWeight.w500,
                          color: _canSubmit
                              ? Colors.white
                              : const Color(0xFF333333),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _checkoutHint(GiftItem item) {
    if (_isCash) {
      return 'Cash rewards will be disbursed to your PayPal account.';
    }
    if (_isPhysical) {
      return item.deliveryCycleNote.isNotEmpty
          ? item.deliveryCycleNote
          : 'Physical gifts will be delivered to the shipping address you provide.';
    }
    return 'Virtual rewards will be sent to your account information after confirmation.';
  }

  Widget _buildForm(double scale) {
    if (_item == null) return const SizedBox.shrink();
    final item = _item!;
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(s(10), s(12), s(10), s(12)),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isCash ? 'Link' : (_isPhysical ? 'Shipping Info' : 'Account Info'),
            style: TextStyle(
              fontSize: s(14),
              height: 17 / 14,
              fontWeight: FontWeight.w500,
              color: _primaryText,
            ),
          ),
          SizedBox(height: s(8)),
          if (_isCash)
            _InputField(
              scale: scale,
              controller: _payoutController,
              hint: 'Enter Your PayPal Payment Link',
            ),
          if (_isPhysical) ...[
            _InputField(
              scale: scale,
              controller: _recipientController,
              hint: 'Recipient Name',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _address1Controller,
              hint: 'Address Line 1',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _address2Controller,
              hint: 'Address Line 2',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _cityController,
              hint: 'City',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _stateController,
              hint: 'State',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _zipController,
              hint: 'ZIP Code',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _countryController,
              hint: 'Country',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _phoneController,
              hint: 'Phone',
            ),
            if (item.shippingFlatFee > 0 ||
                item.shippingFreePointsThreshold > 0) ...[
              SizedBox(height: s(12)),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Use points for shipping',
                      style: TextStyle(fontSize: s(12), color: _secondaryText),
                    ),
                  ),
                  Switch(
                    value: _usePointsForShipping,
                    onChanged: (value) {
                      setState(() {
                        _usePointsForShipping = value;
                      });
                    },
                    activeThumbColor: _accent,
                  ),
                ],
              ),
            ],
          ],
          if (_isVirtual) ...[
            _InputField(
              scale: scale,
              controller: _emailController,
              hint: 'Email',
            ),
            SizedBox(height: s(10)),
            _InputField(
              scale: scale,
              controller: _phoneController,
              hint: 'Phone',
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.scale, required this.item});

  final double scale;
  final GiftItem item;

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      width: double.infinity,
      height: s(136),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(s(12)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(s(12), s(20), s(10), s(20)),
        child: Row(
          children: [
            Container(
              width: s(96),
              height: s(96),
              color: AppColor.placeholder,
              child: item.imageUrl.isNotEmpty || item.listImageUrl.isNotEmpty
                  ? AppNetworkImage(
                      imageUrl: item.imageUrl.isNotEmpty
                          ? item.imageUrl
                          : item.listImageUrl,
                      width: s(96),
                      height: s(96),
                      fit: BoxFit.cover,
                      errorWidget: const SizedBox.shrink(),
                    )
                  : const SizedBox.shrink(),
            ),
            SizedBox(width: s(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: s(4)),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: s(12),
                      color: _GiftCheckoutPageState._primaryText,
                    ),
                  ),
                  SizedBox(height: s(4)),
                  Text(
                    '1x',
                    style: TextStyle(
                      fontSize: s(10),
                      color: AppColor.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        'Points Consumed: ',
                        style: TextStyle(
                          fontSize: s(12),
                          color: _GiftCheckoutPageState._primaryText,
                        ),
                      ),
                      Text(
                        '${item.needPoints}',
                        style: TextStyle(
                          fontSize: s(14),
                          color: _GiftCheckoutPageState._accent,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: s(4)),
                  Row(
                    children: [
                      Text(
                        'Current Available Points: ',
                        style: TextStyle(
                          fontSize: s(12),
                          color: _GiftCheckoutPageState._primaryText,
                        ),
                      ),
                      Text(
                        '${item.userAvailablePoints}',
                        style: TextStyle(
                          fontSize: s(12),
                          color: _GiftCheckoutPageState._primaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.scale,
    required this.controller,
    required this.hint,
  });

  final double scale;
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    double s(double value) => value * scale;
    return Container(
      height: s(46),
      decoration: BoxDecoration(
        color: AppColor.surfaceMuted,
        borderRadius: BorderRadius.circular(s(34)),
        border: Border.all(color: AppColor.border),
      ),
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      alignment: Alignment.centerLeft,
      child: TextField(
        controller: controller,
        style: TextStyle(fontSize: s(14), color: AppColor.textPrimary),
        cursorColor: AppColor.primary,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(fontSize: s(14), color: AppColor.textMuted),
          isCollapsed: true,
        ),
      ),
    );
  }
}
