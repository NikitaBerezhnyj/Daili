import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

/// The chosen first day of the week, 0 for Sunday; null follows the language.
class FirstDayNotifier extends Notifier<int?> {
  static const _key = 'first_day';

  @override
  int? build() => ref.read(sharedPrefsProvider).getInt(_key);

  Future<void> set(int? day) async {
    state = day;
    final prefs = ref.read(sharedPrefsProvider);
    await (day == null ? prefs.remove(_key) : prefs.setInt(_key, day));
  }
}

final firstDayProvider = NotifierProvider<FirstDayNotifier, int?>(
  FirstDayNotifier.new,
);
