import 'dart:async';

import 'package:dio/dio.dart';
import 'package:eclife/constants/constant.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/utils/dio_proxy_util.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// 逆地理解析出的国家 / 州省 / 城市（Google Geocoding address_components）
class GeoAddressComponents {
  final String? country;
  final String? state;
  final String? city;

  const GeoAddressComponents({this.country, this.state, this.city});

  @override
  String toString() =>
      'GeoAddressComponents(country: $country, state: $state, city: $city)';
}

/// 一次逆地理 + 可选附近 POI 的合并结果
class ResolvedMapLocation {
  final GeoAddressComponents? components;
  final String? label;

  const ResolvedMapLocation({this.components, this.label});
}

class GoogleMapService extends BaseController {
  static const String _logName = 'GoogleMapService';
  static const Duration _geocodeTimeout = Duration(seconds: 12);
  static const Duration _placesTimeout = Duration(seconds: 6);

  void _d(String message) {
    // ignore: avoid_print
    print('[$_logName] $message');
  }

  late final Dio _dio = _createGoogleApiDio();

  Dio _createGoogleApiDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: _geocodeTimeout,
        receiveTimeout: _geocodeTimeout,
      ),
    );
    DioProxyUtil.applyTo(dio, logTag: _logName);
    return dio;
  }

  /// 获取当前设备经纬度（需已申请定位权限、且系统定位服务已开启）
  Future<Position?> getCurrentPosition() async {
    _d('getCurrentPosition: start');
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _d('getCurrentPosition: location service disabled');
        return null;
      }
      var permission = await Geolocator.checkPermission();
      _d('getCurrentPosition: checkPermission -> $permission');
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        _d('getCurrentPosition: requestPermission -> $permission');
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _d('getCurrentPosition: permission not granted, abort');
        return null;
      }

      // 无 timeLimit 时 getCurrentPosition 可能长时间不返回（室内/冷启动 GPS 等），
      // 与官方建议一致：可配合 getLastKnownPosition 兜底。
      _d(
        'getCurrentPosition: await fresh fix (timeLimit=15s, high), '
        'stuck after this line = still waiting for OS location callback',
      );
      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
        _d(
          'getCurrentPosition: ok lat=${pos.latitude} lng=${pos.longitude} '
          'accuracy=${pos.accuracy}m',
        );
        return pos;
      } on TimeoutException catch (e) {
        _d('getCurrentPosition: TimeoutException after 15s -> $e');
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          _d(
            'getCurrentPosition: fallback lastKnown lat=${last.latitude} '
            'lng=${last.longitude} accuracy=${last.accuracy}m',
          );
          return last;
        }
        _d('getCurrentPosition: lastKnown also null, give up');
        return null;
      }
    } catch (e, st) {
      _d('getCurrentPosition: error $e\n$st');
      return null;
    }
  }

  /// 逆地理（country/state/city + 地址文案）一次请求；POI 可选、短超时，失败则用 formatted_address
  Future<ResolvedMapLocation> resolveLocationDetails(LatLng latLng) async {
    _d(
      'resolveLocationDetails: start lat=${latLng.latitude} lng=${latLng.longitude}',
    );
    final geocodeFuture = _fetchFirstGeocodeResult(latLng);
    final placesFuture = _nearestPoiName(latLng);
    final first = await geocodeFuture;
    final components = _componentsFromGeocodeResult(first);
    final formatted = first?['formatted_address'] as String?;
    final poi = await placesFuture;
    final label = (poi != null && poi.isNotEmpty) ? poi : formatted;
    _d(
      'resolveLocationDetails: components=$components labelLen=${label?.length ?? 0}',
    );
    return ResolvedMapLocation(components: components, label: label);
  }

  /// 在坐标附近做 POI 查询，优先返回一个可读地点名；无结果时回退到 Geocoding 的 formatted_address
  Future<String?> resolvePoiOrAddress(LatLng latLng) async {
    final resolved = await resolveLocationDetails(latLng);
    return resolved.label;
  }

  GeoAddressComponents? _componentsFromGeocodeResult(
    Map<String, dynamic>? first,
  ) {
    if (first == null) return null;
    final components = first['address_components'] as List<dynamic>?;
    if (components == null || components.isEmpty) return null;
    final country = _longNameFromComponents(components, 'country');
    final state = _longNameFromComponents(
      components,
      'administrative_area_level_1',
    );
    final city =
        _longNameFromComponents(components, 'locality') ??
        _longNameFromComponents(components, 'administrative_area_level_2') ??
        _longNameFromComponents(components, 'sublocality') ??
        _longNameFromComponents(components, 'postal_town');
    return GeoAddressComponents(country: country, state: state, city: city);
  }

  /// Places Nearby Search：取距离最近且可用的名称字段
  Future<String?> _nearestPoiName(LatLng latLng) async {
    _d('Places nearby: request (radius=80m, timeout=${_placesTimeout.inSeconds}s)');
    try {
      final resp = await _dio.getUri<Map<String, dynamic>>(
        Uri.https('maps.googleapis.com', '/maps/api/place/nearbysearch/json', {
          'location': '${latLng.latitude},${latLng.longitude}',
          'radius': '80',
          'key': Constant.googleMapsApiKey,
        }),
        options: Options(
          connectTimeout: _placesTimeout,
          receiveTimeout: _placesTimeout,
        ),
      );
      final data = resp.data;
      if (data == null) {
        _d('Places nearby: response body is null');
        return null;
      }
      final status = data['status'] as String?;
      if (status != 'OK' && status != 'ZERO_RESULTS') {
        _d(
          'Places nearby: status=$status error=${data['error_message'] ?? ''} '
          '(需启用 Places API 等)',
        );
        return null;
      }
      if (status == 'ZERO_RESULTS') {
        _d('Places nearby: ZERO_RESULTS');
        return null;
      }
      final results = data['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        _d('Places nearby: no results in payload');
        return null;
      }
      _d('Places nearby: OK, count=${results.length}');
      final first = results.first as Map<String, dynamic>;
      final name = first['name'] as String?;
      final vicinity = first['vicinity'] as String?;
      if (name != null && name.isNotEmpty && vicinity != null && vicinity.isNotEmpty) {
        return '$name · $vicinity';
      }
      return name ?? vicinity;
    } on DioException catch (e, st) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        _d('Places nearby: timeout, skip POI');
      } else {
        _d('Places nearby: network error $e\n$st');
      }
      return null;
    } catch (e, st) {
      _d('Places nearby: error $e\n$st');
      return null;
    }
  }

  /// 逆地理解析 country / state / city
  Future<GeoAddressComponents?> resolveAddressComponents(LatLng latLng) async {
    final resolved = await resolveLocationDetails(latLng);
    return resolved.components;
  }

  String? _longNameFromComponents(List<dynamic> components, String type) {
    for (final raw in components) {
      if (raw is! Map<String, dynamic>) continue;
      final types = raw['types'] as List<dynamic>?;
      if (types == null || !types.contains(type)) continue;
      final name = raw['long_name'] as String?;
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
  }

  Future<Map<String, dynamic>?> _fetchFirstGeocodeResult(LatLng latLng) async {
    _d('Geocoding: request reverse');
    try {
      final resp = await _dio.getUri<Map<String, dynamic>>(
        Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
          'latlng': '${latLng.latitude},${latLng.longitude}',
          'key': Constant.googleMapsApiKey,
        }),
      );
      final data = resp.data;
      if (data == null) {
        _d('Geocoding: response body is null');
        return null;
      }
      final status = data['status'] as String?;
      if (status != 'OK' && status != 'ZERO_RESULTS') {
        _d(
          'Geocoding: status=$status error=${data['error_message'] ?? ''}',
        );
        return null;
      }
      if (status == 'ZERO_RESULTS') {
        _d('Geocoding: ZERO_RESULTS');
        return null;
      }
      final results = data['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        _d('Geocoding: no results in payload');
        return null;
      }
      _d('Geocoding: OK, count=${results.length}');
      return results.first as Map<String, dynamic>;
    } on DioException catch (e, st) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        _d('Geocoding: timeout (无法访问 maps.googleapis.com 或网络较慢)');
      } else {
        _d('Geocoding: network error $e\n$st');
      }
      return null;
    } catch (e, st) {
      _d('Geocoding: error $e\n$st');
      return null;
    }
  }
}
