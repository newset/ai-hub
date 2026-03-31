import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import "../bridge/demo.dart";
import 'dart:convert';

class ChartTab extends StatefulWidget {
  const ChartTab({super.key});

  @override
  State<ChartTab> createState() => _ChartTabState();
}

class _ChartTabState extends State<ChartTab> {
  late final WebViewController _controller;
  String _latestMessage = '等待 Web 消息...';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'Bridge',
        onMessageReceived: (JavaScriptMessage message) {
          final parsed = _tryParse(message.message);
          setState(() {
            _latestMessage = parsed;
          });
        },
      )
      ..loadHtmlString(bridgeDemoHtml);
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
    final escaped = jsonEncode(symbol);
    await _controller.runJavaScript('window.appBridge.setSymbol($escaped);');
  }

  Future<void> _sendToastToWeb() async {
    const msg = '来自 Flutter 的消息';
    final escaped = jsonEncode(msg);
    await _controller.runJavaScript('window.appBridge.showToast($escaped);');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: const Color(0xFF101522),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _latestMessage,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF9BA5B7)),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: () => _sendSymbolToWeb('BTCUSDT'),
                child: const Text('切换 BTC'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _sendToastToWeb,
                child: const Text('发消息'),
              ),
            ],
          ),
        ),
        Expanded(
          child: WebViewWidget(
            controller: _controller,
          ),
        ),
      ],
    );
  }
}
