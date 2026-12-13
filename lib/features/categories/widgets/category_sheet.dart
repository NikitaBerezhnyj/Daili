import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/constants/category_colors.dart';
import '../../../core/widgets/category_color.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/category.dart';
import '../providers/categories_provider.dart';

Future<void> openCategorySheet(BuildContext context, {Category? category}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CategorySheet(category),
  );
}

class _CategorySheet extends ConsumerStatefulWidget {
  const _CategorySheet(this.category);

  final Category? category;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet> {
  late final _name = TextEditingController(text: widget.category?.name);
  late int _color = widget.category?.color ?? categoryColors.first;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    await ref
        .read(categoriesRepositoryProvider)
        .save(Category(id: widget.category?.id, name: name, color: _color));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final repository = ref.read(categoriesRepositoryProvider);
    final id = widget.category!.id!;
    final count = await repository.eventCount(id);
    if (!mounted) return;
    final confirmed = await showKoloConfirm(
      context,
      title: l.deleteCategoryTitle,
      message: count == 0 ? null : l.deleteCategoryMessage(count),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed) return;
    await repository.delete(id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isNew = widget.category == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        KoloSpace.md,
        0,
        KoloSpace.md,
        KoloSpace.md +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isNew ? l.newCategory : l.editCategory,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: KoloSpace.sm),
          TextField(
            controller: _name,
            autofocus: isNew,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(hintText: l.categoryName),
          ),
          const SizedBox(height: KoloSpace.sm),
          Wrap(
            children: [
              for (final (i, color) in categoryColors.indexed)
                IconButton(
                  tooltip: l.colorNumber(i + 1),
                  isSelected: _color == color,
                  iconSize: 32,
                  color: categoryScheme(context, Color(color)).primary,
                  icon: const Icon(Icons.circle),
                  selectedIcon: const Icon(Icons.check_circle_rounded),
                  onPressed: () => setState(() => _color = color),
                ),
            ],
          ),
          const SizedBox(height: KoloSpace.md),
          Row(
            children: [
              if (!isNew)
                IconButton(
                  tooltip: l.delete,
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_rounded),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(KoloLocalizations.of(context).cancel),
              ),
              const SizedBox(width: KoloSpace.sm),
              FilledButton(
                onPressed: _name.text.trim().isEmpty ? null : _save,
                child: Text(isNew ? l.add : l.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
