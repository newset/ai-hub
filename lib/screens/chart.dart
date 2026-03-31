import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import "../bridge/demo.dart";
import 'dart:convert';

// macOS 自定义 InAppBrowser
class MyInAppBrowser extends InAppBrowser {
  final Function(InAppWebViewController) onBrowserReady;
  final Function(String) onMessageReceived;

  MyInAppBrowser({
    required this.onBrowserReady,
    required this.onMessageReceived,
  });

  @override
  void onBrowserCreated() {
    onBrowserReady(webViewController!);
  }

  @override
  void onLoadStop(url) {
    // 页面加载完成
  }
}

class ChartTab extends StatefulWidget {
  const ChartTab({super.key});

  @override
  State<ChartTab> createState() => _ChartTabState();
}

class _ChartTabState extends State<ChartTab> {
  InAppWebViewController? _controller;
  String _latestMessage = '等待 Web 消息...';
  bool _isLoading = true;
  MyInAppBrowser? _inAppBrowser;

  // iOS 和 Android 支持 InAppWebView Widget
  bool get _isInAppWebViewSupported {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid;
  }

  // macOS 支持 InAppBrowser
  bool get _isInAppBrowserSupported {
    if (kIsWeb) return false;
    return Platform.isMacOS;
  }

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    if (Platform.isMacOS) {
      // await InAppWebViewController.setWebContentsDebuggingEnabled(true);
    }
  }

  void _onWebViewCreated(InAppWebViewController controller) {
    _controller = controller;
    
    controller.addJavaScriptHandler(
      handlerName: 'Bridge',
      callback: (args) {
        final message = args.first.toString();
        final parsed = _tryParse(message);
        setState(() {
          _latestMessage = parsed;
        });
      },
    );

    controller.loadData(data: bridgeDemoHtml);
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
    await _controller!.evaluateJavascript(
      source: 'window.appBridge.setSymbol($escaped);',
    );
  }

  Future<void> _sendToastToWeb() async {
    if (_controller == null) return;
    const msg = '来自 Flutter 的消息';
    final escaped = jsonEncode(msg);
    await _controller!.evaluateJavascript(
      source: 'window.appBridge.showToast($escaped);',
    );
  }

  // macOS: 打开 InAppBrowser
  Future<void> _openInAppBrowser() async {
    _inAppBrowser = MyInAppBrowser(
      onBrowserReady: (controller) {
        _controller = controller;
        controller.addJavaScriptHandler(
          handlerName: 'Bridge',
          callback: (args) {
            final message = args.first.toString();
            final parsed = _tryParse(message);
            setState(() {
              _latestMessage = parsed;
            });
          },
        );
      },
      onMessageReceived: (message) {
        setState(() {
          _latestMessage = message;
        });
      },
    );

    final topBarColor = CupertinoTheme.of(context).barBackgroundColor;
    await _inAppBrowser!.openData(
      data: bridgeDemoHtml,
      settings: InAppBrowserClassSettings(
        browserSettings: InAppBrowserSettings(
          toolbarTopBackgroundColor: topBarColor,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _inAppBrowser?.close();
    super.dispose();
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: const Color(0xFF2C7CF6).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    onPressed: _controller != null
                        ? () => _sendSymbolToWeb('BTCUSDT')
                        : null,
                    child: const Text(
                      '切换 BTC',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: const Color(0xFF2C7CF6),
                    borderRadius: BorderRadius.circular(8),
                    onPressed: _controller != null ? _sendToastToWeb : null,
                    child: const Text(
                      '发消息',
                      style: TextStyle(fontSize: 14),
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
    // iOS/Android: 使用 InAppWebView Widget
    if (_isInAppWebViewSupported) {
      return Stack(
        children: [
          InAppWebView(
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
            ),
            onWebViewCreated: _onWebViewCreated,
            onLoadStop: (controller, url) {
              setState(() {
                _isLoading = false;
              });
            },
            onReceivedError: (controller, request, error) {
              debugPrint('WebView error: $error');
            },
          ),
          if (_isLoading)
            const Center(
              child: CupertinoActivityIndicator(
                radius: 14,
              ),
            ),
        ],
      );
    }

    // macOS: 显示打开浏览器按钮
    if (_isInAppBrowserSupported) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.graph_square,
              size: 64,
              color: CupertinoColors.systemGrey.resolveFrom(context),
            ),
            const SizedBox(height: 16),
            Text(
              '图表视图',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: CupertinoColors.systemGrey.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '点击下方按钮打开图表浏览器',
              style: TextStyle(
                fontSize: 14,
                color: CupertinoColors.systemGrey2.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 24),
            CupertinoButton.filled(
              onPressed: _openInAppBrowser,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.graph_circle),
                  SizedBox(width: 8),
                  Text('打开图表'),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 不支持的平台
    return _buildUnsupportedPlaceholder();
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
