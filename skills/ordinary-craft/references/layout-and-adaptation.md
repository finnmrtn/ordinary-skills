# Layout that survives, and adapting to another context

Covers making a layout hold when it is resized, zoomed, translated or mirrored, and reworking a design for a different context (phone, tablet, desktop, print, email).
Read it when building responsive structure, when a layout breaks at some width or language, or when asked to make something "work on mobile" or "work on desktop". Hierarchy and the spacing ladder are in `foundations.md`; touch behaviour and safe-area details are in `components-and-interaction.md`.

## Contents

1. [Structure rules](#1-structure-rules)
2. [Mirroring and translation](#2-mirroring-and-translation)
3. [Breakpoints and containers](#3-breakpoints-and-containers)
4. [Edges, bleeds and hidden content](#4-edges-bleeds-and-hidden-content)
5. [Adapting to another context](#5-adapting-to-another-context)
6. [Input method is not screen size](#6-input-method-is-not-screen-size)
7. [Verifying](#7-verifying)
8. [Detect and fix](#8-detect-and-fix)
9. [Common mistakes](#9-common-mistakes)

---

A finding in this area needs a failure that can be shown: a clip, an overlap, a broken mirror, a misread group. A value that merely differs from the numbers here is not a finding. Where the project has a spacing scale or density system, use its tokens; the numbers below are starting points for projects that have none.

## 1. Structure rules

- **The gap between groups is at least twice the gap within one.** 8px inside a field group means 16px or more between groups. With equal gaps everywhere, people add lines to compensate, and the lines add noise without fixing the grouping.
- **Controls must look different from content.** Every interactive element gets a fill, a border, an underline or a consistent zone such as a toolbar. An action styled like the sentence beside it is missed. The reverse also holds: a static badge shaped like the buttons next to it collects dead clicks.
- **A small set of shared edges.** Pick the alignment edges for a view and put everything on them. Each level of nesting indents by one spacing step (16px is a workable default), the same step every time. Three slightly different leading edges in one column is the most common stray.
- **Order by importance, and keep DOM order equal to visual order.** The thing the user came for sits near the top and the leading edge; in a row, identity leads and metadata and actions trail. Do not reorder with `order`, `row-reverse` or grid placement, because keyboard and screen-reader order follow the source.
- **More than three secondary actions go behind a menu.** Prefer a short view that links deeper over one long view that shows everything.
- **Borderless controls need more room than bordered ones.** Nothing marks where one borderless target ends, so the space is the boundary: about 12px between adjacent bordered or filled controls, about 24px between the visible glyphs of text or icon buttons, 24px or more between unrelated groups. Compact layouts can go lower as long as hit areas never overlap.

## 2. Mirroring and translation

Write anything direction-dependent as leading and trailing, so the layout mirrors under `dir="rtl"` without a second stylesheet.

| Physical | Logical |
|---|---|
| `margin-left`, `padding-right` | `margin-inline-start`, `padding-inline-end` |
| `left: 0` | `inset-inline-start: 0` |
| `text-align: left` | `text-align: start` |
| `border-right` | `border-inline-end` |
| `float: left` | `float: inline-start` |
| `border-top-left-radius` | `border-start-start-radius` |
| Tailwind `ml-4 pr-6 text-left` | `ms-4 pe-6 text-start` |

- Flex rows and grid columns follow the inline direction and mirror by themselves. `translateX`, `background-position` and anything hand-placed with `left` or `right` do not, and have no logical form: give them a `[dir="rtl"]` override.
- Keep physical `left` and `right` for physical geometry. Safe-area insets are physical, so pair each physical side with its own inset and override it in RTL.
- Sequences that encode progress (star ratings, steppers, progress bars) mirror: they fill from the leading edge. Digits inside a number never reverse.
- **Translated text grows, and short strings grow proportionally most.** A one-word button label is the riskiest thing on the screen. Size text containers with `max-width` and `min-height`, never a fixed width or height, and let button rows wrap. Test with pseudo-localisation and one long-string language such as German.

```css
.button     { padding-inline: 16px; max-width: 100%; }       /* the label sets the size */
.button-row { display: flex; flex-wrap: wrap; gap: 12px; }   /* and the row can wrap */
```

## 3. Breakpoints and containers

- **Break where the content stops fitting, not at a device preset.** Hold the expanded layout until a sidebar squeezes the text below a readable measure or a grid column drops below a usable width, then collapse. Start narrow, widen until it breaks, put the breakpoint there. Three usually suffice.
- **Write base styles for the narrow case and add with `min-width`.** Desktop-first `max-width` rules make the small screen undo work.
- **Components adapt to their container, pages to the viewport.** A reusable card with a viewport media query breaks the moment it is placed in a narrow sidebar.

```css
.card-list { container-type: inline-size; }
@container (width < 400px) { .card { grid-template-columns: 1fr; } }
```

- A container query styles descendants, never the container itself. `container-type: inline-size` adds size containment, so a shrink-to-fit box (a flex item with no width, an inline-block, an absolutely positioned element) collapses to zero: give it a definite width.
- Use `clamp()` for values that should scale between two bounds without a breakpoint.
- Test the smallest and largest supported widths first; the middle rarely holds surprises.

## 4. Edges, bleeds and hidden content

- **Content bleeds, controls float.** Backgrounds and media run to the viewport edge. Text and controls stay inside the layout margins and safe areas.
- **Full-width buttons sit inside the margins**, about 16px inline on a phone. A button glued to three edges reads as system chrome and clips against rounded corners and gesture zones.
- **Sticky chrome needs scroll padding.** Set `scroll-padding-block-start` to the sticky header's height, or anchored targets and focused fields land underneath it.
- **Everything off screen or collapsed needs a visible cue.** A row of cards that ends exactly at the container edge looks complete, and nobody scrolls it: let the next item peek 16 to 32px. A collapsed section names what it hides ("Show 12 more results", not "More").
- **A truncated value the user needs has a route to the full text**: an expand control, a detail view, or a tooltip that also opens on keyboard focus. A hover-only `title` does not count.
- **Never park a critical action where resize, zoom or the keyboard can clip it.** Keep it in normal flow or in stable chrome: a sticky footer with safe-area padding, or the top of the view. A modal taller than the viewport gets `max-height: 100dvh`, a scrolling body, and its action row outside the scroll area.

```css
/* a constrained article with full-bleed media */
.article { display: grid; grid-template-columns: 1fr min(65ch, calc(100% - 48px)) 1fr; }
.article > * { grid-column: 2; }
.article > .full-bleed { grid-column: 1 / -1; }

/* a horizontal scroller whose next card peeks 24px */
.scroller { display: flex; gap: 12px; overflow-x: auto; padding-inline: 24px;
            scroll-padding-inline: 24px; scroll-snap-type: x mandatory; }
.scroller > * { flex: 0 0 calc(100% - 12px); scroll-snap-align: start; }
```

## 5. Adapting to another context

Adapting is rethinking the experience for the new context, not scaling the old one. First write down three things: what the source design assumed (large screen, mouse, fast connection, a seated user), what the target changes (device, input, size and orientation, connection, attention, platform expectations), and what therefore will not fit, will not work, or will feel foreign.

| Target | Layout | Interaction | Content and navigation |
|---|---|---|---|
| Phone, from desktop | One column; stack what sat side by side; full-width components | Nothing hover-dependent; controls in thumb reach, primary action low; bottom sheet in place of a dropdown or centred dialog | Progressive disclosure; primary content first, secondary in tabs or accordions; shorter copy; bottom navigation or a drawer; a visible way back |
| Tablet | Two columns, list plus detail, side panel for secondary content; respond to orientation | Both touch and pointer; touch-sized targets at higher density than a phone | Navigation drawer or compact rail |
| Desktop, from phone | Use the width: several panels at once, persistent side navigation, a max-width so it does not stretch across a 4K display | Hover for extra information, keyboard shortcuts, context menus, drag and drop, multi-select with Shift and Cmd | Show more up front; tables with real columns; less disclosure |
| Print | Page breaks at logical points; margins; no navigation, footer or controls | None | Expand what was collapsed; print full URLs; add title, date and page numbers; charts that survive greyscale |
| Email | Single column, about 600px, table layout, inline styles | Large obvious buttons; no hover; link out to the app for anything complex | The one thing the reader should do, near the top |

Rules that hold across all of them:

- **Keep the information architecture the same in every context.** The same sections under the same names, arranged differently. A user who learned the product on one device should not have to relearn it on another.
- **Do not hide core functionality on the small screen.** If it matters, make it work there. `display: none` also still downloads what it hides.
- **Follow the platform's conventions** for the target: a phone user expects phone patterns, not a shrunken desktop.
- **A table on a phone becomes a list of cards**, each row a card with its column labels, or it scrolls horizontally inside its own container with the first column pinned. Never let the page itself scroll sideways.
- **Navigation in three stages** is usually enough: drawer or bottom bar on a phone, compact horizontal on a tablet, full with labels on desktop.
- **Images adapt in resolution and in crop.** `srcset` with `w` descriptors plus `sizes` lets the browser choose a file by display width and pixel density; `<picture>` with `media` sources swaps the composition when a wide crop fails in a tall slot.
- **Do not assume a small screen means a weak connection or a large one a fast machine.** Lazy-load what is off screen in every context.

## 6. Input method is not screen size

A laptop can have a touchscreen and a tablet a keyboard. Decide by capability, not width.

```css
@media (pointer: coarse) { .button { min-block-size: 44px; } }           /* fingers */
@media (hover: hover) and (pointer: fine) { .row:hover { background: var(--hover); } }
```

Nothing essential is reachable only by hover. On touch, a `:hover` rule fires on tap and sticks, so gate every hover style.

## 7. Verifying

- With a browser: every supported width, 320px, 200% zoom, landscape on a phone, and the RTL mirror (`document.documentElement.dir = "rtl"`).
- Without one: read for logical properties in place of physical ones, container and media queries against the supported widths, and DOM order against visual order. Report every check that could not be run as not verified.
- **Custom controls need a gesture test, not a width test.** A before-and-after slider, a drag surface or a scrollable strip can pass every layout check and still refuse to drag on iOS. For each one: perform its main gesture to completion with the target input; then swipe along the page's scroll axis across it and confirm the page scrolls without activating it, and that a drag started on it along its own axis moves the control and not the page. Neither failure throws an error.
- **Say what produced the evidence**: a resized viewport, synthesised touch through a browser tool, which engine (Chromium is not Safari), or a physical device. Screenshots and resized viewports verify layout, never a gesture. Name what stayed untested; unreachable hardware is a reported gap, not a reason to stop.
- Emulation misses real touch, weak CPUs, font rendering and the on-screen keyboard. One real iPhone and one inexpensive Android phone find most of what emulators hide.

## 8. Detect and fix

| Pattern in the code | Fix |
|---|---|
| A `1fr` grid track or a flex child holding long text or a wide table, overflowing | `minmax(0, 1fr)` on the track; `min-width: 0` on the flex child |
| `width: 100vw` | `width: 100%`; `100vw` includes the scrollbar and causes horizontal scroll on desktop |
| `height: 100vh` on a full-height mobile pane | `100dvh`. The on-screen keyboard resizes only the visual viewport, so keep the bottom action in stable chrome |
| A fixed `height` on a box that holds text | `min-height`, or `max-height` with `overflow-y: auto` |
| A fixed `width` on a button or label container | padding plus `max-width: 100%` |
| `@media (max-width: ...)` inside a reusable component | `@container` on the component's parent |
| `container-type: inline-size` on a shrink-to-fit element | give it a definite width |
| `env(safe-area-inset-*)` with no `viewport-fit=cover` in the viewport meta | add it, or the insets resolve to 0 |
| Logical inset properties combined with a physical safe-area inset | physical `left`/`right` with the matching inset, plus a `[dir="rtl"]` override |
| `float: left`, `translateX` or `background-position: left` on mirrored UI | `float: inline-start`; a `[dir="rtl"]` override for the other two |
| Sticky header with no `scroll-padding-block-start` | set it to the header height |
| `order`, `row-reverse` or grid placement moving content out of source order | reorder the DOM |

## 9. Common mistakes

- [ ] Equal gaps everywhere, with separator lines added to make up for it.
- [ ] An action that looks like body text, or a static badge that looks like a button.
- [ ] Physical `left`/`right` properties in a product that will be translated.
- [ ] Fixed widths or heights on anything that holds text.
- [ ] Breakpoints taken from a device list instead of from where the content breaks.
- [ ] A viewport media query inside a reusable component.
- [ ] A scroller or collapsed section with no cue that more exists.
- [ ] Truncated text with no way to read the whole value by keyboard or touch.
- [ ] A primary action that the keyboard, zoom or a short viewport can cover.
- [ ] "Mobile version" made by shrinking the desktop layout, or core features hidden on small screens.
- [ ] Different section names or structure between phone and desktop.
- [ ] Hover-only functionality, or hover styles not gated to hover-capable fine pointers.
- [ ] The page scrolling sideways because a table or code block is too wide.
- [ ] A custom slider or drag surface checked by screenshot only.
- [ ] A claim that something "works on mobile" with no statement of what it was tested on.
