import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';

///取Device相關資訊的類
class DeviceInfoUtils {
  static AndroidDeviceInfo? _androidInfo;
  static IosDeviceInfo? _iosInfo;

  //初始化
  static _init() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      _androidInfo = await deviceInfo.androidInfo;
    } else if (Platform.isIOS) {
      _iosInfo = await deviceInfo.iosInfo;
    }
  }

  //取得DeviceId
  static Future<String> getDeviceId() async {
    if (Platform.isAndroid) {
      if (_androidInfo == null) {
        await _init();
      }
      return _androidInfo!.device;
    } else if (Platform.isIOS) {
      if (_iosInfo == null) {
        await _init();
      }
      return _iosInfo!.identifierForVendor!;
    }
    return "";
  }

  //取得DeviceType
  static Future<String> getDeviceType() async {
    if (Platform.isAndroid) {
      if (_androidInfo == null) {
        await _init();
      }
      //Redmi 7
      return _androidInfo!.model;
    } else if (Platform.isIOS) {
      if (_iosInfo == null) {
        await _init();
      }
      // iPhone 7Plus
      String deviceName =
          getCurrentDeviceModelName(deviceModel: _iosInfo!.utsname.machine!);
      return deviceName;
    }
    return "";
  }

  // 获取设备所有信息
  static Future<Map> getDeviceInfo() async {
    if (Platform.isAndroid) {
      if (_androidInfo == null) {
        await _init();
      }
      return _readAndroidBuildData(_androidInfo!);
    } else if (Platform.isIOS) {
      if (_iosInfo == null) {
        await _init();
      }
      return _readIosDeviceInfo(_iosInfo!);
    }
    return null!;
  }

  static Map<String, dynamic> _readAndroidBuildData(AndroidDeviceInfo build) {
    return <String, dynamic>{
      'version.securityPatch': build.version.securityPatch,
      'version.sdkInt': build.version.sdkInt,
      'version.release': build.version.release,
      'version.previewSdkInt': build.version.previewSdkInt,
      'version.incremental': build.version.incremental,
      'version.codename': build.version.codename,
      'version.baseOS': build.version.baseOS,
      'board': build.board,
      'bootloader': build.bootloader,
      'brand': build.brand,
      'device': build.device,
      'display': build.display,
      'fingerprint': build.fingerprint,
      'hardware': build.hardware,
      'host': build.host,
      'id': build.id,
      'manufacturer': build.manufacturer,
      'model': build.model,
      'product': build.product,
      'supported32BitAbis': build.supported32BitAbis,
      'supported64BitAbis': build.supported64BitAbis,
      'supportedAbis': build.supportedAbis,
      'tags': build.tags,
      'type': build.type,
      'isPhysicalDevice': build.isPhysicalDevice,
      'systemFeatures': build.systemFeatures,
    };
  }

  static Map<String, dynamic> _readIosDeviceInfo(IosDeviceInfo data) {
    return <String, dynamic>{
      'name': data.name,
      'systemName': data.systemName,
      'systemVersion': data.systemVersion,
      'model': data.model,
      'localizedModel': data.localizedModel,
      'identifierForVendor': data.identifierForVendor,
      'isPhysicalDevice': data.isPhysicalDevice,
      'utsname.sysname:': data.utsname.sysname,
      'utsname.nodename:': data.utsname.nodename,
      'utsname.release:': data.utsname.release,
      'utsname.version:': data.utsname.version,
      'utsname.machine:': data.utsname.machine,
    };
  }

  static String getCurrentDeviceModelName({String deviceModel = ''}) {
    if (deviceModel == 'iPhone3,1') return "iPhone 4";
    if (deviceModel == "iPhone3,2") return "iPhone 4";
    if (deviceModel == "iPhone3,3") return "iPhone 4";
    if (deviceModel == "iPhone4,1") return "iPhone 4S";
    if (deviceModel == "iPhone5,1") return "iPhone 5";
    if (deviceModel == "iPhone5,2") return "iPhone 5 (GSM+CDMA)";
    if (deviceModel == "iPhone5,3") return "iPhone 5c (GSM)";
    if (deviceModel == "iPhone5,4") return "iPhone 5c (GSM+CDMA)";
    if (deviceModel == "iPhone6,1") return "iPhone 5s (GSM)";
    if (deviceModel == "iPhone6,2") return "iPhone 5s (GSM+CDMA)";
    if (deviceModel == "iPhone7,1") return "iPhone 6 Plus";
    if (deviceModel == "iPhone7,2") return "iPhone 6";
    if (deviceModel == "iPhone8,1") return "iPhone 6s";
    if (deviceModel == "iPhone8,2") return "iPhone 6s Plus";
    if (deviceModel == "iPhone8,4") return "iPhone SE";
// 日行两款手机型号均为日本独占，可能使用索尼FeliCa支付方案而不是苹果支付
    if (deviceModel == "iPhone9,1") return "iPhone 7";
    if (deviceModel == "iPhone9,2") return "iPhone 7 Plus";
    if (deviceModel == "iPhone9,3") return "iPhone 7";
    if (deviceModel == "iPhone9,4") return "iPhone 7 Plus";
    if (deviceModel == "iPhone10,1") return "iPhone_8";
    if (deviceModel == "iPhone10,4") return "iPhone_8";
    if (deviceModel == "iPhone10,2") return "iPhone_8_Plus";
    if (deviceModel == "iPhone10,5") return "iPhone_8_Plus";
    if (deviceModel == "iPhone10,3") return "iPhone X";
    if (deviceModel == "iPhone10,6") return "iPhone X";
    if (deviceModel == "iPhone11,8") return "iPhone XR";
    if (deviceModel == "iPhone11,2") return "iPhone XS";
    if (deviceModel == "iPhone11,6") return "iPhone XS Max";
    if (deviceModel == "iPhone11,4") return "iPhone XS Max";
    if (deviceModel == "iPhone12,1") return "iPhone 11";
    if (deviceModel == "iPhone12,3") return "iPhone 11 Pro";
    if (deviceModel == "iPhone12,5") return "iPhone 11 Pro Max";
    if (deviceModel == "iPhone12,8") return "iPhone SE2";
    if (deviceModel == "iPhone13,1") return "iPhone 12 mini";
    if (deviceModel == "iPhone13,2") return "iPhone 12";
    if (deviceModel == "iPhone13,3") return "iPhone 12 Pro";
    if (deviceModel == "iPhone13,4") return "iPhone 12 Pro Max";
    if (deviceModel == "iPhone14,4") return "iPhone 13 mini";
    if (deviceModel == "iPhone14,5") return "iPhone 13";
    if (deviceModel == "iPhone14,2") return "iPhone 13 Pro";
    if (deviceModel == "iPhone14,3") return "iPhone 13 Pro Max";
    if (deviceModel == "iPod1,1") return "iPod Touch 1G";
    if (deviceModel == "iPod2,1") return "iPod Touch 2G";
    if (deviceModel == "iPod3,1") return "iPod Touch 3G";
    if (deviceModel == "iPod4,1") return "iPod Touch 4G";
    if (deviceModel == "iPod5,1") return "iPod Touch (5 Gen)";
    if (deviceModel == "iPad1,1") return "iPad";
    if (deviceModel == "iPad1,2") return "iPad 3G";
    if (deviceModel == "iPad2,1") return "iPad 2 (WiFi)";
    if (deviceModel == "iPad2,2") return "iPad 2";
    if (deviceModel == "iPad2,3") return "iPad 2 (CDMA)";
    if (deviceModel == "iPad2,4") return "iPad 2";
    if (deviceModel == "iPad2,5") return "iPad Mini (WiFi)";
    if (deviceModel == "iPad2,6") return "iPad Mini";
    if (deviceModel == "iPad2,7") return "iPad Mini (GSM+CDMA)";
    if (deviceModel == "iPad3,1") return "iPad 3 (WiFi)";
    if (deviceModel == "iPad3,2") return "iPad 3 (GSM+CDMA)";
    if (deviceModel == "iPad3,3") return "iPad 3";
    if (deviceModel == "iPad3,4") return "iPad 4 (WiFi)";
    if (deviceModel == "iPad3,5") return "iPad 4";
    if (deviceModel == "iPad3,6") return "iPad 4 (GSM+CDMA)";
    if (deviceModel == "iPad4,1") return "iPad Air (WiFi)";
    if (deviceModel == "iPad4,2") return "iPad Air (Cellular)";
    if (deviceModel == "iPad4,4") return "iPad Mini 2 (WiFi)";
    if (deviceModel == "iPad4,5") return "iPad Mini 2 (Cellular)";
    if (deviceModel == "iPad4,6") return "iPad Mini 2";
    if (deviceModel == "iPad4,7") return "iPad Mini 3";
    if (deviceModel == "iPad4,8") return "iPad Mini 3";
    if (deviceModel == "iPad4,9") return "iPad Mini 3";
    if (deviceModel == "iPad5,1") return "iPad Mini 4 (WiFi)";
    if (deviceModel == "iPad5,2") return "iPad Mini 4 (LTE)";
    if (deviceModel == "iPad5,3") return "iPad Air 2";
    if (deviceModel == "iPad5,4") return "iPad Air 2";
    if (deviceModel == "iPad6,3") return "iPad Pro 9.7";
    if (deviceModel == "iPad6,4") return "iPad Pro 9.7";
    if (deviceModel == "iPad6,7") return "iPad Pro 12.9";
    if (deviceModel == "iPad6,8") return "iPad Pro 12.9";
    if (deviceModel == "AppleTV2,1") return "Apple TV 2";
    if (deviceModel == "AppleTV3,1") return "Apple TV 3";
    if (deviceModel == "AppleTV3,2") return "Apple TV 3";
    if (deviceModel == "AppleTV5,3") return "Apple TV 4";
    if (deviceModel == "i386") return "Simulator";
    if (deviceModel == "x86_64") return "Simulator";
    return deviceModel;
  }
}
