import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/transaction.dart' as model;

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  List<model.Transaction> _transactions = [];
  bool _loading = true;
  final _db = DatabaseHelper.instance;
  final _currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 0);

  static const _incomeCategories = ['工资', '奖金', '投资收入', '副业', '兼职', '红包', '退款', '其他收入'];
  static const _expenseCategories = [
    '餐饮', '交通', '购物', '住房', '娱乐', '医疗', '教育', '通讯', '日用', '服饰',
    '美容', '运动', '宠物', '旅行', '人情', '保险', '理财', '其他支出'
  ];

  static const _categoryIcons = {
    '工资': Icons.work_rounded,
    '奖金': Icons.card_giftcard_rounded,
    '投资收入': Icons.trending_up_rounded,
    '副业': Icons.lightbulb_rounded,
    '兼职': Icons.schedule_rounded,
    '红包': Icons.redeem_rounded,
    '退款': Icons.undo_rounded,
    '其他收入': Icons.attach_money_rounded,
    '餐饮': Icons.restaurant_rounded,
    '交通': Icons.directions_car_rounded,
    '购物': Icons.shopping_bag_rounded,
    '住房': Icons.home_rounded,
    '娱乐': Icons.movie_rounded,
    '医疗': Icons.local_hospital_rounded,
    '教育': Icons.school_rounded,
    '通讯': Icons.phone_rounded,
    '日用': Icons.clean_hands_rounded,
    '服饰': Icons.checkroom_rounded,
    '美容': Icons.face_rounded,
    '运动': Icons.fitness_center_rounded,
    '宠物': Icons.pets_rounded,
    '旅行': Icons.flight_rounded,
    '人情': Icons.people_rounded,
    '保险': Icons.shield_rounded,
    '理财': Icons.account_balance_rounded,
    '其他支出': Icons.more_horiz_rounded,
  };

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _loading = true);
    final txs = await _db.getTransactions(limit: 200);
    setState(() {
      _transactions = txs;
      _loading = false;
    });
  }

  Future<void> _addTransaction() async {
    final typeCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    model.TransactionType type = model.TransactionType.expense;
    String category = '餐饮';
    DateTime date = DateTime.now();

    final result = await showModalBottomSheet<model.Transaction>(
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
                Text('记一笔',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                // Type toggle
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('支出'),
                        selected: type == model.TransactionType.expense,
                        onSelected: (_) => setSheetState(() {
                          type = model.TransactionType.expense;
                          category = _expenseCategories.first;
                        }),
                        selectedColor: Colors.red.shade100,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('收入'),
                        selected: type == model.TransactionType.income,
                        onSelected: (_) => setSheetState(() {
                          type = model.TransactionType.income;
                          category = _incomeCategories.first;
                        }),
                        selectedColor: Colors.green.shade100,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Amount
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  style: Theme.of(ctx)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: '0',
                    prefixText: '¥ ',
                    border: const OutlineInputBorder(),
                    prefixStyle: Theme.of(ctx).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 16),
                // Category chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (type == model.TransactionType.income
                          ? _incomeCategories
                          : _expenseCategories)
                      .map((cat) => ChoiceChip(
                            avatar: Icon(
                                _categoryIcons[cat] ?? Icons.circle,
                                size: 18),
                            label: Text(cat),
                            selected: category == cat,
                            onSelected: (_) =>
                                setSheetState(() => category = cat),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                // Date picker
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setSheetState(() => date = picked);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: '日期',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    child: Text(DateFormat('yyyy年MM月dd日').format(date)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: '备注（可选）',
                    hintText: '添加备注...',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text);
                    if (amount == null || amount <= 0) return;
                    final tx = model.Transaction(
                      type: type,
                      amount: amount,
                      category: category,
                      note: noteCtrl.text.isEmpty ? null : noteCtrl.text,
                      date: date,
                    );
                    Navigator.pop(ctx, tx);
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

    if (result != null) {
      await _db.insertTransaction(result);
      _loadTransactions();
    }
  }

  Future<void> _deleteTransaction(model.Transaction tx) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除记录'),
        content: const Text('确定要删除这条记录吗？'),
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
      await _db.deleteTransaction(tx.id!);
      _loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Group by date
    final grouped = <String, List<model.Transaction>>{};
    double monthIncome = 0, monthExpense = 0;
    final now = DateTime.now();

    for (final tx in _transactions) {
      final key = DateFormat('MM月dd日 EEEE', 'zh_CN').format(tx.date);
      grouped.putIfAbsent(key, () => []).add(tx);

      if (tx.date.month == now.month && tx.date.year == now.year) {
        if (tx.isIncome) {
          monthIncome += tx.amount;
        } else {
          monthExpense += tx.amount;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('账单'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _addTransaction,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTransactions,
              child: CustomScrollView(
                slivers: [
                  // Monthly summary
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 24),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SummaryItem(
                                  label: '本月收入',
                                  amount: monthIncome,
                                  color: Colors.green,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.grey.shade200,
                              ),
                              Expanded(
                                child: _SummaryItem(
                                  label: '本月支出',
                                  amount: monthExpense,
                                  color: Colors.red,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Colors.grey.shade200,
                              ),
                              Expanded(
                                child: _SummaryItem(
                                  label: '本月结余',
                                  amount: monthIncome - monthExpense,
                                  color: (monthIncome - monthExpense) >= 0
                                      ? Colors.blue
                                      : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_transactions.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_rounded,
                                size: 72, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text('还没有账单记录',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                        color: Colors.grey.shade500)),
                            const SizedBox(height: 8),
                            FilledButton.icon(
                              onPressed: _addTransaction,
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('记一笔'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Transaction list grouped by date
                  ...grouped.entries.map((entry) {
                    final dateLabel = entry.key;
                    final dayTxs = entry.value;
                    final dayTotal = dayTxs.fold(
                        0.0,
                        (s, t) =>
                            s + (t.isIncome ? t.amount : -t.amount));

                    return SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Text(dateLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey.shade700)),
                                const Spacer(),
                                Text(
                                  '${dayTotal >= 0 ? '收入' : '支出'} ${_currencyFormat.format(dayTotal.abs())}',
                                  style: TextStyle(
                                    color: dayTotal >= 0
                                        ? Colors.green.shade600
                                        : Colors.red.shade400,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...dayTxs.map((tx) => _buildTxItem(tx)),
                          const SizedBox(height: 8),
                        ],
                      ),
                    );
                  }),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
    );
  }

  Widget _buildTxItem(model.Transaction tx) {
    final icon =
        _categoryIcons[tx.category] ?? Icons.attach_money_rounded;
    return Dismissible(
      key: Key('tx_${tx.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.red),
      ),
      confirmDismiss: (_) async {
        await _deleteTransaction(tx);
        return false;
      },
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        leading: CircleAvatar(
          backgroundColor: (tx.isIncome ? Colors.green : Colors.red)
              .shade50,
          child: Icon(icon,
              size: 22,
              color: tx.isIncome ? Colors.green : Colors.red.shade400),
        ),
        title: Text(tx.category,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: tx.note != null && tx.note!.isNotEmpty
            ? Text(tx.note!, style: TextStyle(color: Colors.grey.shade500))
            : null,
        trailing: Text(
          '${tx.isIncome ? '+' : '-'}${_currencyFormat.format(tx.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: tx.isIncome ? Colors.green.shade600 : Colors.red.shade400,
          ),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(symbol: '¥', decimalDigits: 0);
    return Column(
      children: [
        Text(label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          fmt.format(amount),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: color,
          ),
        ),
      ],
    );
  }
}
