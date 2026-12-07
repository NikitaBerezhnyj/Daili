---
name: Daili
description: A personal calendar that puts the next important date first.
colors:
  primary: "#006A63"
  on-primary: "#FFFFFF"
  primary-container: "#9DF2E8"
  on-primary-container: "#00504A"
  secondary-container: "#CCE8E4"
  on-secondary-container: "#324B48"
  tertiary: "#47617A"
  surface: "#F4FBF9"
  surface-container: "#E9EFED"
  on-surface: "#161D1C"
  on-surface-variant: "#3F4947"
  outline-variant: "#BEC9C6"
  primary-dark: "#81D5CC"
  primary-container-dark: "#00504A"
  on-primary-container-dark: "#9DF2E8"
  tertiary-dark: "#AFC9E7"
  surface-dark: "#0E1514"
  surface-container-dark: "#1A2120"
  on-surface-dark: "#DDE4E2"
  on-surface-variant-dark: "#BEC9C6"
typography:
  headline-medium:
    fontFamily: "Roboto, sans-serif"
    fontSize: "28px"
    fontWeight: 400
    lineHeight: "36px"
  headline-small:
    fontFamily: "Roboto, sans-serif"
    fontSize: "24px"
    fontWeight: 400
    lineHeight: "32px"
  title-large:
    fontFamily: "Roboto, sans-serif"
    fontSize: "22px"
    fontWeight: 400
    lineHeight: "28px"
  title-medium:
    fontFamily: "Roboto, sans-serif"
    fontSize: "16px"
    fontWeight: 500
    lineHeight: "24px"
    letterSpacing: "0.15px"
  body-large:
    fontFamily: "Roboto, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: "24px"
    letterSpacing: "0.5px"
  body-medium:
    fontFamily: "Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: "20px"
    letterSpacing: "0.25px"
  body-small:
    fontFamily: "Roboto, sans-serif"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: "16px"
    letterSpacing: "0.4px"
  label-large:
    fontFamily: "Roboto, sans-serif"
    fontSize: "14px"
    fontWeight: 500
    lineHeight: "20px"
    letterSpacing: "0.1px"
rounded:
  stripe: "2px"
  fab: "16px"
  hero: "28px"
  full: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  2xl: "24px"
  3xl: "32px"
components:
  next-card:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.on-primary-container}"
    typography: "{typography.headline-medium}"
    rounded: "{rounded.hero}"
    padding: "20px"
  upcoming-row:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-large}"
    padding: "8px 16px"
  event-row:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-large}"
    padding: "8px 16px"
  event-stripe:
    backgroundColor: "{colors.primary}"
    rounded: "{rounded.stripe}"
    width: "4px"
  event-stripe-secondary:
    backgroundColor: "{colors.tertiary}"
    rounded: "{rounded.stripe}"
    width: "4px"
  task-row:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    typography: "{typography.body-large}"
    padding: "4px 16px"
    height: "48px"
  section-header-today:
    textColor: "{colors.primary}"
    typography: "{typography.title-medium}"
    padding: "24px 16px 8px"
  section-subheader:
    textColor: "{colors.on-surface-variant}"
    typography: "{typography.label-large}"
    padding: "16px 16px 4px"
  fab:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.on-primary-container}"
    rounded: "{rounded.fab}"
    size: "56px"
  navigation-bar:
    backgroundColor: "{colors.surface-container}"
    textColor: "{colors.on-surface-variant}"
    typography: "{typography.label-large}"
    height: "80px"
  navigation-indicator:
    backgroundColor: "{colors.secondary-container}"
    rounded: "{rounded.full}"
  button-tonal:
    backgroundColor: "{colors.secondary-container}"
    textColor: "{colors.on-secondary-container}"
    typography: "{typography.label-large}"
    rounded: "{rounded.full}"
    height: "40px"
  button-text:
    textColor: "{colors.primary}"
    typography: "{typography.label-large}"
    rounded: "{rounded.full}"
    height: "40px"
---

# Design System: Daili

## Overview

**Creative North Star: "The Teal Sibling"**

