import 'dart:async';

import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/region_controller.dart';
import 'package:eclife/pages/address/model/address_model.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:eclife/controller/google_map_service.dart';

class AddressEditPage extends StatefulWidget {
  final AddressDTO address;

  AddressEditPage({super.key, AddressDTO? address})
    : address = address ?? AddressDTO();

  @override
  State<StatefulWidget> createState() {
    return _AddressEditPageState();
  }
}

class _AddressEditPageState extends State<AddressEditPage>
    with WidgetsBindingObserver {
  static const String _logName = 'AddressEditPage';

  void _d(String message) {
    // ignore: avoid_print
    print('[$_logName] $message');
  }

  late RegionController regionController;
  late GoogleMapService googleMapService;
  bool? _hasLocationPermission;
  GoogleMapController? _mapController;
  /// 与地图「我的位置」蓝点/箭头同步的坐标（非按钮点击时单独 GPS 拉取）
  LatLng? _mapMyLocationLatLng;
  StreamSubscription<Position>? _mapMyLocationSub;
  bool _didAutoFillOnMapReady = false;
  bool _didPromptLocationSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _d('initState');
    regionController = Get.put(RegionController(widget.address));
    googleMapService = Get.put(GoogleMapService());
    _checkAndRequestLocationPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopMapMyLocationTracking();
    _mapController = null;
    super.dispose();
  }

  void _stopMapMyLocationTracking() {
    _mapMyLocationSub?.cancel();
    _mapMyLocationSub = null;
  }

  /// 与原生地图 myLocation 图层同源：持续更新蓝点/箭头所在经纬度
  void _startMapMyLocationTracking() {
    _stopMapMyLocationTracking();
    _mapMyLocationSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen(
      (pos) {
        _mapMyLocationLatLng = LatLng(pos.latitude, pos.longitude);
        _d(
          'map myLocation puck lat=${pos.latitude} lng=${pos.longitude}',
        );
      },
      onError: (e) => _d('map myLocation stream error: $e'),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshLocationPermissionAfterResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    // 有键盘时整体上移一截，避免与固定 top:368 的表单抢高度；不依赖复杂布局计算。
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    final hasKeyboard = kb > 0;
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: EdgeInsets.only(bottom: kb),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: hasKeyboard ? 200 : 448,
              child: _buildMapSection(),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: const CustomAppBar(centerTitle: 'Address Edit'),
            ),
            Positioned(
              top: hasKeyboard ? 100 : 368,
              left: 0,
              right: 0,
              bottom: 84,
              child: _buildEditView(),
            ),
            Positioned(bottom: 0, left: 0, right: 0, child: _buildBottom()),
          ],
        ),
      ),
    );
  }

  void _setLocationPermission(bool granted) {
    if (!mounted) return;
    if (!granted) {
      _stopMapMyLocationTracking();
      _mapMyLocationLatLng = null;
    }
    setState(() {
      _hasLocationPermission = granted;
    });
    _d('location permission granted=$granted');
  }

  bool _needsOpenSettings(PermissionStatus status) {
    return status.isPermanentlyDenied || status.isRestricted;
  }

  Future<void> _promptOpenLocationSettings() async {
    if (!mounted || _didPromptLocationSettings) return;
    _didPromptLocationSettings = true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Location permission required'),
        content: const Text(
          'Please enable location access in Settings to use the map and your current location.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  /// 无权限则申请；拒绝则 no permission；永久拒绝则引导去设置后仍显示 no permission。
  Future<void> _checkAndRequestLocationPermission() async {
    var status = await Permission.locationWhenInUse.status;
    _d('location permission initial: $status');

    if (status.isGranted) {
      _setLocationPermission(true);
      _startMapMyLocationTracking();
      return;
    }

    if (_needsOpenSettings(status)) {
      await _promptOpenLocationSettings();
      if (!mounted) return;
      _setLocationPermission(false);
      return;
    }

    status = await Permission.locationWhenInUse.request();
    _d('location permission after request: $status');
    if (!mounted) return;

    if (status.isGranted) {
      _setLocationPermission(true);
      _startMapMyLocationTracking();
      return;
    }

    if (_needsOpenSettings(status)) {
      await _promptOpenLocationSettings();
    }

    _setLocationPermission(false);
  }

  /// 从系统设置返回后刷新权限，已授权则展示地图并尝试定位。
  Future<void> _refreshLocationPermissionAfterResume() async {
    final status = await Permission.locationWhenInUse.status;
    if (!mounted) return;

    final granted = status.isGranted;
    if (granted == _hasLocationPermission) return;

    _setLocationPermission(granted);
    if (granted) {
      _didPromptLocationSettings = false;
      _startMapMyLocationTracking();
      if (_mapController != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _bootstrapMapCamera();
        });
      }
    }
  }

  Future<void> _onUseCurrentLocationTap() async {
    if (_hasLocationPermission != true) {
      _didPromptLocationSettings = false;
      await _checkAndRequestLocationPermission();
      if (_hasLocationPermission != true) return;
    }
    await _applyGeoFromMapMyLocation();
  }

  Widget _buildMapSection() {
    if (_hasLocationPermission == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasLocationPermission == false) {
      return Container(
        color: Colors.transparent,
        alignment: Alignment.center,
        child: Text(
          'No permission',
          style: TextStyle(fontSize: 16, color: AppColor.textSecondary),
        ),
      );
    }

    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(1.3521, 103.8198),
        zoom: 14,
      ),
      onMapCreated: _onMapCreated,
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: false,
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _d('onMapCreated');
    _mapController = controller;
    if (_hasLocationPermission == true) {
      _startMapMyLocationTracking();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _bootstrapMapCamera();
    });
  }

  /// 首进地图：等蓝点坐标出现后移动镜头；可选自动填充一次地址
  Future<void> _bootstrapMapCamera() async {
    if (_hasLocationPermission != true) return;

    _d('_bootstrapMapCamera: wait for map myLocation puck');
    final here = await _waitForMapMyLocationLatLng(
      timeout: const Duration(seconds: 8),
    );
    if (!mounted || here == null) {
      _d('_bootstrapMapCamera: no map puck position yet');
      return;
    }

    final c = _mapController;
    if (c != null) {
      await c.animateCamera(CameraUpdate.newLatLngZoom(here, 16));
      _d('_bootstrapMapCamera: animateCamera to map puck');
    }

    if (!_didAutoFillOnMapReady) {
      _didAutoFillOnMapReady = true;
      await _resolveGeoAt(here, logPrefix: '_bootstrapMapCamera');
    }
  }

  /// 点击「Use my current location」：用地图上蓝点/箭头坐标，不再单独 getCurrentPosition
  Future<void> _applyGeoFromMapMyLocation() async {
    if (_hasLocationPermission != true) return;

    var here = _mapMyLocationLatLng;
    if (here == null) {
      here = await _waitForMapMyLocationLatLng(
        timeout: const Duration(seconds: 5),
      );
    }
    if (!mounted) return;
    if (here == null) {
      Fluttertoast.showToast(
        msg: 'Waiting for map location. Tap the map location button first.',
      );
      _d('_applyGeoFromMapMyLocation: map puck latlng still null');
      return;
    }

    _d(
      '_applyGeoFromMapMyLocation: use map puck '
      'lat=${here.latitude} lng=${here.longitude}',
    );
    await _resolveGeoAt(here, logPrefix: '_applyGeoFromMapMyLocation');
  }

  Future<LatLng?> _waitForMapMyLocationLatLng({
    required Duration timeout,
  }) async {
    if (_mapMyLocationLatLng != null) return _mapMyLocationLatLng;

    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_mapMyLocationLatLng != null) return _mapMyLocationLatLng;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!mounted) return null;
    }

    // 兜底：与地图图层同源再拉一次（仅等待超时，不在按钮路径主动调用）
    final pos = await googleMapService.getCurrentPosition();
    if (pos != null) {
      _mapMyLocationLatLng = LatLng(pos.latitude, pos.longitude);
    }
    return _mapMyLocationLatLng;
  }

  Future<void> _resolveGeoAt(LatLng here, {required String logPrefix}) async {
    final resolved = await googleMapService.resolveLocationDetails(here);
    final geo = resolved.components;
    if (geo != null) {
      _d(
        '$logPrefix: country=${geo.country}, '
        'state=${geo.state}, city=${geo.city}',
      );
    } else {
      _d('$logPrefix: reverse geocode components empty');
    }

    final label = resolved.label;
    if (!mounted) return;
    if (label == null || label.isEmpty) {
      _d('$logPrefix: empty label, not updating field');
      return;
    }

    regionController.locationTextController.text = label;
    _d('$logPrefix: locationTextController set, len=${label.length}');
  }

  Widget _buildEditView() {
    final bottomPad = MediaQuery.viewInsetsOf(context).bottom;
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(38),
            topRight: Radius.circular(38),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 38,
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.only(left: 12, right: 0, top: 0, bottom: 0),
              decoration: BoxDecoration(
                color: AppColor.surfaceMuted,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: TextField(
                  controller: regionController.locationController,
                  onSubmitted: (value) => null,
                  onChanged: (value) => null,
                  style: TextStyle(fontSize: 17, color: AppColor.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search Location',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(
                        left: 0,
                        right: 0,
                        top: 0,
                        bottom: 0,
                      ),
                      child: VImage('ic_search_24_24.png'),
                    ),

                    prefixIconConstraints: BoxConstraints(
                      minWidth: 24, // 最小宽度
                      minHeight: 24, // 最小高度
                      maxWidth: 24, // 最大宽度
                      maxHeight: 24, // 最大高度
                    ),
                    contentPadding: EdgeInsets.only(left: 48), // 左边距 48
                    border: OutlineInputBorder(),
                    isDense: true,
                    enabledBorder: OutlineInputBorder(
                      // 普通状态
                      borderSide: BorderSide(
                        color: Colors.transparent, // 这里会生效
                        width: 0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      // 聚焦状态（可选）
                      borderSide: BorderSide(
                        color: Colors.transparent,
                        width: 1.5 * 0, // 聚焦时可以稍微加粗
                      ),
                    ),
                  ),
                ),
              ),
            ),
            D(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: bottomPad + 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 54,
                      child: GestureDetector(
                        onTap: _onUseCurrentLocationTap,
                        child: Row(
                          children: [
                            W(18),
                            VImage('ic_location_22_22', width: 22, height: 22),
                            W(6),
                            Text(
                              'Use my current location',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.textPrimary,
                              ),
                            ),
                            Spacer(),
                            VImage(
                              'ic_right_arrow_gray_16_16',
                              width: 16,
                              height: 16,
                            ),
                            W(20),
                          ],
                        ),
                      ),
                    ),
                    D(),
                    H(12),
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'Location',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(6),
                    //location
                    Container(
                      height: 72,
                      margin: EdgeInsets.only(left: 16, right: 16),
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.pageBackground,
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          W(6),
                          Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: VImage(
                              'ic_location_22_22',
                              width: 14,
                              height: 14,
                            ),
                          ),
                          W(6),
                          Expanded(
                            child: ColoredBox(
                              color: AppColor.surface,
                              child: TextField(
                                controller:
                                    regionController.locationTextController,
                                onSubmitted: (value) => null,
                                onChanged: (value) => null,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.textPrimary,
                                  height: 1.6,
                                  fontWeight: FontWeight(500),
                                ),
                                maxLines: 2,
                                decoration: InputDecoration(
                                  hintText: 'location',

                                  contentPadding: EdgeInsets.only(
                                    left: 0,
                                  ), // 左边距 48
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                  enabledBorder: OutlineInputBorder(
                                    // 普通状态
                                    borderSide: BorderSide(
                                      color: Colors.transparent, // 这里会生效
                                      width: 0,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    // 聚焦状态（可选）
                                    borderSide: BorderSide(
                                      color: Colors.transparent,
                                      width: 1.5 * 0, // 聚焦时可以稍微加粗
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          W(26),
                        ],
                      ),
                    ),
                    H(4),

                    //Recipient Name
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'Recipient Name',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    _buildTextField(
                      'username',
                      regionController.recipientNameController,
                    ),
                    H(4),
                    //Phone Number
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'Phone Number',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    //phone number
                    _buildTextField(
                      'phone number',
                      regionController.phoneNumberController,
                    ),
                    H(4),
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'Email',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    _buildTextField('email', regionController.emailController),
                    H(4),
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'Street Address 1',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    _buildTextField(
                      'address 1',
                      regionController.address0Controller,
                    ),
                    H(4),
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'Street Address 2',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    _buildTextField(
                      'address 2',
                      regionController.address1Controller,
                    ),
                    H(4),
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'country/state/city',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    GestureDetector(
                      onTap: () {
                        regionController.showRegionBottomSheet(
                          widget.address.country ?? '',
                          widget.address.state ?? '',
                          widget.address.city ?? '',
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 48,
                        margin: EdgeInsets.only(left: 16, right: 16),
                        padding: EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.pageBackground,
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                        child: Text(
                          '${regionController.address.value.country ?? ''} ${regionController.address.value.state ?? ''} ${regionController.address.value.city ?? ''}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColor.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    H(4),
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        'postcode',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ),
                    H(4),
                    _buildTextField(
                      'postcode',
                      regionController.postcodeController,
                    ),
                    H(4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller) {
    return Container(
      width: double.infinity,
      height: 48,
      margin: EdgeInsets.only(left: 16, right: 16),
      padding: EdgeInsets.symmetric(vertical: 0, horizontal: 0),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppColor.pageBackground,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: SimpleTextField(
        editingController: controller,
        hint: hint,
        fontSize: 16,
        fontColor: AppColor.textPrimary,
        fontWeight: FontWeight(500),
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
        text: 'Confirm',
        radius: 21,
        onPressed: () {
          regionController.saveAddress();
        },
        // width: double.infinity, height: 42,
        fontSize: 16,
        textColor: Colors.white,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
