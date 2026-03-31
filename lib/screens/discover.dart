import 'package:ai_hub/ui/card_title.dart';
import 'package:flutter/cupertino.dart';

class DiscoverTab extends StatelessWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoTheme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            SizedBox(height: 16),
            const Text(
              '发现',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const CardTitle(
              title: '精选策略',
              subtitle: '结合趋势和成交量的交易信号',
            ),
            const SizedBox(height: 12),
            const CardTitle(
              title: '热门作者',
              subtitle: '关注顶级分析师的图表观点',
            ),
            const SizedBox(height: 12),
            const CardTitle(
              title: '宏观日历',
              subtitle: '追踪本周关键经济事件',
            ),
          ],
        ),
      ),
    );
  }
}