Daili is stock Material 3, deliberately. It shares one visual family with Bloody, Journi and Pedali: system Roboto on the M3 type scale, color roles generated from a single seed, tonal surfaces instead of drawn shadows, Material Icons Rounded. What makes it Daili and not a sibling is only the seed (teal `#006A63`) and one composition habit: the next important date sits at the top as a large tonal card with a day countdown, and everything else is plain list rows under it.

Density is calm and phone-first. One accent mass per screen (the hero card), everything else is text on surface with a shared keyline. Light and dark are equal citizens; both come from the same `ColorScheme.fromSeed` call, nothing is hand-tuned per mode.

**Key Characteristics:**
- One seed color, M3 tonalSpot roles, light and dark generated together.
- System Roboto on the unmodified M3 type scale; no custom faces, no custom sizes.
- One hero surface per screen: `primaryContainer`, 28px corners, tappable as a whole.
- Lists are flat rows on the surface, aligned to a shared text keyline.
- Times and countdowns set in tabular figures.
- Built-in `Icons.*_rounded` only.

## Colors

A single cool teal voice over near-neutral, faintly teal-tinted surfaces; every value is a tonalSpot role from seed `#006A63`, never a hand-picked hex.

### Primary
- **Daili Teal** (primary): the today header, the default event stripe, checked checkboxes, text buttons, the empty-state icon. In dark mode it lifts to the T80 tone (primary-dark).
- **Seafoam Container** (primary-container): the hero "next date" card and the FAB. Its text is on-primary-container; secondary lines on the card use that same color at 80% alpha, never a different hue.

### Secondary
- **Mist Teal** (secondary-container): the navigation bar's active indicator and the tonal button. Never used as a card fill.

### Tertiary
- **Slate Blue** (tertiary): the second event-category stripe. It is the only non-teal hue on screen and only ever appears as a 4px stripe.

### Neutral
- **Teal Paper** (surface / surface-dark): the page. Lists sit directly on it.
- **Shaded Paper** (surface-container): the navigation bar.
- **Ink** (on-surface): titles of events, tasks and upcoming dates.
- **Graphite Teal** (on-surface-variant): all secondary text: dates, time ranges, counts, sub-headers, done tasks.

### Named Rules
**The One Seed Rule.** Every color comes from `ColorScheme.fromSeed(seedColor: Color(0xFF006A63))` and is read through `Theme.of(context).colorScheme`. No hex literals in widgets; a new color need is answered by an existing role.

**The One Container Rule.** `primaryContainer` fills one surface per screen (the hero card) plus the FAB. A second filled card on the same screen dilutes the "next thing" signal.

## Typography

