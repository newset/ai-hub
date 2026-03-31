
import 'package:flutter/material.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            '市场自选',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: Color(0x1FFFFFFF)),
            itemBuilder: (_, index) {
              final item = items[index];
              final isRise = item.$2.startsWith('+');
              return ListTile(
                title: Text(item.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('24h'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(item.$3,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      item.$2,
                      style: TextStyle(
                        color: isRise
                            ? const Color(0xFF2BD47D)
                            : const Color(0xFFFF5D5D),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
