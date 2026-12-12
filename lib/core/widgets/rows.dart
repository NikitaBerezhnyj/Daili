import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

import '../utils/format.dart';
import 'text_scale.dart';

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
        padding: const EdgeInsets.symmetric(horizontal: KoloSpace.md, vertical: KoloSpace.sm),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: timeWidth(context),
                child: start == null
                    ? null
                    : Text(
                        timeLabel(context, start),
                        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: koloTabularFigures),
                      ),
              ),
              const SizedBox(width: KoloSpace.sm),
              Container(width: 4, decoration: BoxDecoration(color: stripe, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.bodyLarge),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: koloTabularFigures),
                      ),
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
            padding: const EdgeInsets.symmetric(horizontal: KoloSpace.md, vertical: KoloSpace.xs),
            child: Row(
              children: [
                SizedBox(
                  width: leadWidth(context),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Checkbox(
                      shape: const CircleBorder(),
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
    final color = context.koloColors.accent;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: KoloSpace.md),
          child: Row(
            children: [
              SizedBox(
                width: leadWidth(context),
                child: Align(alignment: AlignmentDirectional.centerStart, child: Icon(Icons.add_rounded, color: color)),
              ),
              Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