**Display Font:** Roboto (system, via Flutter's default Material typography)
**Body Font:** Roboto (system)

**Character:** Neutral, legible, familiar Android type; hierarchy comes from M3 roles and color, not from weight tricks or custom faces.

### Hierarchy
- **Headline Medium** (400, 28/36): the hero card title, the event name as the user typed it.
- **Headline Small** (400, 24/32): empty-state title.
- **Title Large** (400, 22/28): the hero countdown line ("Через 3 дні · чт, 10 грудня").
- **Title Medium** (500, 16/24): the "Сьогодні · date" section header, in primary.
- **Body Large** (400, 16/24): row titles, the anniversary line on the hero card, empty-state body.
- **Body Medium** (400, 14/20): event start times, upcoming countdowns, the reminder line.
- **Body Small** (400, 12/16): row metadata (time range, place, original date), the today counters.
- **Label Large** (500, 14/20): sub-headers ("Не виконано раніше", "План дня"), buttons, navigation labels.

### Named Rules
**The Stock Scale Rule.** Use `Theme.of(context).textTheme` roles with `copyWith` for color only (plus decoration for done tasks). No custom font sizes, no custom font family.

**The Tabular Figures Rule.** Any time of day, time range or day countdown uses `FontFeature.tabularFigures()` so columns of numbers do not shimmer.

## Layout

Single column, phone first, inside a `CustomScrollView` under a pinned, left-aligned `SliverAppBar` (no scroll-under tint). Horizontal page margin is 16px everywhere; the empty state alone uses 32px. Vertical rhythm steps in 4/8/16/24: 24px above a section header, 16px above a sub-header, 8px between rows. The list ends with 96px of bottom space so the FAB never covers the last row.

**The Shared Keyline Rule.** Event and task text start on one vertical line: time column (44px) + 8px + 4px stripe + 12px gap. Tasks reserve the same lead width for the checkbox. Widths that sit next to text scale by the factor Android applies to 14px body text (`textScaler.scale(14) / 14`), not linearly, so the keyline holds at 130% font scale. Upcoming-row countdowns use the same scaling for their number (28px) and unit (48px) columns.

## Elevation & Depth

Flat and tonal. Depth is conveyed by container tone (surface, surface-container, primary-container), never by drawn shadows. The app bar has `scrolledUnderElevation: 0`. The only shadow on screen is the FAB's stock M3 elevation, which comes from the component, not from the system.

### Named Rules
**The No Drawn Shadow Rule.** No `BoxShadow`, no custom `elevation` values. If something needs to stand out, give it a container role.

## Shapes

M3 shape scale, used sparingly. The hero card uses extra-large corners (28px) with `Clip.antiAlias` so its ink ripple follows the curve. Event category stripes are 4px wide with 2px rounded ends. The FAB, buttons, checkboxes and navigation indicator keep their stock M3 shapes. Rows have no borders, no dividers and no corner treatment.

## Components

### Buttons
- **Shape:** stock M3 stadium (fully rounded).
- **Tonal (FilledButton.tonalIcon):** secondary-container fill; the empty state's single call to action ("Додати першу дату").
- **Text (TextButton.icon):** primary text; used for the "Показати всі (N)" expand toggle with an expand-more/less rounded icon.
- **States:** stock M3 ripple and state layers; no custom hover or press styling.

### Cards / Containers
- **Corner Style:** 28px (hero only).
- **Background:** primary-container.
- **Shadow Strategy:** none; see Elevation.
- **Border:** none.
- **Internal Padding:** 20px; outer inset 16px sides, 4px top, 8px bottom.

### Navigation
- **NavigationBar** with three destinations (Головна, Місяць, День), rounded icons, stock M3 pill indicator in secondary-container, labels always shown.
- **FAB** "+" (`Icons.add_rounded`) bottom-end, stock M3 primary-container, with a tooltip.
- **Top app bar:** the app mark (`Icons.event_note_rounded`, primary) and title "Daili" left-aligned, search as a trailing icon button with a tooltip.

### Next Card (signature)
The whole card is one tap target (InkWell inside Material). Title in headline-medium, chevron at the top-end, countdown line in title-large, an optional anniversary line, then a 16px gap and a bell icon (18px) with the reminder text. All text is on-primary-container; secondary lines use it at 80% alpha.

### Upcoming Row
A stock `ListTile`: title (one line, ellipsis) over the date and optional years; the trailing countdown is a right-aligned tabular number plus a unit word in fixed, text-scale-aware columns, or the short "сьогодні"/"завтра" word. Shows two rows below the hero, expands with a 250ms `easeOutCubic` size animation.

### Event Row
Start time (body-medium, tabular, on-surface-variant) in the keyline column, a 4px full-height category stripe (primary, or tertiary for the secondary category), then title (body-large) over time range and place (body-small, tabular).

### Task Row
Minimum height 48px, the whole row toggles the checkbox (merged semantics). Done tasks drop to on-surface-variant with a line-through. Carried-over tasks show their original date in body-small.

### Section Headers
The day header is title-medium in primary with a body-small counter aligned on the baseline at the end. Sub-headers are label-large in on-surface-variant.

## Do's and Don'ts

### Do:
- **Do** take every color from the seed-generated `colorScheme`, in both light and dark.
- **Do** use `Icons.*_rounded` from the built-in Material Icons for every icon.
- **Do** align event and task text to the shared keyline, scaling lead widths by `textScaler.scale(14) / 14`.
- **Do** set times and countdowns in tabular figures.
- **Do** give every icon-only control a tooltip.
- **Do** keep the hero card to one per screen, in primary-container with 28px corners.

### Don't:
- **Don't** add `BoxShadow` or custom elevation; use a container tone.
- **Don't** add an icon package or mix in outlined/sharp icon variants.
- **Don't** set a custom font family or font size outside the M3 text theme.
- **Don't** introduce hex colors outside the seed; a sibling app's accent (red, blue, orange) never appears in Daili.
- **Don't** put dividers or borders between list rows; spacing and the keyline carry the structure.
