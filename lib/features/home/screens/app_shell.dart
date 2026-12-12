import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../demo/demo_calendar.dart';
import '../../../l10n/app_localizations.dart';
import '../../day/screens/day_screen.dart';
import '../../month/screens/month_screen.dart';
import 'home_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _index = 0;
  late final DateTime _today = DateUtils.dateOnly(DateTime.now());
  late final _calendar = DemoCalendar(_today);
  late DateTime _day = _today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return KoloTabShell(
      selectedIndex: _index,
      onSelected: (i) => setState(() => _index = i),
      tabs: [
        (icon: Icons.home_rounded, label: l.navHome, screen: const HomeScreen()),
        (
          icon: Icons.calendar_month_rounded,
          label: l.navMonth,
          screen: MonthScreen(
            calendar: _calendar,
            onOpenDay: (d) => setState(() {
              _day = d;
              _index = 2;
            }),
          ),
        ),
        (
          icon: Icons.view_day_rounded,
          label: l.navDay,
          screen: DayScreen(calendar: _calendar, day: _day, onDayChanged: (d) => setState(() => _day = d)),
        ),
      ],
    );
  }
}
