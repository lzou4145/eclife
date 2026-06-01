import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    // 可选：指定需要的权限范围
    scopes: [
      'email',
      'profile',
    ],
     serverClientId: "905322421777-r7pcuk5foeg440e9ik42ranek04obrat.apps.googleusercontent.com", //"905322421777-28s7d3gpcfkrr3a9a02u545jfau5vt6a.apps.googleusercontent.com",
  );

  /// 获取当前登录用户
  static GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;

  /// 检查是否已登录
  static Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// 执行登录
  static Future<GoogleSignInAccount?> signIn() async {
    try {
      // 自动处理移动端的 OAuth 流程
      final user = await _googleSignIn.signIn();
      if (user != null) {
        debugPrint('登录成功: ${user.displayName} (${user.email})');
        return user;
      }
    } catch (error) {
      debugPrint('登录失败: $error');
    }
    return null;
  }

  /// 静默登录（如果之前登录过）
  static Future<GoogleSignInAccount?> signInSilently() async {
    try {
      return await _googleSignIn.signInSilently();
    } catch (error) {
      debugPrint('静默登录失败: $error');
      return null;
    }
  }

  /// 获取认证信息（包含 idToken 和 accessToken）
  static Future<GoogleSignInAuthentication?> getAuthentication() async {
    final user = _googleSignIn.currentUser;
    if (user == null) return null;
    
    try {
      return await user.authentication;
    } catch (error) {
      debugPrint('获取认证信息失败: $error');
      return null;
    }
  }

  /// 获取 ID Token（用于后端验证）
  static Future<String?> getIdToken() async {
    final auth = await getAuthentication();
    return auth?.idToken;
  }

  /// 获取 Access Token（用于调用 Google API）
  static Future<String?> getAccessToken() async {
    final auth = await getAuthentication();
    return auth?.accessToken;
  }

  /// 登出
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      debugPrint('登出成功');
    } catch (error) {
      debugPrint('登出失败: $error');
    }
  }

  /// 断开连接（撤销授权）
  static Future<void> disconnect() async {
    try {
      await _googleSignIn.disconnect();
      debugPrint('已断开连接并撤销授权');
    } catch (error) {
      debugPrint('断开连接失败: $error');
    }
  }
}