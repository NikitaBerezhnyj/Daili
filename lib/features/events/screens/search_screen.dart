import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kolo_app/kolo_app.dart';

import '../../../core/providers/today_provider.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/calendar_view.dart';
import '../../../core/widgets/category_color.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/search.dart';
import 'event_form_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    Widget hint(String text) =>
        KoloEmptyState(icon: Icons.search_rounded, title: text);

    return Scaffold(
      appBar: KoloAppBar(
        content: TextField(
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: Theme.of(context).textTheme.titleMedium,
          decoration: InputDecoration(
            hintText: l.searchHint,
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
        actions: [
          if (_query.text.isNotEmpty)
            IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              icon: const Icon(Icons.close_rounded),
              onPressed: _query.clear,
            ),
        ],
      ),
      body: CalendarView(
        builder: (data) {
          if (_query.text.trim().isEmpty) return hint(l.searchStart);
          final found = searchByTitle(data.events, _query.text, today);
          if (found.isEmpty) return hint(l.searchNothing);
          final date = DateFormat.yMMMEd(localeTag(context));
          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
              vertical: KoloSpace.sm,
            ),
            children: [
              KoloSection(
                children: [
                  for (final o in found)
                    ListTile(
                      leading: Icon(
                        Icons.circle,
                        size: 16,
                        color: stripeColor(context, data.colorOf(o.event)),
                      ),
                      title: Text(o.event.title),
                      subtitle: Text(
                        [
                          date.format(o.date),
                          if (o.years case final years?) l.yearsCount(years),
                        ].join(' · '),
                      ),
                      onTap: () => openEventForm(context, occurrence: o),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
