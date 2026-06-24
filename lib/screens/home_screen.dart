import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper.instance;
  final _currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 0);
  bool _loading = true;

  double _netWorth = 0;
  double _totalAssets = 0;
  double _totalDebts = 0;
  double _totalSavings = 0;
  int _goalCount = 0;
  double _monthIncome = 0;
  double _monthExpense = 0;
  int _activeGoals = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);

    final assets = await _db.getTotalAssets();
    final debts = await _db.getTotalDebts();
    final savings = await _db.getTotalCurrentSavings();

    final goals = await _db.getGoals(includeCompleted: false);
    final now = DateTime.now();
    final summary =
        await _db.getMonthlySummary(now.year, now.month);

    setState(() {
      _totalAssets = assets;
      _totalDebts = debts;
      _netWorth = assets - debts;
      _totalSavings = savings;
      _goalCount = goals.length;
      _monthIncome = summary['income'] ?? 0;
      _monthExpense = summary['expense'] ?? 0;
      _activeGoals = goals.length;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final balance = _monthIncome - _monthExpense;
    final savingsRate =
        _monthIncome > 0 ? (balance / _monthIncome * 100).clamp(0, 100) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PiggyBank'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadDashboard,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Net Worth Hero Card
                    Card(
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
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _currencyFormat.format(_netWorth),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _netWorth >= 0
                                        ? colorScheme.onPrimaryContainer
                                        : Colors.red.shade700,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _QuickStat(
                                  label: '总资产',
                                  value:
                                      _currencyFormat.format(_totalAssets),
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 28),
                                _QuickStat(
                                  label: '总负债',
                                  value:
                                      _currencyFormat.format(_totalDebts),
                                  color: Colors.red,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Monthly Summary
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Icon(Icons.arrow_downward_rounded,
                                            color: Colors.green.shade600,
                                            size: 20),
                                      ),
                                      const SizedBox(width: 10),
                                      Text('本月收入',
                                          style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 13)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _currencyFormat.format(_monthIncome),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Icon(Icons.arrow_upward_rounded,
                                            color: Colors.red.shade400,
                                            size: 20),
                                      ),
                                      const SizedBox(width: 10),
                                      Text('本月支出',
                                          style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 13)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _currencyFormat.format(_monthExpense),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.red.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Savings Rate
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.pie_chart_rounded,
                                      color: Colors.blue.shade600, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Text('本月储蓄率',
                                    style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13)),
                                const Spacer(),
                                Text(
                                  '${savingsRate.toStringAsFixed(1)}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: savingsRate >= 50
                                            ? Colors.green
                                            : savingsRate >= 30
                                                ? Colors.orange
                                                : Colors.red,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: savingsRate / 100,
                                minHeight: 10,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation(
                                  savingsRate >= 50
                                      ? Colors.green
                                      : savingsRate >= 30
                                          ? Colors.orange
                                          : Colors.red,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              savingsRate >= 50
                                  ? '👍 储蓄率优秀！超过 50% 是快速 FIRE 的关键'
                                  : savingsRate >= 30
                                      ? '💪 不错！争取提高到 50% 以上加速 FIRE'
                                      : '📌 建议储蓄率达到 50% 以上以加速财务自由',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Goals summary
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.savings_rounded,
                                  color: Colors.purple.shade400, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('储蓄目标',
                                      style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$_activeGoals 个进行中',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _currencyFormat.format(_totalSavings),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.purple.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text('快捷操作',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _QuickAction(
                          icon: Icons.add_circle_outline_rounded,
                          label: '记一笔',
                          color: Colors.blue,
                          onTap: () {
                            // Switch to transaction tab
                            final nav = context
                                .findAncestorStateOfType<
                                    State>();
                            // Use the bottom nav
                          },
                        ),
                        const SizedBox(width: 12),
                        _QuickAction(
                          icon: Icons.flag_rounded,
                          label: '新目标',
                          color: Colors.purple,
                          onTap: () {},
                        ),
                        const SizedBox(width: 12),
                        _QuickAction(
                          icon: Icons.account_balance_rounded,
                          label: '记资产',
                          color: Colors.green,
                          onTap: () {},
                        ),
                        const SizedBox(width: 12),
                        _QuickAction(
                          icon: Icons.trending_up_rounded,
                          label: 'FIRE',
                          color: Colors.orange,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _QuickStat({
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
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 8),
                Text(label,
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
