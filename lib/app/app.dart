import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../demo/demo_calendar.dart';
import '../features/day/day_screen.dart';
import '../features/home/home_screen.dart';
import '../features/month/month_screen.dart';
import '../features/tasks/add_sheet.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class DailiApp extends StatelessWidget {
  const DailiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _Shell(),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  var _index = 0;
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final _calendar = DemoCalendar(_today);
  late DateTime _day = _today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: switch (_index) {
        0 => const HomeScreen(),
        1 => MonthScreen(
            calendar: _calendar,
            onOpenDay: (d) => setState(() {
              _day = d;
              _index = 2;
            }),
          ),
        _ => DayScreen(calendar: _calendar, day: _day, onDayChanged: (d) => setState(() => _day = d)),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: l.add,
        onPressed: () => openAddSheet(context, day: _index == 2 ? _day : _today),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_rounded),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_rounded),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: l.navMonth,
          ),
          NavigationDestination(
            icon: const Icon(Icons.view_day_rounded),
            selectedIcon: const Icon(Icons.view_day_rounded),
            label: l.navDay,
          ),
        ],
      ),
    );
  }
}
