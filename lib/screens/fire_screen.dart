import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class FireScreen extends StatefulWidget {
  const FireScreen({super.key});

  @override
  State<FireScreen> createState() => _FireScreenState();
}

class _FireScreenState extends State<FireScreen> {
  final _db = DatabaseHelper.instance;
  final _currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 0);

  // Input controllers
  final _currentSavingsCtrl = TextEditingController(text: '500000');
  final _annualExpenseCtrl = TextEditingController(text: '120000');
  final _annualIncomeCtrl = TextEditingController(text: '200000');
  final _withdrawalRateCtrl = TextEditingController(text: '4');
  final _expectedReturnCtrl = TextEditingController(text: '7');
  final _inflationCtrl = TextEditingController(text: '3');

  // Results
  double _fireNumber = 0;
  double _yearsToFire = 0;
  int _fireAge = 0;
  List<FlSpot> _projectionSpots = [];
  double _maxY = 0;

  @override
  void initState() {
    super.initState();
    _loadDefaults();
    _calculate();
  }

  Future<void> _loadDefaults() async {
    final currentYear = DateTime.now().year;
    final currentMonth = DateTime.now().month;

    // Load 12-month average expense
    double totalExpense = 0;
    int monthsWithData = 0;
    for (int i = 0; i < 12; i++) {
      final m = currentMonth - i;
      int year = currentYear;
      int month = m;
      if (month <= 0) {
        month += 12;
        year--;
      }
      final summary = await _db.getMonthlySummary(year, month);
      final expense = summary['expense'] ?? 0;
      if (expense > 0) {
        totalExpense += expense;
        monthsWithData++;
      }
    }
    if (monthsWithData > 0) {
      final avgMonthlyExpense = totalExpense / monthsWithData;
      _annualExpenseCtrl.text = (avgMonthlyExpense * 12).round().toString();
    }

    // Load total assets as current savings
    final totalAssets = await _db.getTotalAssets();
    final totalDebts = await _db.getTotalDebts();
    final netWorth = totalAssets - totalDebts;
    if (netWorth > 0) {
      _currentSavingsCtrl.text = netWorth.round().toString();
    }

    // Load 12-month average income
    double totalIncome = 0;
    for (int i = 0; i < 12; i++) {
      final m = currentMonth - i;
      int year = currentYear;
      int month = m;
      if (month <= 0) {
        month += 12;
        year--;
      }
      final summary = await _db.getMonthlySummary(year, month);
      final income = summary['income'] ?? 0;
      if (income > 0) {
        totalIncome += income;
        monthsWithData++;
      }
    }
    if (totalIncome > 0) {
      _annualIncomeCtrl.text = (totalIncome).round().toString();
    }

    if (mounted) _calculate();
  }

  void _calculate() {
    final currentSavings =
        double.tryParse(_currentSavingsCtrl.text) ?? 500000;
    final annualExpense =
        double.tryParse(_annualExpenseCtrl.text) ?? 120000;
    final annualIncome =
        double.tryParse(_annualIncomeCtrl.text) ?? 200000;
    final withdrawalRate =
        (double.tryParse(_withdrawalRateCtrl.text) ?? 4) / 100;
    final expectedReturn =
        (double.tryParse(_expectedReturnCtrl.text) ?? 7) / 100;
    final inflationRate =
        (double.tryParse(_inflationCtrl.text) ?? 3) / 100;

    // FIRE number = annual expense / withdrawal rate (4% rule)
    _fireNumber = annualExpense / withdrawalRate;

    // Real return rate (adjusted for inflation)
    final realReturn = expectedReturn - inflationRate;

    // Annual savings = income - expense
    final annualSavings = max(annualIncome - annualExpense, 0);

    // Years to FIRE
    if (annualSavings > 0 && realReturn > 0) {
      // Formula: n = log(1 + (FIRE_target * r) / annual_savings) / log(1 + r)
      // where r = real return rate
      if (currentSavings < _fireNumber) {
        _yearsToFire =
            (log(1 + (_fireNumber * realReturn) / annualSavings) / log(1 + realReturn));
      } else {
        _yearsToFire = 0;
      }
    } else if (annualSavings <= 0) {
      _yearsToFire = double.infinity;
    } else {
      _yearsToFire = (_fireNumber - currentSavings) / annualSavings;
    }

    _fireAge = DateTime.now().year + _yearsToFire.ceil();

    // Generate projection
    _projectionSpots = [];
    double balance = currentSavings;
    double maxBalance = balance;
    for (int year = 0; year <= 40; year++) {
      _projectionSpots.add(FlSpot(year.toDouble(), balance));
      balance = balance * (1 + realReturn) + annualSavings;
      maxBalance = max(maxBalance, balance);
    }
    _maxY = maxBalance * 1.1;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FIRE 计算器'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadDefaults,
            tooltip: '从账单同步数据',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // FIRE Number Card
            Card(
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      '你的 FIRE 目标',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer
                                .withOpacity(0.7),
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currencyFormat.format(_fireNumber),
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FireStat(
                          label: '预计年限',
                          value: _yearsToFire.isInfinite
                              ? '∞'
                              : '${_yearsToFire.toStringAsFixed(1)} 年',
                          icon: Icons.timer_rounded,
                        ),
                        const SizedBox(width: 32),
                        _FireStat(
                          label: '达成年龄',
                          value: _yearsToFire.isInfinite
                              ? '∞'
                              : '$_fireAge 岁',
                          icon: Icons.cake_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Projection Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('资产增长预测',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          minX: 0,
                          maxX: 40,
                          minY: 0,
                          maxY: _maxY,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: _maxY / 5,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: Colors.grey.shade200,
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 70,
                                getTitlesWidget: (value, meta) {
                                  if (value == 0) return const SizedBox();
                                  return Text(
                                    _currencyFormat.format(value),
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade500),
                                  );
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value % 5 != 0) return const SizedBox();
                                  return Text(
                                    '${value.toInt()}年',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade500),
                                  );
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          lineTouchData: const LineTouchData(enabled: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _projectionSpots,
                              isCurved: true,
                              color: colorScheme.primary,
                              barWidth: 2.5,
                              belowBarData: BarAreaData(
                                show: true,
                                color: colorScheme.primary.withOpacity(0.1),
                              ),
                            ),
                            // FIRE target line
                            LineChartBarData(
                              spots: [
                                FlSpot(0, _fireNumber),
                                FlSpot(40, _fireNumber),
                              ],
                              isCurved: false,
                              color: Colors.orange.shade400,
                              barWidth: 1.5,
                              dashArray: [8, 4],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Inputs
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('调整参数',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildInput('当前净资产', _currentSavingsCtrl,
                        Icons.account_balance_wallet_rounded),
                    _buildInput('年支出', _annualExpenseCtrl,
                        Icons.shopping_cart_rounded),
                    _buildInput('年收入', _annualIncomeCtrl,
                        Icons.trending_up_rounded),
                    _buildInput(
                        '提款率 (%)', _withdrawalRateCtrl, Icons.percent_rounded,
                        hint: '4% 法则'),
                    _buildInput(
                        '预期年回报率 (%)', _expectedReturnCtrl, Icons.show_chart_rounded,
                        hint: '通常 5-8%'),
                    _buildInput('通胀率 (%)', _inflationCtrl,
                        Icons.money_off_rounded,
                        hint: '通常 2-3%'),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate_rounded),
                      label: const Text('重新计算'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Explanation
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('什么是 FIRE？',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      'FIRE (Financial Independence, Retire Early) 即财务独立、提前退休。\n\n'
                      '• 4% 法则：当你攒够年支出的 25 倍时，每年提取 4%，理论上本金永不枯竭。\n'
                      '• 计算公式：FIRE目标 = 年支出 ÷ 提款率\n'
                      '• 建议储蓄率达到 50% 以上以加速达成。',
                      style: TextStyle(
                          color: Colors.grey.shade600,
                          height: 1.6,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(
      String label, TextEditingController ctrl, IconData icon,
      {String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: 22),
          border: const OutlineInputBorder(),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (_) => _calculate(),
      ),
    );
  }
}

class _FireStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _FireStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.white70),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
