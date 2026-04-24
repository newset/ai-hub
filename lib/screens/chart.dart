import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:shared_preferences/shared_preferences.dart';
import "../bridge/demo.dart";
import 'dart:convert';

class ChartTab extends StatefulWidget {
  const ChartTab({super.key});

  @override
  State<ChartTab> createState() => _ChartTabState();
}

class _ChartTabState extends State<ChartTab> {
  WebViewController? _controller;
  String _latestMessage = '等待 Web 消息...';

  // webview_flutter supports iOS, Android, and macOS
  bool get _isWebViewSupported {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid || Platform.isMacOS;
  }

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    try {
      // Load baseUrl from settings
      final prefs = await SharedPreferences.getInstance();
      final baseUrl =
          prefs.getString('http_base_url') ?? 'http://172.20.245.182';

      // Platform-specific initialization
      late final PlatformWebViewControllerCreationParams params;

      if (WebViewPlatform.instance is WebKitWebViewPlatform) {
        // iOS and macOS use WKWebView
        params = WebKitWebViewControllerCreationParams(
          allowsInlineMediaPlayback: true,
          mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
        );
      } else if (WebViewPlatform.instance is AndroidWebViewPlatform) {
        // Android
        params = const PlatformWebViewControllerCreationParams();
      } else {
        params = const PlatformWebViewControllerCreationParams();
      }

      _controller = WebViewController.fromPlatformCreationParams(params)
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (int progress) {
              // Update loading progress if needed
            },
            onPageStarted: (String url) {
              // setState(() {
              //   _isLoading = true;
              // });
            },
            onPageFinished: (String url) {
              // setState(() {
              //   _isLoading = false;
              // });
            },
            onWebResourceError: (WebResourceError error) {
              debugPrint('WebView error: ${error.description}');
            },
          ),
        )
        ..addJavaScriptChannel(
          'Bridge',
          onMessageReceived: (JavaScriptMessage message) {
            final parsed = _tryParse(message.message);
            setState(() {
              _latestMessage = parsed;
            });
          },
        );
      // ..loadHtmlString(bridgeDemoHtml);
      final url = baseUrl;
      await _controller!.loadRequest(Uri.parse(url));

      // Enable debugging on Android
      if (_controller!.platform is AndroidWebViewController) {
        AndroidWebViewController.enableDebugging(true);
      }

      debugPrint('WebView controller initialized successfully');
      setState(() {});
    } catch (e, stackTrace) {
      debugPrint('WebView initialization error: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  String _tryParse(String raw) {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final type = map['type'] ?? 'unknown';
      final payload = map['payload'] ?? {};
      return '[$type] $payload';
    } catch (_) {
      return raw;
    }
  }

  Future<void> _sendSymbolToWeb(String symbol) async {
    if (_controller == null) return;
    final escaped = jsonEncode(symbol);
    await _controller!.runJavaScript('window.appBridge.setSymbol($escaped);');
  }

  Future<void> _sendToastToWeb() async {
    if (_controller == null) return;
    const msg = '来自 Flutter 的消息';
    final escaped = jsonEncode(msg);
    await _controller!.runJavaScript('window.appBridge.showToast($escaped);');
  }

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    return CupertinoPageScaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              color: theme.barBackgroundColor,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _latestMessage,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: CupertinoColors.systemGrey.resolveFrom(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: CupertinoTheme.of(context)
                        .barBackgroundColor
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    onPressed: _controller != null
                        ? () => _sendSymbolToWeb('BTCUSDT')
                        : null,
                    child: Text(
                      '切换 BTC',
                      style: TextStyle(
                        fontSize: 14,
                        color: CupertinoTheme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: CupertinoTheme.of(context).barBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    onPressed: _controller != null ? _sendToastToWeb : null,
                    child: Text(
                      '发消息',
                      style: TextStyle(
                        fontSize: 14,
                        color: CupertinoTheme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildWebView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebView() {
    if (!_isWebViewSupported) {
      return _buildUnsupportedPlaceholder();
    }

    if (_controller == null) {
      return const Center(
        child: CupertinoActivityIndicator(
          radius: 14,
        ),
      );
    }

    return Stack(
      children: [
        WebViewWidget(controller: _controller!),
      ],
    );
  }

  Widget _buildUnsupportedPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.globe,
            size: 64,
            color: CupertinoColors.systemGrey.resolveFrom(context),
          ),
          const SizedBox(height: 16),
          Text(
            'WebView 暂不支持当前平台',
            style: TextStyle(
              fontSize: 18,
              color: CupertinoColors.systemGrey.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '请在 iOS、Android 或 macOS 上运行',
            style: TextStyle(
              fontSize: 14,
              color: CupertinoColors.systemGrey2.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed: () {
              setState(() {
                _latestMessage = '演示模式 - 模拟消息接收';
              });
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.play_circle),
                SizedBox(width: 8),
                Text('演示模式'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
