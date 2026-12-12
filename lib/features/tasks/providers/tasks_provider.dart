import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../data/tasks_repository.dart';

final tasksRepositoryProvider = Provider(
  (ref) => TasksRepository(ref.watch(databaseProvider)),
);

final tasksProvider = StreamProvider(
  (ref) => ref.watch(tasksRepositoryProvider).watchAll(),
);
