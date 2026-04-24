import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../api/http.dart';

class WatchlistTab extends StatefulWidget {
  const WatchlistTab({super.key});

  @override
  State<WatchlistTab> createState() => _WatchlistTabState();
}

class _WatchlistTabState extends State<WatchlistTab> {
  static const String _tempApiBase = 'http://localhost:3000';

  late Future<_DashboardData> _dashboardFuture;
  int _selectedGroupIndex = 0;
  final Set<String> _expandedSymbols = <String>{};

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Future<void> _refresh() async {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
    await _dashboardFuture;
  }

  Future<_DashboardData> _loadDashboard() async {
    final client = HttpClient();
    final responses = await Future.wait([
      client.get('$_tempApiBase/api/udf/main_quotes'),
      client.get('$_tempApiBase/api/ai/signal/list'),
      client.get(
        '$_tempApiBase/api/watchlist/settings',
        queryParameters: const {
          'client_id': 'tradingman_desktop',
          'user_id': 'public_user',
        },
      ),
    ]);

    final quotes = _parseQuotes(_extractList(responses[0].data));
    final signals = _parseSignals(_extractList(responses[1].data));
    final groups = _parseGroups(responses[2].data);
    final indexedSignals = _buildSignalIndex(signals);

    return _DashboardData(
      quotes: quotes,
      signals: signals,
      groups: groups,
      signalIndex: indexedSignals,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CupertinoTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return CupertinoPageScaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: FutureBuilder<_DashboardData>(
            future: _dashboardFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CupertinoActivityIndicator());
              }

              if (snapshot.hasError) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 160),
                    Center(
                      child: Text(
                        '加载失败：${snapshot.error}',
                        style: TextStyle(
                          color: CupertinoColors.systemGrey.resolveFrom(context),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final data = snapshot.data ?? const _DashboardData.empty();
              final groups =
                  data.groups.isEmpty ? const [_WatchlistGroup(name: '全部')] : data.groups;
              if (_selectedGroupIndex >= groups.length) {
                _selectedGroupIndex = 0;
              }
              final selectedGroup = groups[_selectedGroupIndex];
              final filteredQuotes = _filterByGroup(data.quotes, selectedGroup);
              final contractsWithSignal = filteredQuotes
                  .where((quote) => _signalsForQuote(quote, data.signalIndex).isNotEmpty)
                  .length;

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                children: [
                  _buildHeader(
                    context: context,
                    quoteCount: filteredQuotes.length,
                    contractsWithSignal: contractsWithSignal,
                    signalCount: data.signals.length,
                    isDark: isDark,
                    quotes: filteredQuotes,
                  ),
                  const SizedBox(height: 12),
                  _buildGroupCard(
                    context: context,
                    groups: groups,
                    selectedGroup: selectedGroup,
                    filteredQuotes: filteredQuotes,
                    signalIndex: data.signalIndex,
                    isDark: isDark,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({
    required BuildContext context,
    required int quoteCount,
    required int contractsWithSignal,
    required int signalCount,
    required bool isDark,
    required List<_QuoteItem> quotes,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 430;
        return Container(
          padding: EdgeInsets.all(isSmallScreen ? 14 : 16),
          decoration: BoxDecoration(
            color: CupertinoTheme.of(context).barBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: CupertinoColors.systemGrey5.resolveFrom(context),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '合约看板',
                style: TextStyle(
                  fontSize: isSmallScreen ? 18 : 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '支持一键主力映射、AI 信号分析与历史信号查看',
                style: TextStyle(
                  color: CupertinoColors.systemGrey.resolveFrom(context),
                  fontSize: isSmallScreen ? 14 : 16,
                ),
              ),
              const SizedBox(height: 12),
              CupertinoButton(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 14 : 16,
                  vertical: isSmallScreen ? 8 : 10,
                ),
                borderRadius: BorderRadius.circular(12),
                color: CupertinoColors.systemGrey6.resolveFrom(context),
                onPressed: () => _showTopVolatilityDialog(context, quotes),
                child: Text(
                  '查看波动较大品种',
                  style: TextStyle(
                    color: const Color(0xFF344255),
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _metricCard(
                      context: context,
                      label: '当前合约',
                      value: '$quoteCount',
                      isDark: isDark,
                      compact: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _metricCard(
                      context: context,
                      label: '已含AI信号',
                      value: '$contractsWithSignal',
                      isDark: isDark,
                      compact: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _metricCard(
                      context: context,
                      label: '信号总数',
                      value: '$signalCount',
                      isDark: isDark,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metricCard({
    required BuildContext context,
    required String label,
    required String value,
    required bool isDark,
    bool compact = false,
  }) {
    return Container(
      width: compact ? null : 130,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? CupertinoColors.systemGrey6.darkColor
            : CupertinoColors.systemGrey6,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CupertinoColors.systemGrey4.resolveFrom(context)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 12 : 13,
              color: CupertinoColors.systemGrey.resolveFrom(context),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: compact ? 18 : 30,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupCard({
    required BuildContext context,
    required List<_WatchlistGroup> groups,
    required _WatchlistGroup selectedGroup,
    required List<_QuoteItem> filteredQuotes,
    required Map<String, List<_SignalItem>> signalIndex,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoTheme.of(context).barBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CupertinoColors.systemGrey5.resolveFrom(context)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(groups.length, (index) {
                        final isActive = index == _selectedGroupIndex;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            minSize: 32,
                            borderRadius: BorderRadius.circular(20),
                            color: isActive
                                ? const Color(0xFF0E1830)
                                : CupertinoColors.systemGrey6.resolveFrom(context),
                            onPressed: () => setState(() => _selectedGroupIndex = index),
                            child: Text(
                              groups[index].name,
                              style: TextStyle(
                                color: isActive
                                    ? CupertinoColors.white
                                    : const Color(0xFF344255),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            decoration: BoxDecoration(
              color: isDark
                  ? CupertinoColors.systemGrey6.darkColor
                  : CupertinoColors.systemGrey6.withOpacity(0.35),
              border: Border(
                top: BorderSide(color: CupertinoColors.systemGrey5.resolveFrom(context)),
                bottom: BorderSide(color: CupertinoColors.systemGrey5.resolveFrom(context)),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 420;
                final actionButton = CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: const Color(0xFF0E1830),
                  borderRadius: BorderRadius.circular(999),
                  onPressed: () => _showNotImplementedDialog(context, selectedGroup.name),
                  child: const Text(
                    '一键切换主力',
                    style: TextStyle(color: CupertinoColors.white, fontWeight: FontWeight.w600),
                  ),
                );

                if (isNarrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '切换当前分组中的主力合约',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '自动按品种映射至主力代码',
                        style: TextStyle(color: CupertinoColors.systemGrey.resolveFrom(context)),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: actionButton,
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '切换当前分组中的主力合约',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '自动按品种映射至主力代码',
                            style: TextStyle(
                              color: CupertinoColors.systemGrey.resolveFrom(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    actionButton,
                  ],
                );
              },
            ),
          ),
          if (filteredQuotes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                '当前分组暂无合约',
                style: TextStyle(color: CupertinoColors.systemGrey.resolveFrom(context)),
              ),
            )
          else
            Column(
              children: List.generate(filteredQuotes.length, (index) {
                final quote = filteredQuotes[index];
                final symbolKey = _normalized(quote.symbol);
                final isExpanded = _expandedSymbols.contains(symbolKey);
                final quoteSignals = _signalsForQuote(quote, signalIndex);
                return _quoteRow(
                  context: context,
                  quote: quote,
                  signals: quoteSignals,
                  isExpanded: isExpanded,
                  onToggleExpand: () {
                    setState(() {
                      if (isExpanded) {
                        _expandedSymbols.remove(symbolKey);
                      } else {
                        _expandedSymbols.add(symbolKey);
                      }
                    });
                  },
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _quoteRow({
    required BuildContext context,
    required _QuoteItem quote,
    required List<_SignalItem> signals,
    required bool isExpanded,
    required VoidCallback onToggleExpand,
  }) {
    final hasSignal = signals.isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: CupertinoColors.systemGrey5.resolveFrom(context)),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            quote.name.isNotEmpty ? quote.name : quote.contractCode,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (quote.isMain)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8E9C4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '主力',
                              style: TextStyle(
                                color: Color(0xFF9F6517),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGrey6.resolveFrom(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            quote.symbol,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF4B576E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          quote.underlyingSymbol,
                          style: TextStyle(
                            fontSize: 16,
                            color: CupertinoColors.systemGrey.resolveFrom(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemGrey6.resolveFrom(context),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: hasSignal
                            ? const Color(0xFF0E1830)
                            : CupertinoColors.systemGrey4.resolveFrom(context),
                      ),
                    ),
                    child: Text(
                      hasSignal ? '${signals.length}条信号' : '无信号',
                      style: TextStyle(
                        color: hasSignal
                            ? const Color(0xFF0E1830)
                            : CupertinoColors.systemGrey.resolveFrom(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: onToggleExpand,
                    child: Text(
                      isExpanded ? '点击收起' : '点击展开',
                      style: TextStyle(
                        color: CupertinoColors.systemGrey.resolveFrom(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: CupertinoColors.systemGrey6.resolveFrom(context),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: CupertinoColors.systemGrey4.resolveFrom(context)),
            ),
            child: Text(
              '涨跌幅度 ${quote.changeText}   最新价 ${quote.priceText}   最近信号 ${signals.isEmpty ? '--' : signals.first.briefText}',
              style: const TextStyle(
                color: Color(0xFF6A778E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isExpanded && signals.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...signals.take(3).map(
                  (signal) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Icon(
                            CupertinoIcons.circle_fill,
                            size: 6,
                            color: Color(0xFF0E1830),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${signal.briefText}${signal.timeText.isNotEmpty ? ' · ${signal.timeText}' : ''}',
                            style: TextStyle(
                              color: CupertinoColors.systemGrey.resolveFrom(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }

  void _showTopVolatilityDialog(BuildContext context, List<_QuoteItem> quotes) {
    final sorted = [...quotes]
      ..sort((a, b) => b.changeAbs.compareTo(a.changeAbs));
    final top = sorted.take(5).toList();

    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('波动较大品种'),
        message: Text(top.isEmpty ? '暂无数据' : '按涨跌幅绝对值排序，前 ${top.length} 个'),
        actions: top
            .map(
              (item) => CupertinoActionSheetAction(
                onPressed: () => Navigator.pop(context),
                child: Text('${item.name.isNotEmpty ? item.name : item.contractCode}  ${item.changeText}'),
              ),
            )
            .toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('关闭'),
        ),
      ),
    );
  }

  void _showNotImplementedDialog(BuildContext context, String groupName) {
    showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('功能预留'),
        content: Text('“$groupName” 分组的一键主力切换已预留，后续可接入切换接口。'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }
}

class _DashboardData {
  final List<_QuoteItem> quotes;
  final List<_SignalItem> signals;
  final List<_WatchlistGroup> groups;
  final Map<String, List<_SignalItem>> signalIndex;

  const _DashboardData({
    required this.quotes,
    required this.signals,
    required this.groups,
    required this.signalIndex,
  });

  const _DashboardData.empty()
      : quotes = const [],
        signals = const [],
        groups = const [],
        signalIndex = const {};
}

class _QuoteItem {
  final String symbol;
  final String name;
  final String exchange;
  final String contractCode;
  final String varietyCode;
  final double? latestPrice;
  final double? changeValue;
  final bool isMain;

  const _QuoteItem({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.contractCode,
    required this.varietyCode,
    required this.latestPrice,
    required this.changeValue,
    required this.isMain,
  });

  String get underlyingSymbol => exchange.isNotEmpty && varietyCode.isNotEmpty
      ? '$exchange.$varietyCode'
      : varietyCode;

  String get changeText {
    if (changeValue == null) return '--';
    final value = changeValue!;
    final prefix = value > 0 ? '+' : '';
    return '$prefix${_formatNumber(value)}';
  }

  double get changeAbs => changeValue?.abs() ?? 0;

  String get priceText => latestPrice == null ? '--' : _formatNumber(latestPrice!);
}

class _SignalItem {
  final String symbol;
  final String text;
  final String timeText;

  const _SignalItem({
    required this.symbol,
    required this.text,
    required this.timeText,
  });

  String get briefText => text.isNotEmpty ? text : '--';
}

class _WatchlistGroup {
  final String name;
  final Set<String> symbols;

  const _WatchlistGroup({
    required this.name,
    this.symbols = const <String>{},
  });
}

List<dynamic> _extractList(dynamic payload) {
  if (payload is List) return payload;
  if (payload is Map<String, dynamic>) {
    final data = payload['data'];
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in ['list', 'items', 'rows', 'quotes', 'signals']) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    for (final key in ['list', 'items', 'rows']) {
      final value = payload[key];
      if (value is List) return value;
    }
  }
  return const [];
}

List<_QuoteItem> _parseQuotes(List<dynamic> rows) {
  final result = <_QuoteItem>[];
  for (final raw in rows) {
    if (raw is! Map) continue;
    final map = raw.map((k, v) => MapEntry(k.toString(), v));
    final symbol = _pickString(map, ['symbol', 'code', 'contract', 'main_symbol']);
    if (symbol.isEmpty) continue;

    final contract = _contractCode(symbol);
    final variety = _varietyCode(contract.isNotEmpty ? contract : symbol);
    final exchange = _exchangeCode(symbol, map);
    final latestPrice = _pickDouble(map, ['latest_price', 'last', 'price', 'close', 'pre_close']);
    final change = _pickDouble(map, ['change_pct', 'change_percent', 'pct', 'change', 'rate']);

    result.add(
      _QuoteItem(
        symbol: symbol,
        name: _pickString(map, ['name', 'display_name', 'cn_name']),
        exchange: exchange,
        contractCode: contract,
        varietyCode: variety,
        latestPrice: latestPrice,
        changeValue: change,
        isMain: _pickBool(map, ['is_main', 'main', 'isMain'], defaultValue: true),
      ),
    );
  }
  return result;
}

List<_SignalItem> _parseSignals(List<dynamic> rows) {
  final result = <_SignalItem>[];
  for (final raw in rows) {
    if (raw is! Map) continue;
    final map = raw.map((k, v) => MapEntry(k.toString(), v));
    final symbol = _pickString(map, ['symbol', 'code', 'contract', 'instrument']);
    if (symbol.isEmpty) continue;
    result.add(
      _SignalItem(
        symbol: symbol,
        text: _pickString(map, ['signal', 'signal_text', 'summary', 'title', 'content']),
        timeText: _pickString(map, ['time', 'created_at', 'updated_at', 'ts']),
      ),
    );
  }
  return result;
}

List<_WatchlistGroup> _parseGroups(dynamic payload) {
  final result = <_WatchlistGroup>[];
  List<dynamic> rawGroups = const [];

  if (payload is Map<String, dynamic>) {
    final data = payload['data'];
    if (data is Map<String, dynamic>) {
      for (final key in ['groups', 'watchlists', 'tabs', 'list']) {
        final value = data[key];
        if (value is List) {
          rawGroups = value;
          break;
        }
      }
    }
    if (rawGroups.isEmpty) {
      for (final key in ['groups', 'watchlists', 'tabs']) {
        final value = payload[key];
        if (value is List) {
          rawGroups = value;
          break;
        }
      }
    }
  }

  for (final raw in rawGroups) {
    if (raw is String) {
      result.add(_WatchlistGroup(name: raw));
      continue;
    }
    if (raw is! Map) continue;
    final map = raw.map((k, v) => MapEntry(k.toString(), v));
    final name = _pickString(map, ['name', 'title', 'group_name', 'label']);
    if (name.isEmpty) continue;

    final symbols = <String>{};
    final dynamic symbolBlock = map['symbols'] ?? map['items'] ?? map['contracts'] ?? map['list'];
    if (symbolBlock is List) {
      for (final item in symbolBlock) {
        if (item is String && item.isNotEmpty) {
          symbols.add(_normalized(item));
        } else if (item is Map) {
          final subMap = item.map((k, v) => MapEntry(k.toString(), v));
          final value = _pickString(subMap, ['symbol', 'code', 'contract']);
          if (value.isNotEmpty) {
            symbols.add(_normalized(value));
            final contract = _contractCode(value);
            if (contract.isNotEmpty) {
              symbols.add(_normalized(contract));
              symbols.add(_normalized(_varietyCode(contract)));
            }
          }
        }
      }
    }
    result.add(_WatchlistGroup(name: name, symbols: symbols));
  }

  return result;
}

Map<String, List<_SignalItem>> _buildSignalIndex(List<_SignalItem> signals) {
  final index = <String, List<_SignalItem>>{};
  for (final signal in signals) {
    final full = _normalized(signal.symbol);
    final contract = _normalized(_contractCode(signal.symbol));
    final variety = _normalized(_varietyCode(signal.symbol));

    for (final key in {full, contract, variety}) {
      if (key.isEmpty) continue;
      index.putIfAbsent(key, () => <_SignalItem>[]).add(signal);
    }
  }
  return index;
}

List<_QuoteItem> _filterByGroup(List<_QuoteItem> quotes, _WatchlistGroup group) {
  if (group.symbols.isEmpty) return quotes;

  return quotes.where((quote) {
    final full = _normalized(quote.symbol);
    final contract = _normalized(quote.contractCode);
    final variety = _normalized(quote.varietyCode);
    return group.symbols.contains(full) ||
        group.symbols.contains(contract) ||
        group.symbols.contains(variety);
  }).toList();
}

List<_SignalItem> _signalsForQuote(
  _QuoteItem quote,
  Map<String, List<_SignalItem>> signalIndex,
) {
  final keys = <String>{
    _normalized(quote.symbol),
    _normalized(quote.contractCode),
    _normalized(quote.varietyCode),
  }..removeWhere((k) => k.isEmpty);

  final merged = <_SignalItem>[];
  final seen = <String>{};
  for (final key in keys) {
    final list = signalIndex[key] ?? const [];
    for (final item in list) {
      final marker = '${item.symbol}|${item.text}|${item.timeText}';
      if (seen.add(marker)) merged.add(item);
    }
  }
  return merged;
}

String _pickString(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString().trim();
    }
  }
  return '';
}

double? _pickDouble(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final value = map[key];
    if (value == null) continue;
    final parsed = double.tryParse(value.toString());
    if (parsed != null) return parsed;
  }
  return null;
}

bool _pickBool(Map<String, dynamic> map, List<String> keys, {required bool defaultValue}) {
  for (final key in keys) {
    final value = map[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1' || normalized == 'yes') return true;
      if (normalized == 'false' || normalized == '0' || normalized == 'no') return false;
    }
  }
  return defaultValue;
}

String _normalized(String value) => value.replaceAll(' ', '').toLowerCase();

String _contractCode(String symbol) {
  if (symbol.isEmpty) return '';
  final afterDot = symbol.contains('.') ? symbol.split('.').last : symbol;
  return afterDot.trim();
}

String _varietyCode(String contract) {
  final matched = RegExp(r'^[A-Za-z]+').firstMatch(contract);
  return matched?.group(0)?.toLowerCase() ?? '';
}

String _exchangeCode(String symbol, Map<String, dynamic> map) {
  final fromMap = _pickString(map, ['exchange', 'market']);
  if (fromMap.isNotEmpty) return fromMap.toUpperCase();
  if (symbol.contains('.')) {
    return symbol.split('.').first.toUpperCase();
  }
  return '';
}

String _formatNumber(double value) {
  final fixed = value.toStringAsFixed(4);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}
