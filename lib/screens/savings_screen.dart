import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/savings_goal.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  List<SavingsGoal> _goals = [];
  List<SavingsGoal> _completedGoals = [];
  bool _loading = true;
  final _db = DatabaseHelper.instance;
  final _currencyFormat = NumberFormat.currency(symbol: '¥', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    setState(() => _loading = true);
    final goals = await _db.getGoals(includeCompleted: true);
    setState(() {
      _goals = goals.where((g) => g.isCompleted == 0).toList();
      _completedGoals = goals.where((g) => g.isCompleted == 1).toList();
      _loading = false;
    });
  }

  Future<void> _addOrEditGoal({SavingsGoal? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final targetCtrl =
        TextEditingController(text: existing?.targetAmount.toString() ?? '');
    final currentCtrl =
        TextEditingController(text: existing?.currentAmount.toString() ?? '');
    DateTime targetDate = existing?.targetDate ??
        DateTime.now().add(const Duration(days: 365));
    String icon = existing?.icon ?? '🎯';
    int colorValue = existing?.colorValue ?? 0xFF6750A4;

    final result = await showModalBottomSheet<SavingsGoal>(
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
                Text(
                  existing != null ? '编辑目标' : '新建储蓄目标',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: '目标名称',
                    hintText: '例如：买房首付',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.flag_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '目标金额',
                    hintText: '0',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.monetization_on_rounded),
                    prefixText: '¥ ',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: currentCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '当前已存金额',
                    hintText: '${existing?.currentAmount ?? 0}',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.savings_rounded),
                    prefixText: '¥ ',
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: targetDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now()
                          .add(const Duration(days: 365 * 30)),
                    );
                    if (picked != null) {
                      setSheetState(() => targetDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: '目标日期',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    child: Text(DateFormat('yyyy年MM月dd日').format(targetDate)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('图标: '),
                    const SizedBox(width: 8),
                    ...['🎯', '🏠', '🚗', '✈️', '📚', '💻', '🎓', '💍', '🏖️', '🐱']
                        .map((e) => GestureDetector(
                              onTap: () =>
                                  setSheetState(() => icon = e),
                              child: Container(
                                margin:
                                    const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: icon == e
                                      ? Theme.of(ctx)
                                          .colorScheme
                                          .primaryContainer
                                      : Colors.transparent,
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: Text(e, style: const TextStyle(fontSize: 22)),
                              ),
                            )),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('颜色: '),
                    const SizedBox(width: 8),
                    ...([0xFF6750A4, 0xFF4CAF50, 0xFF2196F3, 0xFFFF9800,
                          0xFFE91E63, 0xFF009688, 0xFF795548]
                        .map((c) => GestureDetector(
                              onTap: () =>
                                  setSheetState(() => colorValue = c),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Color(c),
                                  shape: BoxShape.circle,
                                  border: colorValue == c
                                      ? Border.all(
                                          color: Colors.black, width: 2.5)
                                      : null,
                                ),
                              ),
                            ))),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    if (nameCtrl.text.isEmpty ||
                        targetCtrl.text.isEmpty) return;
                    final target =
                        double.tryParse(targetCtrl.text) ?? 0;
                    final current =
                        double.tryParse(currentCtrl.text) ?? 0;
                    if (target <= 0) return;
                    final goal = SavingsGoal(
                      id: existing?.id,
                      name: nameCtrl.text,
                      targetAmount: target,
                      currentAmount: current,
                      icon: icon,
                      colorValue: colorValue,
                      targetDate: targetDate,
                      createdAt: existing?.createdAt,
                      isCompleted: current >= target ? 1 : 0,
                    );
                    Navigator.pop(ctx, goal);
                  },
                  icon: Icon(existing != null
                      ? Icons.check_rounded
                      : Icons.add_rounded),
                  label: Text(existing != null ? '保存修改' : '创建目标'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result != null) {
      if (existing != null) {
        await _db.updateGoal(result);
      } else {
        await _db.insertGoal(result);
      }
      _loadGoals();
    }
  }

  Future<void> _addToGoal(SavingsGoal goal) async {
    final ctrl = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('存入「${goal.name}」'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '金额',
            prefixText: '¥ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text);
              if (v != null && v > 0) Navigator.pop(ctx, v);
            },
            child: const Text('存入'),
          ),
        ],
      ),
    );
    if (amount != null) {
      final newCurrent = goal.currentAmount + amount;
      final isCompleted = newCurrent >= goal.targetAmount ? 1 : 0;
      await _db.updateGoal(goal.copyWith(
          currentAmount: newCurrent, isCompleted: isCompleted));
      _loadGoals();
      if (mounted && isCompleted == 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 恭喜！「${goal.name}」目标已达成！'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _deleteGoal(SavingsGoal goal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除目标'),
        content: Text('确定要删除「${goal.name}」吗？此操作不可撤销。'),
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
      await _db.deleteGoal(goal.id!);
      _loadGoals();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalTarget =
        _goals.fold(0.0, (s, g) => s + g.targetAmount);
    final totalCurrent =
        _goals.fold(0.0, (s, g) => s + g.currentAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('储蓄目标'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _addOrEditGoal(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadGoals,
              child: CustomScrollView(
                slivers: [
                  if (_goals.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Text(
                                  _currencyFormat.format(totalCurrent),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '共 ${_goals.length} 个目标 · 总目标 ${_currencyFormat.format(totalTarget)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                          color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: totalTarget > 0
                                        ? totalCurrent / totalTarget
                                        : 0,
                                    minHeight: 8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_goals.isEmpty && _completedGoals.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.savings_rounded,
                                size: 72,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              '还没有储蓄目标',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: Colors.grey.shade500),
                            ),
                            const SizedBox(height: 8),
                            FilledButton.icon(
                              onPressed: () => _addOrEditGoal(),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('创建第一个目标'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_goals.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _buildGoalCard(_goals[i]),
                          childCount: _goals.length,
                        ),
                      ),
                    ),
                  if (_completedGoals.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          '已达成 (${_completedGoals.length})',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  color: Colors.green.shade600,
                                  fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _buildGoalCard(_completedGoals[i]),
                          childCount: _completedGoals.length,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildGoalCard(SavingsGoal goal) {
    final color = Color(goal.colorValue);
    final isCompleted = goal.isCompleted == 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => isCompleted ? null : _addToGoal(goal),
        onLongPress: () => _addOrEditGoal(existing: goal),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(goal.icon, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            goal.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (isCompleted)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('✓ 已达成',
                                style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontSize: 12)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(
                            isCompleted ? Colors.green : color),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${_currencyFormat.format(goal.currentAmount)} / ${_currencyFormat.format(goal.targetAmount)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey.shade600),
                        ),
                        const Spacer(),
                        if (!isCompleted && goal.daysLeft > 0)
                          Text(
                            '剩余 ${goal.daysLeft} 天',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: goal.daysLeft < 30
                                        ? Colors.orange
                                        : Colors.grey.shade500),
                          ),
                        if (!isCompleted && goal.daysLeft <= 0)
                          Text('已过期',
                              style: TextStyle(
                                  color: Colors.red.shade400,
                                  fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon:
                    Icon(Icons.delete_outline_rounded, color: Colors.grey.shade400, size: 20),
                onPressed: () => _deleteGoal(goal),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
