import 'dart:io';

import 'package:ai_hub/api/http.dart';
import 'package:ai_hub/api/settings_manager.dart';
import 'package:ai_hub/api/theme_manager.dart';
import 'package:ai_hub/screens/chart.dart';
import 'package:ai_hub/screens/discover.dart';
import 'package:ai_hub/screens/settings.dart';
import 'package:ai_hub/screens/watch_list.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register WebView platform for macOS/iOS
  if (Platform.isMacOS || Platform.isIOS) {
    WebViewPlatform.instance = WebKitWebViewPlatform();
  }

  await settingsManager.init();
  await httpClient.init();
  runApp(const AIHubApp());
}

class AIHubApp extends StatefulWidget {
  const AIHubApp({super.key});

  @override
  State<AIHubApp> createState() => _AIHubAppState();
}

class _AIHubAppState extends State<AIHubApp> {
  AppThemeMode _themeMode = AppThemeMode.system;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  void _loadThemeMode() async {
    final mode = await ThemeManager.loadThemeMode();
    setState(() {
      _themeMode = mode;
      _isReady = true;
    });
  }

  void _updateThemeMode(AppThemeMode mode) async {
    await ThemeManager.saveThemeMode(mode);
    setState(() {
      _themeMode = mode;
    });
  }

  Brightness _getEffectiveBrightness() {
    switch (_themeMode) {
      case AppThemeMode.light:
        return Brightness.light;
      case AppThemeMode.dark:
        return Brightness.dark;
      case AppThemeMode.system:
        return WidgetsBinding.instance.platformDispatcher.platformBrightness;
    }
  }

  CupertinoThemeData _getTheme() {
    final brightness = _getEffectiveBrightness();
    final isDark = brightness == Brightness.dark;

    return CupertinoThemeData(
      brightness: brightness,
      primaryColor: const Color(0xFF2C7CF6),
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF121722) : const Color(0xFFF2F5FA),
      barBackgroundColor:
          isDark ? const Color(0xFF1C1F26) : const Color(0xFFFFFFFF),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: CupertinoPageScaffold(
          child: Center(child: CupertinoActivityIndicator()),
        ),
      );
    }

    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Hub',
      theme: _getTheme(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _updateThemeMode,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;

  const HomeScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        backgroundColor:
            CupertinoTheme.of(context).barBackgroundColor.withOpacity(0.95),
        activeColor: CupertinoTheme.of(context).primaryColor,
        inactiveColor: CupertinoColors.systemGrey,
        height: 60,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.star),
            label: '自选',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.graph_square),
            label: '图表',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.compass),
            label: '发现',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            label: '我的',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return CupertinoTabView(
          builder: (context) {
            switch (index) {
              case 0:
                return const WatchlistTab();
              case 1:
                return const ChartTab();
              case 2:
                return const DiscoverTab();
              case 3:
                return ProfileTab(
                  themeMode: themeMode,
                  onThemeModeChanged: onThemeModeChanged,
                );
              default:
                return const WatchlistTab();
            }
          },
        );
      },
    );
  }
}
