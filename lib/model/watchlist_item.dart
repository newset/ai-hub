class WatchlistItem {
  final String symbol;
  final String change;
  final String price;
  final String name;

  WatchlistItem({
    required this.symbol,
    required this.change,
    required this.price,
    required this.name,
  });

  factory WatchlistItem.fromJson(Map<String, dynamic> json) {
    return WatchlistItem(
      symbol: json['symbol']?.toString() ?? '',
      change: json['change']?.toString() ?? '',
      price: json['pre_close']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'change': change,
      'price': price,
      'name': name,
    };
  }

  bool get isRise => change.startsWith('+');
}
