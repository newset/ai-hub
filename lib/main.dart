import 'dart:io';

import 'package:ai_hub/api/http.dart';
import 'package:ai_hub/api/theme_manager.dart';
import 'package:ai_hub/screens/chart.dart';
import 'package:ai_hub/screens/discover.dart';
import 'package:ai_hub/screens/settings.dart';
import 'package:ai_hub/screens/watch_list.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化 InAppWebView
  if (Platform.isMacOS || Platform.isIOS || Platform.isAndroid) {
    // await InAppWebViewController.setWebContentsDebuggingEnabled(true);
  }
  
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

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return const CupertinoApp(
        debugShowCheckedModeBanner: false,
        home: CupertinoPageScaffold(
          child: Center(child: CupertinoActivityIndicator()),
        ),
      );
    }

    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Hub',
      theme: const CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: Color(0xFF2C7CF6),
        scaffoldBackgroundColor: Color(0xFFF2F5FA),
        barBackgroundColor: Color(0xFFFFFFFF),
      ),
      darkTheme: const CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: Color(0xFF2C7CF6),
        scaffoldBackgroundColor: Color(0xFF121722),
        barBackgroundColor: Color(0xFF1C1F26),
      ),
      themeMode: _themeMode.toThemeMode(),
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
        backgroundColor: CupertinoTheme.of(context).barBackgroundColor.withOpacity(0.95),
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
