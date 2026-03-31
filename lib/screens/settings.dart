import 'package:ai_hub/api/http.dart';
import 'package:ai_hub/ui/card_title.dart';
import 'package:flutter/material.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _baseUrl = 'http://172.16.2.54';

  @override
  void initState() {
    super.initState();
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
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('接口地址设置'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Base URL',
            hintText: '例如: http://172.16.2.54',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.url,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('接口地址已更新')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(
          radius: 32,
          child: Text('AI', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'AI Trader',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 20),
        _buildBaseUrlCard(),
        const SizedBox(height: 12),
        const CardTitle(title: '账户设置', subtitle: '通知、隐私与设备管理'),
        const SizedBox(height: 12),
        const CardTitle(title: '订阅中心', subtitle: '查看 Pro 功能与到期时间'),
        const SizedBox(height: 12),
        const CardTitle(title: '帮助与反馈', subtitle: '常见问题与客服入口'),
      ],
    );
  }

  Widget _buildBaseUrlCard() {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.api, color: Colors.blue),
        title: const Text('接口地址'),
        subtitle: Text(
          _baseUrl,
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _showBaseUrlDialog,
      ),
    );
  }
}