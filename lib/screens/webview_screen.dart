import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'login_screen.dart';

class WebViewScreen extends StatefulWidget {
  final String userEmail;
  final String userName;
  final String? accessToken;

  const WebViewScreen({
    super.key,
    required this.userEmail,
    required this.userName,
    this.accessToken,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String _currentUrl = 'https://app.trivus.net/auth/login-bridge';

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // 로딩 진행률 업데이트
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
              _currentUrl = url;
            });
            
            // 페이지 로딩 완료 후 accessToken을 웹으로 전달
            _sendTokenToWeb();
          },
          onWebResourceError: (WebResourceError error) {
            // 에러 처리
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('페이지 로딩 중 오류가 발생했습니다: ${error.description}'),
                backgroundColor: Colors.red,
              ),
            );
          },
          onNavigationRequest: (NavigationRequest request) {
            // 외부 링크는 기본 브라우저에서 열기
            if (request.url.startsWith('http') && 
                !request.url.contains('trivus.net') && 
                !request.url.contains('google.com') && 
                !request.url.contains('youtube.com') &&
                !request.url.contains('github.com')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(_currentUrl));
  }

  // accessToken을 웹으로 전달하는 함수
  void _sendTokenToWeb() {
    // 디버깅용 alert 추가
    // showDialog(
    //   context: context,
    //   builder: (context) => AlertDialog(
    //     title: const Text('토큰 상태 확인'),
    //     content: Text('accessToken: ${widget.accessToken ?? "NULL"}'),
    //     actions: [
    //       TextButton(
    //         onPressed: () => Navigator.of(context).pop(),
    //         child: const Text('확인'),
    //       ),
    //     ],
    //   ),
    // );
    
    if (widget.accessToken != null) {
      final jsCode = '''
        window.postMessage({
          type: 'AUTH_TOKEN',
          token: '${widget.accessToken}',
          userEmail: '${widget.userEmail}',
          userName: '${widget.userName}'
        }, '*');
      ''';
      
      _controller.runJavaScript(jsCode);
      
      // 앱 네이티브 alert로 토큰 표시
      // Future.delayed(const Duration(milliseconds: 500), () {
      //   showDialog(
      //     context: context,
      //     builder: (context) => AlertDialog(
      //       title: const Text('토큰 전달 완료'),
      //       content: Text('Token sent to web:\n${widget.accessToken}'),
      //       actions: [
      //         TextButton(
      //           onPressed: () => Navigator.of(context).pop(),
      //           child: const Text('확인'),
      //         ),
      //       ],
      //     ),
      //   );
      // });
    }
  }

  void _goBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    }
  }

  void _goForward() async {
    if (await _controller.canGoForward()) {
      await _controller.goForward();
    }
  }

  void _reload() {
    _controller.reload();
  }

  void _goHome() {
    _controller.loadRequest(Uri.parse('https://app.trivus.net/auth/login-bridge'));
  }

  void _logout() {
    // 로그아웃 후 로그인 화면으로 돌아가기
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}
