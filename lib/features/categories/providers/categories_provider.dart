import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../data/categories_repository.dart';

final categoriesRepositoryProvider = Provider(
  (ref) => CategoriesRepository(ref.watch(databaseProvider)),
);

final categoriesProvider = StreamProvider(
  (ref) => ref.watch(categoriesRepositoryProvider).watchAll(),
);
