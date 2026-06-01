import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/constant.dart';
import '../utils/SpUtil.dart';

/// 请求头拦截器 - 统一添加 Token
class HeaderInterceptor extends InterceptorsWrapper {
  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    options.connectTimeout = Duration(seconds: 15);
    options.receiveTimeout = Duration(seconds: 15);
    String accessToken = SpUtil.getString(Constant.KEY_TOKEN);
    options.headers['x-access-token'] = accessToken;

    if (accessToken.isNotEmpty) {
      options.headers[HttpHeaders.authorizationHeader] = accessToken;
    }
    super.onRequest(options, handler);
  }
}

/// 日志拦截器 - 统一打印完整请求地址、参数和返回值
class LoggingInterceptor extends Interceptor {
  /// 用于记录每个请求的开始时间（支持并发请求）
  final Map<RequestOptions, DateTime> _startTimeMap = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _startTimeMap[options] = DateTime.now();

    // 拼接完整请求地址（包含 query 参数）
    final String fullUrl = options.uri.toString();

    print('');
    print('╔══════════════════════════════════════════════════════════════');
    print('║ 请求开始');
    print('╟──────────────────────────────────────────────────────────────');
    print('║ 请求地址: $fullUrl');
    print('║ 请求方式: ${options.method}');
    print('║ 请求头: ${_formatJson(options.headers)}');
    print('║ ContentType: ${options.contentType}');

    // 打印请求参数
    if (options.queryParameters.isNotEmpty) {
      print('║ Query参数: ${_formatJson(options.queryParameters)}');
    }
    if (options.data != null) {
      if (options.data is FormData) {
        final FormData formData = options.data as FormData;
        print('║ Body参数(FormData): ${formData.fields.toString()}');
      } else if (options.data is Map) {
        print('║ Body参数: ${_formatJson(options.data)}');
      } else {
        print('║ Body参数: ${options.data.toString()}');
      }
    }
    print('╚══════════════════════════════════════════════════════════════');

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final DateTime startTime =
        _startTimeMap.remove(response.requestOptions) ?? DateTime.now();
    final int duration =
        DateTime.now().difference(startTime).inMilliseconds;
    final String fullUrl = response.requestOptions.uri.toString();

    print('');
    print('╔══════════════════════════════════════════════════════════════');
    print('║ 响应成功');
    print('╟──────────────────────────────────────────────────────────────');
    print('║ 请求地址: $fullUrl');
    print('║ 状态码: ${response.statusCode}');
    print('║ 耗时: $duration 毫秒');
    print('╟──────────────────────────────────────────────────────────────');
    print('║ 返回数据:');

    // 使用 log() 打印完整返回值，避免 print 字数限制
    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    try {
      final String prettyJson = encoder.convert(response.data);
      log(prettyJson);
    } catch (e) {
      print('║ ${response.data.toString()}');
    }
    print('╚══════════════════════════════════════════════════════════════');

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final DateTime startTime =
        _startTimeMap.remove(err.requestOptions) ?? DateTime.now();
    final int duration =
        DateTime.now().difference(startTime).inMilliseconds;
    final String fullUrl = err.requestOptions.uri.toString();

    print('');
    print('╔══════════════════════════════════════════════════════════════');
    print('║ 请求错误');
    print('╟──────────────────────────────────────────────────────────────');
    print('║ 请求地址: $fullUrl');
    print('║ 请求方式: ${err.requestOptions.method}');
    print('║ 耗时: $duration 毫秒');
    print('║ 错误类型: ${err.type}');
    print('║ 错误信息: ${err.message}');
    if (err.response != null) {
      print('║ 状态码: ${err.response?.statusCode}');
      print('║ 错误返回:');
      const JsonEncoder encoder = JsonEncoder.withIndent('  ');
      try {
        final String prettyJson = encoder.convert(err.response?.data);
        log(prettyJson);
      } catch (e) {
        print('║ ${err.response?.data.toString()}');
      }
    }
    print('╚══════════════════════════════════════════════════════════════');

    super.onError(err, handler);
  }

  /// 格式化 JSON 输出
  String _formatJson(dynamic data) {
    try {
      const JsonEncoder encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(data);
    } catch (e) {
      return data.toString();
    }
  }
}
