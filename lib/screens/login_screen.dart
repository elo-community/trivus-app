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
        
        // 기존 로그인 상태 확인
        await _checkExistingLogin();
    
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

  Future<void> _checkExistingLogin() async {
    try {
      // Wepin에서 현재 로그인된 사용자 정보 가져오기
      var existingUser = await _wepinLogin!.getCurrentWepinUser();
      
      if (existingUser != null) {
        // 기존 로그인이 있으면 동일한 모달 표시
        _showWepinUserInfo(existingUser);
      }
    } catch (e) {
      // 로그인되어 있지 않음 - 아무것도 하지 않음
      print('기존 로그인 없음: $e');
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
    final walletId = wepinUser.walletId;

    print('wepinUser: $wepinUser');
    print('wepinUser walletId: $walletId');

    
    String message = '📋 사용자 정보\n'
        '${userInfo.toString()}\n\n'
        '💼 지갑 ID\n'
        '${walletId ?? "없음"}\n\n'
        '🔐 로그인 상태\n'
        '${userStatus.toString()}\n\n'
        '🎫 토큰 정보\n'
        '${token.toString()}';

  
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

  // 임시 accessToken 생성 함수
  String _generateTempAccessToken() {
    // 실제로는 백엔드에서 받아올 토큰
    // 임시로 JWT 형태의 더미 토큰 생성
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    // final dummyToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IlRyaXZ1cyBVc2VyIiwiaWF0IjokdGltZXN0YW1wfQ.dummy_signature_$timestamp';
    final dummyToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VybmFtZSI6ImEwMTA5MjgxMzAwN0BnbWFpbC5jb20iLCJzdWIiOjMsIndhbGxldEFkZHJlc3MiOiIweGM3QTAxRTYxRTY2NEQ4YjQwOTVEMmQ0ZTc0ZDI0QzY1OTk0Y0VlN0YiLCJpYXQiOjE3NTcyMjcyNTEsImV4cCI6MTc1NzMxMzY1MX0.QyKRsfHKWfLgtk9pR41GS7p20Nu_fiJKkIwdl4sFQVM';
    print('Generated temp token: $dummyToken');
    return dummyToken;
  }

  void _navigateToWebView() {
    setState(() {
      _isLoading = false;
    });
    
    // 임시 accessToken 생성
    final accessToken = _generateTempAccessToken();
    
    // 로그인 성공 메시지
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('구글 로그인 성공!'),
        backgroundColor: Colors.green,
      ),
    );
    
    // WebView 화면으로 이동 (토큰과 함께)
    Navigator.pushReplacementNamed(
      context, 
      '/webview',
      arguments: {
        'userEmail': 'a01092813007@gmail.com',
        'userName': '구단주',
        'accessToken': accessToken,
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            children: [
              // 상단 여백
              const Spacer(flex: 2),
              
              // 로고 영역
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A90A4),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.home,
                          size: 40,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // 앱 제목
              const Text(
                'Trivus',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                  letterSpacing: -0.5,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 부제목
              const Text(
                '기록은 온라인에\n경험은 오프라인에\n가치는 모두에게',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              // 중간 여백
              const Spacer(flex: 3),
              
              // 초기화 상태 표시 (작게)
              if (!_isInitialized || _isLoading)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _isInitialized ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isInitialized ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    _isInitialized ? 'Wepin 초기화 완료' : 'Wepin 초기화 중...',
                    style: TextStyle(
                      color: _isInitialized ? Colors.green[700] : Colors.orange[700],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              
              // 구글 로그인 버튼
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: (_isLoading || !_isInitialized) ? null : _loginWithGoogle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D3748),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    disabledBackgroundColor: const Color(0xFF9CA3AF),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.g_mobiledata,
                                color: Color(0xFF2D3748),
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _isLoading 
                                  ? '로그인 중...' 
                                  : !_isInitialized 
                                      ? '초기화 중...' 
                                      : '구글 계정으로 시작하기',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              
              // 하단 여백
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}