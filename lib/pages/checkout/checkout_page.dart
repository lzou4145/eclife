import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/address_controller.dart';
import 'package:eclife/controller/checkout_controller.dart';
import 'package:eclife/pages/checkout/CheckoutProductItem.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:eclife/widget/CustomCheckbox.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckoutPage extends StatefulWidget {
  final String? sdk;

  const CheckoutPage({super.key, this.sdk});

  @override
  State<StatefulWidget> createState() {
    return _CheckoutPageState();
  }
}

class _CheckoutPageState extends State<CheckoutPage> {
  late AddressController addressController;
  late CheckoutController controller;

  @override
  void initState() {
    super.initState();
    addressController = Get.put<AddressController>(AddressController());
    addressController.getShippingAddress();
    addressController.getBillingAddress();

    controller = Get.put<CheckoutController>(CheckoutController());
    controller.configure(sku: widget.sdk);
    if (widget.sdk != null) {
      controller.getCheckoutPreviewDirect(widget.sdk!);
    } else {
      controller.getCheckoutPreviewCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      appBar: CustomAppBar(
        centerTitle: 'Checkout',
        backgroundColor: AppColor.surface,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  H(12),
                  buildShipToAddress(),
                  H(12),
                  _buildCheckbox(),
                  H(12),
                  _buildBillingAddress(),
                  H(12),
                  _buildOrderSummary(),
                  H(12),
                  _buildOrderSummaryItem(),
                ],
              ),
            ),
          ),
          _buildBottom(),
        ],
      ),
    );
  }

  Widget buildShipToAddress() {
    return Container(
      width: double.infinity,
      height: 140,
      margin: EdgeInsets.symmetric(horizontal: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Obx(() {
        final address = addressController.selectedShippingAddress.value;
        if (address == null) {
          return Center(
            child: GestureDetector(
              onTap: () {
                addressController.showAddressListBottomSheet(
                  AddressType.shipping,
                );
              },
              child: Text(
                'Please select a shipping address',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColor.primary,
                ),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ship to',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
            H(8),
            Text(
              address.recipientName ?? '',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
            H(6),
            Text(
              address.detail1 ?? '',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColor.textPrimary,
              ),
            ),
            H(6),
            Text(
              '${address.city ?? ''}, ${address.state ?? ''}, ${address.postcode ?? ''}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
            H(6),
            Text(
              '${address.phone ?? ''} ${address.mail ?? ''}'.trim(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColor.textPrimary,
              ),
            ),
            H(8),
            Row(
              children: [
                Spacer(),
                GestureDetector(
                  onTap: () {
                    addressController.showAddressListBottomSheet(
                      AddressType.shipping,
                    );
                  },
                  child: Text(
                    'Select other address',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildCheckbox() {
    return Obx(
      () => Row(
        children: [
          W(20),
          CustomCheckbox(
            value: addressController.sameAddress.value,
            onChanged: (value) {
              addressController.sameAddress.value = value ?? false;
            },
            width: 20,
            height: 20,
            uncheckedImage: 'ic_checkbox_square_unchecked_20_20',
            checkedImage: 'ic_checkbox_square_checked_20_20',
          ),
          W(8),
          Text(
            'Billing address same as shipping',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColor.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillingAddress() {
    return Obx(
      () => addressController.sameAddress.value
          ? Empty()
          : Container(
              width: double.infinity,
              height: 140,
              margin: EdgeInsets.symmetric(horizontal: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColor.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Billing Address',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    H(8),
                    Text(
                      addressController.selectedBillingAddress.value?.recipientName ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    H(6),
                    Text(
                      addressController.selectedBillingAddress.value?.detail1 ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    H(6),
                    Text(
                      '${addressController.selectedBillingAddress.value?.city ?? ''}, ${addressController.selectedBillingAddress.value?.state ?? ''}, ${addressController.selectedBillingAddress.value?.postcode ?? ''}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    H(6),
                    Text(
                      '${addressController.selectedBillingAddress.value?.phone ?? ''} ${addressController.selectedBillingAddress.value?.mail ?? ''}'
                          .trim(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    H(8),
                    Row(
                      children: [
                        Spacer(),
                        GestureDetector(
                          onTap: () {
                            addressController.showAddressListBottomSheet(
                              AddressType.billing,
                            );
                          },
                          child: Text(
                            'Select other address',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: AppColor.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      width: double.infinity,
      height: 180,
      margin: EdgeInsets.symmetric(horizontal: 12),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Obx(() {
        final summary = controller.checkoutSummary.value;
        final couponCode =
            _couponCodeLabel(summary?.couponCode) ??
            _couponCodeLabel(controller.selectedCoupon.value.couponCode);
        final couponDiscount = summary?.couponDiscount ?? 0.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
            H(6),
            Row(
              children: [
                Text(
                  'Product subtotal (items ${controller.checkoutSummary.value?.items?.fold<int>(0, (sum, item) => sum + (item.quantity ?? 0)) ?? 0})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${(summary?.totalLinedPrice ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
            H(6),
            Row(
              children: [
                Text(
                  'Discount',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  '-\$${(summary?.discount ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
            H(6),
            Row(
              children: [
                Text(
                  'Coupon',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColor.textPrimary,
                  ),
                ),
                W(8),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // controller.selectCoupon();
                    },
                    child: Text(
                      couponCode ?? '',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: AppColor.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Text(
                  '-\$${couponDiscount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColor.primary,
                  ),
                ),
              ],
            ),
            H(6),
            Row(
              children: [
                Text(
                  'Shipping & Handling',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${(summary?.shipping ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
            H(6),
            Row(
              children: [
                Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${(summary?.subtotal ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
            H(6),
            Row(
              children: [
                Text(
                  'Tax',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${(summary?.tax ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
            H(10),
            Row(
              children: [
                Text(
                  'All total',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${(summary?.alltotal ?? 0.0).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  String? _couponCodeLabel(String? value) {
    final text = value?.trim();
    if (text == null || text.isEmpty) return null;
    final lower = text.toLowerCase();
    if (lower == 'null' ||
        lower == 'enter coupon code' ||
        lower == 'select coupon' ||
        lower == 'select coupons') {
      return null;
    }
    return text;
  }

  Widget _buildOrderSummaryItem() {
    return Obx(
      () => Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 12),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review products',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.textPrimary,
              ),
            ),
            H(8),
            ListView.separated(
              padding: EdgeInsets.zero,
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (context, index) => CheckoutProductItem(
                item: controller.checkoutSummary.value?.items?[index],
              ),
              separatorBuilder: (context, index) => H(8),
              itemCount: controller.checkoutSummary.value?.items?.length ?? 0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottom() {
    return Container(
      height: 88,
      padding: EdgeInsets.only(left: 12, right: 12, top: 6, bottom: 40),
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            blurRadius: 6,
            offset: Offset(0, -4),
            spreadRadius: -1,
          ),
        ],
      ),
      child: SmartButton(
        text: 'Pay now',
        radius: 21,
        onPressed: () {
          controller.showPayTypeSelectBottomSheet();
        },
        // width: double.infinity, height: 42,
        fontSize: 16,
        textColor: Colors.white,
        fontWeight: FontWeight.w500,
        backgroundColor: AppColor.primary,
      ),
    );
  }
}
