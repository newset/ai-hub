import 'package:ai_hub/api/http.dart';
import 'package:ai_hub/api/theme_manager.dart';
import 'package:ai_hub/ui/card_title.dart';
import 'package:flutter/cupertino.dart';

class ProfileTab extends StatefulWidget {
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;

  const ProfileTab({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _baseUrl = 'http://172.16.2.54';

  AppThemeMode _selectedThemeMode = AppThemeMode.system;

  @override
  void initState() {
    super.initState();
    _selectedThemeMode = widget.themeMode;
    _loadBaseUrl();
  }

  Future<void> _loadBaseUrl() async {
    await httpClient.init();
    setState(() {
      _baseUrl = httpClient.baseUrl ?? 'http://172.16.2.54';
    });
  }

  Future<void> _showBaseUrlDialog() async {
    final controller = TextEditingController(text: _baseUrl);
    
    final result = await showCupertinoDialog<String>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('接口地址设置'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            placeholder: '例如: http://172.16.2.54',
            keyboardType: TextInputType.url,
            clearButtonMode: OverlayVisibilityMode.editing,
            decoration: BoxDecoration(
              color: CupertinoColors.systemGrey5.darkColor,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(12),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await httpClient.setBaseUrl(result);
      setState(() {
        _baseUrl = httpClient.baseUrl ?? result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoTheme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 16),
            const Center(
              child: SizedBox(
                width: 80,
                height: 80,
                child: CupertinoActivityIndicator(
                  radius: 20,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'AI Trader',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildBaseUrlCard(),
            const SizedBox(height: 12),
            _buildThemeModeCard(context),
            const SizedBox(height: 12),
            const CardTitle(title: '账户设置', subtitle: '通知、隐私与设备管理'),
            const SizedBox(height: 12),
            const CardTitle(title: '订阅中心', subtitle: '查看 Pro 功能与到期时间'),
            const SizedBox(height: 12),
            const CardTitle(title: '帮助与反馈', subtitle: '常见问题与客服入口'),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeModeCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CupertinoTheme.of(context).barBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '主题模式',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            '切换浅色 / 深色（默认跟随系统）',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          CupertinoSegmentedControl<AppThemeMode>(
            children: const {
              AppThemeMode.system: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text('跟随系统'),
              ),
              AppThemeMode.light: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text('浅色'),
              ),
              AppThemeMode.dark: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text('深色'),
              ),
            },
            groupValue: _selectedThemeMode,
            onValueChanged: (value) {
              setState(() {
                _selectedThemeMode = value;
              });
              widget.onThemeModeChanged(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBaseUrlCard() {
    return GestureDetector(
      onTap: _showBaseUrlDialog,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF171E2C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2C7CF6).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                CupertinoIcons.antenna_radiowaves_left_right,
                color: Color(0xFF2C7CF6),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '接口地址',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _baseUrl,
                    style: TextStyle(
                      fontSize: 12,
                      color: CupertinoColors.systemGrey.resolveFrom(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              color: CupertinoColors.systemGrey.resolveFrom(context),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
