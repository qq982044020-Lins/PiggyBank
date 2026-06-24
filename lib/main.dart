import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'screens/home_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/transaction_screen.dart';
import 'screens/fire_screen.dart';
import 'screens/networth_screen.dart';
import 'utils/theme.dart';
import 'providers/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;
  runApp(const PiggyBankApp());
}

class PiggyBankApp extends StatelessWidget {
  const PiggyBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'PiggyBank',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SavingsScreen(),
    TransactionScreen(),
    FireScreen(),
    NetWorthScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          indicatorColor: Theme.of(context).colorScheme.primaryContainer,
          height: 65,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_rounded),
              selectedIcon: Icon(Icons.dashboard_rounded, fill: 1),
              label: '总览',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_rounded),
              selectedIcon: Icon(Icons.savings_rounded, fill: 1),
              label: '目标',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_rounded),
              selectedIcon: Icon(Icons.swap_horiz_rounded, fill: 1),
              label: '账单',
            ),
            NavigationDestination(
              icon: Icon(Icons.trending_up_rounded),
              selectedIcon: Icon(Icons.trending_up_rounded, fill: 1),
              label: 'FIRE',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_rounded),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded, fill: 1),
              label: '净值',
            ),
          ],
        ),
      ),
    );
  }
}
