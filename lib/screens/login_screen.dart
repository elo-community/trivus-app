import 'package:flutter/material.dart';
import 'package:wepin_flutter_login_lib/wepin_flutter_login_lib.dart';
import 'package:wepin_flutter_login_lib/type/wepin_flutter_login_lib_type.dart';
import 'package:wepin_flutter_widget_sdk/wepin_flutter_widget_sdk.dart';
import 'package:wepin_flutter_pin_pad/wepin_flutter_pin_pad.dart';
import 'package:wepin_flutter_pin_pad/wepin_flutter_pin_pad_types.dart';
import 'dart:io';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  bool _isInitialized = false;
  WepinLogin? _wepinLogin;
  WepinWidgetSDK? _wepinSDK;
  WepinPinPad? _wepinPinPad;

  @override
  void initState() {
    super.initState();
    _initializeWepin();
  }

  // 플랫폼별 앱 키 반환
  String _getWepinAppKey() {
    if (Platform.isAndroid) {
      return 'ak_live_nyLcIlDwtwbhw16y0Qvo9lKuuF2DkuFqnRQX1tj34MR'; // Android 앱 키
    } else if (Platform.isIOS) {
      return 'ak_live_UDRrdmM1Q9lI7guBf72C9GKFIeluE3vhp0il1mYK6Cp'; // iOS 앱 키
    }
    return 'ak_live_nyLcIlDwtwbhw16y0Qvo9lKuuF2DkuFqnRQX1tj34MR'; // 기본값
  }

  // Wepin App ID (공통)
  String _getWepinAppId() {
    return '3f2b52c0c69e1c63ad720046a6977c0b'; // Wepin App ID
  }

  Future<void> _initializeWepin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      
      // WepinLogin 인스턴스 생성 및 초기화
      _wepinLogin = WepinLogin(
        wepinAppKey: _getWepinAppKey(),
        wepinAppId: _getWepinAppId(),
      );
      
      await _wepinLogin!.init();
      
      // WepinWidgetSDK 인스턴스 생성 및 초기화 (지갑 위젯용)
      _wepinSDK = WepinWidgetSDK(
        wepinAppKey: _getWepinAppKey(),
        wepinAppId: _getWepinAppId(),
      );
      
      await _wepinSDK!.init();
      
      // WepinPinPad 인스턴스 생성 및 초기화 (핀 패드용)
      _wepinPinPad = WepinPinPad(
        wepinAppKey: _getWepinAppKey(),
        wepinAppId: _getWepinAppId(),
      );
      
      await _wepinPinPad!.init('ko');
      
      // 초기화 완료 확인
      if (_wepinLogin!.isInitialized() && _wepinSDK!.isInitialized() && _wepinPinPad!.isInitialized()) {
        setState(() {
          _isInitialized = true;
        });
        
    
      } else {
        _showErrorDialog('Wepin 초기화에 실패했습니다.');
      }
    } catch (e) {
      _showErrorDialog('Wepin 초기화 중 오류 발생: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }



  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('오류'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✅ 로그인 성공'),
        content: SingleChildScrollView(
          child: Text(
            message,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToWebView();
            },
            child: const Text('WebView로 이동'),
          ),
        ],
      ),
    );
  }

  Future<void> _loginWithGoogle() async {
    if (!_isInitialized) {
      _showErrorDialog('Wepin이 초기화되지 않았습니다.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 구글 OAuth 클라이언트 ID - 실제 유효한 클라이언트 ID 필요
      // 이 ID는 Google Cloud Console에서 생성된 실제 OAuth 2.0 클라이언트 ID여야 함
      const String googleClientId = '1012292393537-92u09cq86qffqkkmreukt46m3e00ova7.apps.googleusercontent.com';
      
      final wepinUser = await _wepinLogin!.loginWepinWithOauthProvider(
        provider: 'google',
        clientId: googleClientId,
      );
      
      if (wepinUser != null && wepinUser.status == 'success') {
        _showWepinUserInfo(wepinUser);
      } else {
        setState(() {
          _isLoading = false;
        });
        _showErrorDialog('구글 로그인에 실패했습니다.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('구글 로그인 오류: $e');
      _showErrorDialog('구글 로그인 중 오류 발생: $e');
    }
  }

  void _showWepinUserInfo(dynamic wepinUser) {
    setState(() {
      _isLoading = false;
    });
    
    final userInfo = wepinUser.userInfo;
    final userStatus = wepinUser.userStatus;
    final token = wepinUser.token;
    
    String message = '📋 사용자 정보\n'
        '${userInfo.toString()}\n\n'
        '🔐 로그인 상태\n'
        '${userStatus.toString()}\n\n'
        '🎫 토큰 정보\n'
        '${token.toString()}';
    
    print('token: $token');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✅ Wepin 로그인 성공'),
        content: SingleChildScrollView(
          child: Text(
            message,
            style: const TextStyle(fontSize: 11),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _openWepinWallet();
            },
            child: const Text('지갑 열기'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _generateAuthPINBlock();
            },
            child: const Text('PIN 인증'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToWebView();
            },
            child: const Text('WebView로 이동'),
          ),
        ],
      ),
    );
  }

  Future<void> _openWepinWallet() async {
    try {
      // Wepin 지갑 위젯 열기
      await _wepinSDK!.openWidget(context);
      
      print('Wepin 지갑이 열렸습니다');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wepin 지갑이 열렸습니다!'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      print('지갑 열기 오류: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('지갑 열기 실패: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _generateAuthPINBlock() async {
    try {
      // 사용자 인증용 PIN Block 생성 (1개)
      final result = await _wepinPinPad!.generateAuthPINBlock(context, 1);
      
      print('PIN Block 생성 성공: $result');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN Block이 생성되었습니다!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('PIN Block 생성 오류: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PIN Block 생성 실패: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToWebView() {
    setState(() {
      _isLoading = false;
    });
    
    // 로그인 성공 메시지
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('구글 로그인 성공!'),
        backgroundColor: Colors.green,
      ),
    );
    
    // WebView 화면으로 이동
    Navigator.pushReplacementNamed(
      context, 
      '/webview',
      arguments: {
        'userEmail': 'user@example.com',
        'userName': 'Google User',
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue, Colors.blueAccent],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 로고 영역
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet,
                      size: 60,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 40),
                  
                  // 앱 제목
                  const Text(
                    'Trivus',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '블록체인 지갑으로 간편하게 로그인하세요',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  // 초기화 상태 표시
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _isInitialized ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isInitialized ? 'Wepin 초기화 완료' : 'Wepin 초기화 중...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // 구글 로그인 버튼
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: (_isLoading || !_isInitialized) ? null : _loginWithGoogle,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.login, color: Colors.white),
                      label: Text(
                        _isLoading 
                            ? '로그인 중...' 
                            : !_isInitialized 
                                ? '초기화 중...' 
                                : 'Google로 로그인',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}