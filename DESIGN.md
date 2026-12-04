# MyFinance — Design System (`DESIGN.md`)

> Reading this as: Personal Finance Mobile App for Indonesian daily users, in a calm editorial-ledger visual language.
>
> Dial: ENERGY 1 / RHYTHM 2 / MOTION 1

## Identity & Character

MyFinance is a personal cashflow, budget, and savings tracker. The visual tone is calm, legible, and grounded in warm paper (`#F4F1EA`) paired with deep ink navy (`#172033`) and a single deliberate gold accent (`#E8B85C`) — avoiding neon gradients, decorative emojis, or generic SaaS clutter.

## Color Palette (R-29, R-25)

### Core & Surface
- **Light Background:** `#F4F1EA` (Warm Cream)
- **Light Surface (Card):** `#FFFFFF`
- **Light Input Surface:** `#F4F1EA`
- **Dark Background:** `#0F1522` (Deep Night)
- **Dark Surface (Card):** `#182131`
- **Dark Input Surface:** `#202A3A`
- **Primary Brand (Ink Navy):** `#172033`
- **Deliberate Accent (Gold):** `#E8B85C`

### Typography Contrast (WCAG AA >= 4.5:1)
- **Light Primary Text:** `#172033`
- **Light Muted Text:** `#525B6C` (contrast >= 6.4:1 on `#FFFFFF` and >= 5.7:1 on `#F4F1EA`)
- **Dark Primary Text:** `#FFFFFF`
- **Dark Muted Text:** `#B4BDCC` (contrast >= 8.4:1 on `#182131`)
- **On Navy Card (`#172033`) Muted Text:** `#C8D0DE` (contrast >= 9.6:1 on `#172033`)

### Semantic Status Colors (Contrast-Safe)
- **Income / Success:** `#1F6E43` (light mode) / `#6FD49B` (dark mode)
- **Expense / Danger:** `#C23B3B` (light mode) / `#F08A8A` (dark mode)
- **Warning:** `#9A5B00` (light mode) / `#F5B759` (dark mode)

## Border Radius Scale (R-11)
- **Small (`10px`):** Badges, small icon boxes, progress bars
- **Medium (`14px`):** Form inputs, filter chips, action buttons, quick-action tiles
- **Large (`20px`):** Standard content cards, empty/error state cards, modals
- **Hero (`24px`):** Primary balance / cashflow summary card

## Elevation & Shadows (R-12)
- Cards sit flat on the canvas (`elevation: 0`, no default `BoxShadow`), separated by surface contrast and `1px` subtle borders where needed (`Colors.white10` in dark mode).
- Only floating controls (`FloatingActionButton`) and modal overlays (`AlertDialog`, `ModalBottomSheet`) carry elevation.

## Accessibility & Responsiveness (R-03, R-26, R-27, R-32, R-39)
- Minimum touch target: `48x48dp` (`>= 44px`) for all interactive controls.
- All interactive controls use `InkWell`, `IconButton`, `TextButton`, or `ElevatedButton` (never bare `GestureDetector` without semantics/focus).
- Every icon-only button provides a `tooltip` / semantic label.
- Async screens implement explicit Loading, Empty (with next action), and Error (with retry) states.
