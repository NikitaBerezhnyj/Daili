import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/providers/today_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../day/screens/day_screen.dart';
import '../../month/screens/month_screen.dart';
import 'home_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(todayProvider),
  );
  var _index = 0;
  late DateTime _day = ref.read(todayProvider);

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return KoloTabShell(
      selectedIndex: _index,
      onSelected: (i) => setState(() => _index = i),
      tabs: [
        (
          icon: Icons.home_rounded,
          label: l.navHome,
          screen: const HomeScreen(),
        ),
        (
          icon: Icons.calendar_month_rounded,
          label: l.navMonth,
          screen: MonthScreen(
            onOpenDay: (d) => setState(() {
              _day = d;
              _index = 2;
            }),
          ),
        ),
        (
          icon: Icons.view_day_rounded,
          label: l.navDay,
          screen: DayScreen(
            day: _day,
            onDayChanged: (d) => setState(() => _day = d),
          ),
        ),
      ],
    );
  }
}
