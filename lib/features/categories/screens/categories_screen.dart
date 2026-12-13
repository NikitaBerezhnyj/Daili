import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/widgets/category_color.dart';
import '../../../l10n/app_localizations.dart';
import '../providers/categories_provider.dart';
import '../widgets/category_sheet.dart';

/// The way into the categories from the settings.
class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context) => KoloSection(
    children: [
      ListTile(
        title: Text(AppLocalizations.of(context).categories),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()),
        ),
      ),
    ],
  );
}

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final side = koloSidePadding(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: KoloAppBar(title: l.categories),
      body: KoloAsyncView(
        value: ref.watch(categoriesProvider),
        loading: const KoloListSkeleton(),
        onRetry: () => ref.invalidate(categoriesProvider),
        data: (categories) => categories.isEmpty
            ? KoloEmptyState(
                icon: Icons.label_outline_rounded,
                title: l.noCategories,
              )
            : ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: side,
                  vertical: KoloSpace.sm,
                ),
                children: [
                  KoloSection(
                    children: [
                      for (final c in categories)
                        ListTile(
                          leading: Icon(
                            Icons.circle,
                            color: categoryScheme(
                              context,
                              Color(c.color),
                            ).primary,
                          ),
                          title: Text(c.name),
                          trailing: const Icon(Icons.edit_rounded),
                          onTap: () => openCategorySheet(context, category: c),
                        ),
                    ],
                  ),
                ],
              ),
      ),
      bottomNavigationBar: KoloBottomAction(
        label: l.addCategory,
        icon: Icons.add_rounded,
        onPressed: () => openCategorySheet(context),
      ),
    );
  }
}
