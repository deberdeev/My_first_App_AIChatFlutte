import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:my_first_app/providers/app_settings_provider.dart';
import 'package:my_first_app/providers/analytics_provider.dart';
import 'package:my_first_app/providers/chat_provider.dart';
import 'package:my_first_app/screens/home_screen.dart';
import 'package:my_first_app/screens/settings_screen.dart';
import 'package:my_first_app/screens/stats_screen.dart';
import 'package:my_first_app/screens/expenses_chart_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettingsProvider()..load()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()..load()),
        ChangeNotifierProxyProvider2<AppSettingsProvider, AnalyticsProvider, ChatProvider>(
          create: (_) => ChatProvider(),
          update: (_, settings, analytics, chat) => chat!..bind(settings, analytics),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AIChatFlutter',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const _MainShell(),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    SettingsScreen(),
    StatsScreen(),
    ExpensesChartScreen(),
  ];

  final _titles = const [
    'Главная',
    'Настройки',
    'Статистика токенов',
    'График расходов',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Главная'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Настройки'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Статистика'),
          NavigationDestination(icon: Icon(Icons.show_chart), label: 'График'),
        ],
        onDestinationSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}


