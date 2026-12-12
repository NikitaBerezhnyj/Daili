import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Invalidated when the app comes back, so a night in the background does not
/// leave it on yesterday.
final todayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});
