---
name: Daili
description: A personal calendar that puts the next important date first. Only what differs from the Kolo system.
colors:
  seed: "#006A63"
  category-violet: "#6750A4"
  category-slate: "#47617A"
  category-rose: "#9C4A6B"
  category-amber: "#8B5000"
  category-green: "#3B6939"
  category-brick: "#9A4530"
---

# Design System: Daili

The system is [Kolo's](https://github.com/NikitaBerezhnyj/kolo-core/blob/main/DESIGN.md): surfaces, type, shapes, spacing and components come from `kolo_app`. This file lists only what is Daili's own.

## Accent and mark

Seed `#006A63` (teal). Mark: `Icons.event_note_rounded`.

## Category colors

A category's color is user data. It goes through `ColorScheme.fromSeed` (`categoryScheme()`, `stripeColor()`) and paints only marks that belong to an event: row stripes, Month dots, chip avatars (`primary`) and multi-day bands (`primaryContainer`). Without a category: `outline`. The palette has no teal, so a category never reads as app chrome.

## Own components

**Next date card** (Home). A `Card` with the title, one `displayLarge` count of days in the accent ("сьогодні" and "завтра" as words), the date with the years for an anniversary, and the reminder line. The only display-sized number on the screen.

**Upcoming row.** A `ListTile` in a `KoloSection`: title over date, the countdown trailing in two fixed columns.

**Event and task rows** (`core/widgets/rows.dart`). Text of events and tasks starts on one keyline: time column (44dp, 64dp with a 12-hour clock) + 8 + 4dp category stripe + 12. Widths next to text use `scaled()`, so the keyline holds at large text sizes. A done task is struck through.

**Month grid.** 68dp week rows of 32dp day discs: today filled with `primary`, the selected day with `secondaryContainer`, days outside the month faded. Up to three marks under a day: a dot per single-day event, a ring for open tasks. A multi-day event is a band across its days, never dots.

**Day timeline.** 64dp per hour from 07:00 or the earliest event. Overlapping events split the width into columns. Blocks are card-toned with `KoloRadius.mark` and the category stripe; today has an accent now-line. A timed task is an outlined block on the page ground with its round checkbox, so it never reads as an event; in lists it keeps the time column and puts the checkbox where an event has its stripe. Tapping an empty hour adds at that hour.

**Reminder editor.** A bottom sheet: title, content, then remove on the left and Cancel and Done on the right. The amount is a large number in the themed field between two round tonal steps (5 for minutes, 1 for hours and days); the keyboard opens only when it is tapped. A segmented button picks the unit, and the sentence they add up to stands under them. In the form a reminder is a row with a pencil.
