


import 'package:ai_hub/ui/card_title.dart';
import 'package:flutter/material.dart';

class DiscoverTab extends StatelessWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        CardTitle(
          title: '精选策略',
          subtitle: '结合趋势和成交量的交易信号',
        ),
        SizedBox(height: 12),
        CardTitle(
          title: '热门作者',
          subtitle: '关注顶级分析师的图表观点',
        ),
        SizedBox(height: 12),
        CardTitle(
          title: '宏观日历',
          subtitle: '追踪本周关键经济事件',
        ),
      ],
    );
  }
}
