import 'dart:convert';
import 'package:ai_hub/api/settings_manager.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../api/http.dart';
import '../model/watchlist_item.dart';

class WatchlistTab extends StatefulWidget {
  const WatchlistTab({super.key});

  @override
  State<WatchlistTab> createState() => _WatchlistTabState();
}

class _WatchlistTabState extends State<WatchlistTab> {
  late Future<List<WatchlistItem>> _watchlistFuture;

  @override
  void initState() {
    super.initState();
    _watchlistFuture = getWatchlistItems();
  }

  Future<void> _refreshWatchlist() async {
    setState(() {
      _watchlistFuture = getWatchlistItems();
    });
    await _watchlistFuture;
  }

  // get watchlist items from API
  Future<List<WatchlistItem>> getWatchlistItems() async {
    final client = HttpClient();
    String? baseUrl = settingsManager.getSetting<String>(SettingKey.baseUrl.name);
    if (baseUrl == null) {
      throw Exception('baseUrl setting not found');
    }
    final response = await client.get('$baseUrl/api/udf/main_symbols');
    final List data = response.data["data"];
    return data.map((item) => WatchlistItem.fromJson(item)).toList();
  }

  @override
  Widget build(BuildContext context) {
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
              child: RefreshIndicator(
                onRefresh: _refreshWatchlist,
                child: FutureBuilder<List<WatchlistItem>>(
                  future: _watchlistFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CupertinoActivityIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [Center(child: Text('No data'))],
                      );
                    }
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => Container(
                        height: 0.5,
                        color: CupertinoColors.systemGrey
                            .resolveFrom(context)
                            .withOpacity(0.2),
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      itemBuilder: (_, index) {
                        final item = items[index];
                        return _WatchlistItem(
                          symbol: item.symbol,
                          name: item.name,
                          change: item.change,
                          price: item.price,
                          isRise: item.isRise,
                        );
                      },
                    );
                  },
                ),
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
    required this.name,
    required this.change,
    required this.price,
    required this.isRise,
  });

  final String symbol;
  final String name;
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
                name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                symbol,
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
