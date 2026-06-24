import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/asset.dart';
import '../models/debt.dart';

class NetWorthScreen extends StatefulWidget {
  const NetWorthScreen({super.key});

  @override
  State<NetWorthScreen> createState() => _NetWorthScreenState();
}

class _NetWorthScreenState extends State<NetWorthScreen> {
  List<Asset> _assets = [];
  List<Debt> _debts = [];
  bool _loading = true;
  final _db = DatabaseHelper.instance;
  final _currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 0);

  static const _assetCategories = {
    'cash': '现金/存款',
    'stock': '股票',
    'fund': '基金',
    'real_estate': '房产',
    'crypto': '加密货币',
    'other': '其他资产',
  };

  static const _debtCategories = {
    'mortgage': '房贷',
    'car_loan': '车贷',
    'student_loan': '学贷',
    'credit_card': '信用卡',
    'personal': '个人贷款',
    'other': '其他负债',
  };

  static const _categoryIcons = {
    'cash': Icons.account_balance_rounded,
    'stock': Icons.show_chart_rounded,
    'fund': Icons.pie_chart_rounded,
    'real_estate': Icons.home_work_rounded,
    'crypto': Icons.currency_bitcoin_rounded,
    'other': Icons.more_horiz_rounded,
    'mortgage': Icons.home_rounded,
    'car_loan': Icons.directions_car_rounded,
    'student_loan': Icons.school_rounded,
    'credit_card': Icons.credit_card_rounded,
    'personal': Icons.person_rounded,
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final assets = await _db.getAssets();
    final debts = await _db.getDebts();
    setState(() {
      _assets = assets;
      _debts = debts;
      _loading = false;
    });
  }

  double get _totalAssets =>
      _assets.fold(0.0, (s, a) => s + a.amount);
  double get _totalDebts =>
      _debts.fold(0.0, (s, d) => s + d.amount);
  double get _netWorth => _totalAssets - _totalDebts;

  Future<void> _addAsset() async {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String category = 'cash';

    final result = await _showFormSheet<Asset>(
      title: '添加资产',
      builder: (ctx, setSheetState) => [
        TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: '资产名称',
            hintText: '例如：工商银行储蓄',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.label_rounded),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: '金额',
            hintText: '0',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.monetization_on_rounded),
            prefixText: '¥ ',
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: category,
          decoration: const InputDecoration(
            labelText: '类别',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category_rounded),
          ),
          items: _assetCategories.entries
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Row(
                      children: [
                        Icon(_categoryIcons[e.key] ?? Icons.circle, size: 20),
                        const SizedBox(width: 8),
                        Text(e.value),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: (v) => setSheetState(() => category = v!),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(
            labelText: '备注（可选）',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.notes_rounded),
          ),
        ),
      ],
      onSave: () {
        final amount = double.tryParse(amountCtrl.text);
        if (amount == null || amount <= 0 || nameCtrl.text.isEmpty) return null;
        return Asset(
          name: nameCtrl.text,
          amount: amount,
          category: category,
          note: noteCtrl.text.isEmpty ? null : noteCtrl.text,
        );
      },
    );
    if (result != null) {
      await _db.insertAsset(result);
      _loadData();
    }
  }

  Future<void> _addDebt() async {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final interestCtrl = TextEditingController();
    final monthlyCtrl = TextEditingController();
    String category = 'mortgage';

    final result = await _showFormSheet<Debt>(
      title: '添加负债',
      builder: (ctx, setSheetState) => [
        TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: '负债名称',
            hintText: '例如：住房贷款',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.label_rounded),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: '剩余本金',
            hintText: '0',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.money_off_rounded),
            prefixText: '¥ ',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: interestCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: '年利率 (%)',
            hintText: '0',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.percent_rounded),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: monthlyCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: '月还款额',
            hintText: '0',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.calendar_month_rounded),
            prefixText: '¥ ',
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: category,
          decoration: const InputDecoration(
            labelText: '类别',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.category_rounded),
          ),
          items: _debtCategories.entries
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Row(
                      children: [
                        Icon(_categoryIcons[e.key] ?? Icons.circle, size: 20),
                        const SizedBox(width: 8),
                        Text(e.value),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: (v) => setSheetState(() => category = v!),
        ),
      ],
      onSave: () {
        final amount = double.tryParse(amountCtrl.text);
        if (amount == null || amount <= 0 || nameCtrl.text.isEmpty) return null;
        return Debt(
          name: nameCtrl.text,
          amount: amount,
          interestRate: double.tryParse(interestCtrl.text) ?? 0,
          monthlyPayment: double.tryParse(monthlyCtrl.text) ?? 0,
          category: category,
        );
      },
    );
    if (result != null) {
      await _db.insertDebt(result);
      _loadData();
    }
  }

  Future<T?> _showFormSheet<T>({
    required String title,
    required List<Widget> Function(BuildContext ctx, StateSetter setSheetState)
        builder,
    required T? Function() onSave,
  }) async {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                Text(title,
                    style: Theme.of(ctx)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                ...builder(ctx, setSheetState),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    final result = onSave();
                    if (result != null) Navigator.pop(ctx, result);
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('保存'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAsset(Asset asset) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除资产'),
        content: Text('确定要删除「${asset.name}」吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade400),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.deleteAsset(asset.id!);
      _loadData();
    }
  }

  Future<void> _deleteDebt(Debt debt) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除负债'),
        content: Text('确定要删除「${debt.name}」吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade400),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.deleteDebt(debt.id!);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('净值追踪'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'asset') _addAsset();
              if (v == 'debt') _addDebt();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'asset',
                  child: ListTile(
                    leading: Icon(Icons.add_circle_outline_rounded,
                        color: Colors.green),
                    title: Text('添加资产'),
                    contentPadding: EdgeInsets.zero,
                  )),
              const PopupMenuItem(
                  value: 'debt',
                  child: ListTile(
                    leading: Icon(Icons.remove_circle_outline_rounded,
                        color: Colors.red),
                    title: Text('添加负债'),
                    contentPadding: EdgeInsets.zero,
                  )),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                slivers: [
                  // Net Worth Summary
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Card(
                        color: _netWorth >= 0
                            ? colorScheme.primaryContainer
                            : Colors.red.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Text(
                                '净资产',
                                style: TextStyle(
                                    color: _netWorth >= 0
                                        ? colorScheme.onPrimaryContainer
                                            .withOpacity(0.7)
                                        : Colors.red.shade400,
                                    fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _currencyFormat.format(_netWorth),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: _netWorth >= 0
                                          ? colorScheme.onPrimaryContainer
                                          : Colors.red.shade700,
                                    ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  _NetWorthStat(
                                    label: '总资产',
                                    value: _currencyFormat
                                        .format(_totalAssets),
                                    color: Colors.green,
                                  ),
                                  const SizedBox(width: 32),
                                  _NetWorthStat(
                                    label: '总负债',
                                    value: _currencyFormat
                                        .format(_totalDebts),
                                    color: Colors.red,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Assets section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        children: [
                          Text('资产',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Text(
                            _currencyFormat.format(_totalAssets),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_assets.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text('点击右上角 + 添加资产',
                                  style: TextStyle(
                                      color: Colors.grey.shade500)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_assets.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _buildItem(
                            icon: _categoryIcons[_assets[i].category] ??
                                Icons.circle,
                            name: _assets[i].name,
                            amount: _assets[i].amount,
                            subtitle: _assetCategories[
                                    _assets[i].category] ??
                                '',
                            isPositive: true,
                            onDelete: () =>
                                _deleteAsset(_assets[i]),
                          ),
                          childCount: _assets.length,
                        ),
                      ),
                    ),

                  // Debts section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Row(
                        children: [
                          Text('负债',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                      fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Text(
                            _currencyFormat.format(_totalDebts),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade400),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_debts.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text('暂无负债记录',
                                  style: TextStyle(
                                      color: Colors.grey.shade500)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_debts.isNotEmpty)
                    SliverPadding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _buildItem(
                            icon: _categoryIcons[_debts[i].category] ??
                                Icons.circle,
                            name: _debts[i].name,
                            amount: _debts[i].amount,
                            subtitle: _debtCategories[
                                    _debts[i].category] ??
                                '',
                            isPositive: false,
                            extra: _debts[i].interestRate > 0
                                ? '利率 ${_debts[i].interestRate.toStringAsFixed(1)}%'
                                : null,
                            onDelete: () =>
                                _deleteDebt(_debts[i]),
                          ),
                          childCount: _debts.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required String name,
    required double amount,
    required String subtitle,
    required bool isPositive,
    String? extra,
    required VoidCallback onDelete,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: (isPositive ? Colors.green : Colors.red).shade50,
          child: Icon(icon,
              size: 22,
              color: isPositive
                  ? Colors.green.shade600
                  : Colors.red.shade400),
        ),
        title: Text(name,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isPositive ? '' : '-'}${_currencyFormat.format(amount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isPositive
                        ? Colors.green.shade600
                        : Colors.red.shade400,
                  ),
                ),
                if (extra != null)
                  Text(extra,
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded,
                  size: 18, color: Colors.grey.shade400),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _NetWorthStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NetWorthStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        Text(label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }
}
