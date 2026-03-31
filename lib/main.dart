import 'dart:io';

import 'package:ai_hub/api/http.dart';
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

class AIHubApp extends StatelessWidget {
  const AIHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Hub',
      theme: CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: Color(0xFF2C7CF6),
        scaffoldBackgroundColor: Color(0xFF121722),
        barBackgroundColor: Color(0xFF1C1F26),
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        backgroundColor: const Color(0xE6121722),
        activeColor: const Color(0xFF2C7CF6),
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
                return const ProfileTab();
              default:
                return const WatchlistTab();
            }
          },
        );
      },
    );
  }
}
