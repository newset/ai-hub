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
            Text(
              '发现',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            CardTitle(
              title: '精选策略',
              subtitle: '结合趋势和成交量的交易信号',
            ),
          ],
        ),
      ),
    );
  }
}
