import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../data/events_repository.dart';

final eventsRepositoryProvider = Provider(
  (ref) => EventsRepository(ref.watch(databaseProvider)),
);

final eventsProvider = StreamProvider(
  (ref) => ref.watch(eventsRepositoryProvider).watchAll(),
);
