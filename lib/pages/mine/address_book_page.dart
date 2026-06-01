import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/add_edit_address_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';

class AddressBookPage extends StatefulWidget {
  const AddressBookPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static const Color _accentColor = Color(0xFFE45B3A);
  static Color get _lineColor => AppColor.border;

  @override
  State<AddressBookPage> createState() => _AddressBookPageState();
}

class _AddressBookPageState extends State<AddressBookPage> {
  bool _loading = true;
  String? _error;
  List<AddressItem> _addresses = const [];

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await MineApiService.instance.fetchAddresses(showLoading: false);
      if (!mounted) return;
      setState(() {
        _addresses = list;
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

  Future<void> _deleteAddress(String id) async {
    try {
      await MineApiService.instance.deleteAddress(id);
      _loadAddresses();
    } catch (error) {
      logMineError(error);
      Get.snackbar('Error', error.toString());
    }
  }

  Future<void> _setDefault(String id) async {
    try {
      await MineApiService.instance.setDefaultAddress(id);
      _loadAddresses();
    } catch (error) {
      logMineError(error);
      Get.snackbar('Error', error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AddressBookPage._pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double scale = width / 375;
            double s(double value) => value * scale;

            return MineFixedHeaderScrollPage(
              title: 'Address Book',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              headerBackgroundColor: AddressBookPage._surfaceColor,
              onRefresh: _loadAddresses,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_loading)
                    Padding(
                      padding: EdgeInsets.only(top: s(32)),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else ...[
                    if (_error != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          s(12),
                          s(12),
                          s(12),
                          0,
                        ),
                        child: Text(
                          _error!,
                          style: TextStyle(
                            fontSize: s(12),
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ..._addresses.map(
                      (item) => Padding(
                        padding: EdgeInsets.only(
                          left: s(12),
                          right: s(12),
                          top: s(12),
                        ),
                        child: _AddressCard(
                          scale: scale,
                          address: [
                            item.detail,
                            item.city,
                            item.state,
                            item.country,
                            item.postcode,
                          ].where((e) => e.isNotEmpty).join(', '),
                          phone: item.phone,
                          name: item.recipientName,
                          isDefault:
                              item.isDefaultBilling ||
                              item.isDefaultShipping,
                          onEdit: () async {
                            final result = await Get.to(
                              () => AddEditAddressPage(
                                addressId: item.id,
                              ),
                            );
                            if (result == true) _loadAddresses();
                          },
                          onDelete: () => _deleteAddress(item.id),
                          onMakeDefault: () => _setDefault(item.id),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: s(20)),
                  Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () async {
                        final result = await Get.to(
                          () => const AddEditAddressPage(),
                        );
                        if (result == true) _loadAddresses();
                      },
                      child: Container(
                        width: s(275),
                        height: s(42),
                        decoration: BoxDecoration(
                          color: AddressBookPage._accentColor,
                          borderRadius: BorderRadius.circular(s(30)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '+',
                              style: TextStyle(
                                fontSize: s(20),
                                height: 1,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: s(6)),
                            Text(
                              'Add New Address',
                              style: TextStyle(
                                fontSize: s(16),
                                height: 19 / 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: -0.33 * scale,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: s(34)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final double scale;
  final String address;
  final String phone;
  final String name;
  final bool isDefault;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onMakeDefault;

  const _AddressCard({
    required this.scale,
    required this.address,
    required this.phone,
    required this.name,
    required this.isDefault,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
  });

  @override
  Widget build(BuildContext context) {
    final height = address.length > 45 ? 127 : 107;
    return Container(
      width: double.infinity,
      height: height * scale,
      decoration: BoxDecoration(
        color: AddressBookPage._surfaceColor,
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12 * scale,
          8 * scale,
          12 * scale,
          8 * scale,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              address,
              maxLines: address.length > 45 ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14 * scale,
                height: 17 / 14,
                fontWeight: FontWeight.w400,
                color: AddressBookPage._primaryTextColor,
                letterSpacing: -0.33 * scale,
              ),
            ),
            SizedBox(height: 5 * scale),
            Text(
              phone,
              style: TextStyle(
                fontSize: 14 * scale,
                height: 17 / 14,
                fontWeight: FontWeight.w400,
                color: AddressBookPage._primaryTextColor,
                letterSpacing: -0.33 * scale,
              ),
            ),
            SizedBox(height: 5 * scale),
            Text(
              name,
              style: TextStyle(
                fontSize: 14 * scale,
                height: 17 / 14,
                fontWeight: FontWeight.w500,
                color: AddressBookPage._primaryTextColor,
                letterSpacing: -0.33 * scale,
              ),
            ),
            const Spacer(),
            Container(height: 1, color: AddressBookPage._lineColor),
            SizedBox(height: 8 * scale),
            Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onMakeDefault,
                  child: Row(
                    children: [
                      Container(
                        width: 13 * scale,
                        height: 13 * scale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColor.textMuted,
                            width: 1,
                          ),
                          color: isDefault
                              ? AddressBookPage._accentColor
                              : Colors.transparent,
                        ),
                        child: isDefault
                            ? Center(
                                child: Container(
                                  width: 7 * scale,
                                  height: 7 * scale,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      SizedBox(width: 4 * scale),
                      Text(
                        'Make Default',
                        style: TextStyle(
                          fontSize: 12 * scale,
                          height: 14 / 12,
                          fontWeight: FontWeight.w400,
                          color: isDefault
                              ? AddressBookPage._accentColor
                              : AddressBookPage._secondaryTextColor,
                          letterSpacing: -0.33 * scale,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onEdit,
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 12 * scale,
                      height: 14 / 12,
                      fontWeight: FontWeight.w400,
                      color: AddressBookPage._secondaryTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
                SizedBox(width: 12 * scale),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onDelete,
                  child: Text(
                    'Delete',
                    style: TextStyle(
                      fontSize: 12 * scale,
                      height: 14 / 12,
                      fontWeight: FontWeight.w400,
                      color: AddressBookPage._secondaryTextColor,
                      letterSpacing: -0.33 * scale,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
