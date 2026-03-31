import 'package:flutter/cupertino.dart';

class WatchlistTab extends StatelessWidget {
  const WatchlistTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('BTCUSDT', '+2.13%', '68421.52'),
      ('ETHUSDT', '+1.02%', '3528.19'),
      ('AAPL', '-0.63%', '189.31'),
      ('TSLA', '+1.88%', '212.74'),
    ];

    final theme = CupertinoTheme.of(context);
    return CupertinoPageScaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                '市场自选',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => Container(
                  height: 0.5,
                  color: CupertinoColors.systemGrey.resolveFrom(context).withOpacity(0.2),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                itemBuilder: (_, index) {
                  final item = items[index];
                  final isRise = item.$2.startsWith('+');
                  return _WatchlistItem(
                    symbol: item.$1,
                    change: item.$2,
                    price: item.$3,
                    isRise: isRise,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchlistItem extends StatelessWidget {
  const _WatchlistItem({
    required this.symbol,
    required this.change,
    required this.price,
    required this.isRise,
  });

  final String symbol;
  final String change;
  final String price;
  final bool isRise;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                symbol,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '24h',
                style: TextStyle(
                  fontSize: 13,
                  color: CupertinoColors.systemGrey.resolveFrom(context),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                change,
                style: TextStyle(
                  fontSize: 15,
                  color: isRise
                      ? const Color(0xFF34C759)
                      : const Color(0xFFFF3B30),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
