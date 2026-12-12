import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const tabular = [FontFeature.tabularFigures()];

// Android scales font sizes non-linearly, so widths follow the factor applied to body text, not scale(width).
double scaled(BuildContext context, double width) => width * MediaQuery.textScalerOf(context).scale(14) / 14;

// Events and tasks share one text keyline: time column + gap + category stripe + gap.
double timeWidth(BuildContext context) => scaled(context, 44);
double leadWidth(BuildContext context) => timeWidth(context) + 24;

String localeTag(BuildContext context) => Localizations.localeOf(context).toLanguageTag();

String dayLabel(BuildContext context, DateTime date) => DateFormat('EEE, d MMMM', localeTag(context)).format(date);

String timeLabel(BuildContext context, TimeOfDay time) => MaterialLocalizations.of(context)
    .formatTimeOfDay(time, alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));

String capitalized(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

final _categorySchemes = <(Color, Brightness), ColorScheme>{};

// Category colors are user data; deriving a scheme from each keeps them in tune with light and dark themes.
ColorScheme categoryScheme(BuildContext context, Color seed) {
  final brightness = Theme.of(context).brightness;
  return _categorySchemes.putIfAbsent(
    (seed, brightness),
    () => ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
  );
}

Color stripeColor(BuildContext context, Color? category) =>
    category == null ? Theme.of(context).colorScheme.outline : categoryScheme(context, category).primary;

class SubHeader extends StatelessWidget {
  const SubHeader(this.label, {super.key, this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.title, required this.stripe, this.start, this.subtitle, this.onTap});

  final String title;
  final Color stripe;
  final TimeOfDay? start;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final start = this.start;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: timeWidth(context),
                child: start == null
                    ? null
                    : Text(timeLabel(context, start), style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabular)),
              ),
              const SizedBox(width: 8),
              Container(width: 4, decoration: BoxDecoration(color: stripe, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.bodyLarge),
                    if (subtitle != null)
                      Text(subtitle!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabular)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.title, required this.done, required this.onToggle, this.subtitle});

  final String title;
  final bool done;
  final VoidCallback onToggle;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return MergeSemantics(
      child: InkWell(
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: leadWidth(context),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Checkbox(
                      value: done,
                      onChanged: (_) => onToggle(),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.bodyLarge?.copyWith(
                          color: done ? scheme.onSurfaceVariant : null,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (subtitle != null) Text(subtitle!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AddRow extends StatelessWidget {
  const AddRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SizedBox(width: leadWidth(context), child: Align(alignment: AlignmentDirectional.centerStart, child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 4),
                child: Icon(Icons.add_rounded, color: color),
              ))),
              Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
