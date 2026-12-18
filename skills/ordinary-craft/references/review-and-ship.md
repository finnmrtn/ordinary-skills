# Review and ship

How to judge UI code, break it with realistic data, remove layout shift, keep it fast, and sweep an app before launch.
Read this when reviewing a diff or component, when asked "is this ready?", or when a screen only looks right with demo data on a fast laptop.

## Contents

1. [Review method and report format](#1-review-method-and-report-format)
2. [Animation review standard](#2-animation-review-standard)
3. [Stress-testing with worst-case data](#3-stress-testing-with-worst-case-data)
4. [Finding and fixing layout shift](#4-finding-and-fixing-layout-shift)
5. [Performance beyond animation](#5-performance-beyond-animation)
6. [Pre-launch sweep by lane](#6-pre-launch-sweep-by-lane)
7. [Common mistakes](#7-common-mistakes)

## 1. Review method and report format

Assume the happy path was tested and nothing else was. Generated UI usually runs first try and looks fine in a screenshot, then fails under a keyboard, a thumb, a slow network or real data. "It renders" is not a pass; a mis-tappable target or a number that jitters is a regression.

### Triage order

Read the whole diff, then judge in this order. The order is the ranking: a broken interaction outranks a soft shadow, so never bury a rank-1 finding under rank-8 notes.

| # | Dimension | Passing means |
| --- | --- | --- |
| 1 | Interaction correctness | Everything works by mouse, keyboard and touch. Tab reaches it, Enter/Space activates, Escape dismisses, focus returns to the trigger. Nothing essential is hover-only. Disabled controls do not fire. |
| 2 | Accessibility floor | Hit areas >= 44x44px, icon buttons named, visible `:focus-visible`, reduced motion honored, contrast 4.5:1 body and 3:1 large text/UI in every theme, inputs >= 16px on coarse pointers. |
| 3 | Layout stability | Space reserved for async content and media, `tabular-nums` on changing figures, no weight change on hover/selected, skeletons the size of what replaces them. |
| 4 | Motion | Section 2. |
| 5 | Visual craft | Spacing from one scale, aligned edges, one primary action; type from a scale, body 60-75 characters at 1.5-1.6 leading, `text-wrap: balance` headings; one elevation system, inner radius = outer radius - padding, dark theme designed rather than inverted. |
| 6 | Component API | Only when a shared component is added: composition over boolean props, controlled and uncontrolled, hard to misuse. |
| 7 | Performance | Section 5. |
| 8 | Polish | Designed empty/error/loading states, z-index from a scale, scoped scrollbar styling only. |

### Flag on sight

These are wrong often enough that they need no deliberation.

| Pattern | Why | Fix |
| --- | --- | --- |
| `transition: all` / `transition-all` | Tweens properties nobody chose, including layout ones; theme switches ripple | Name the properties |
| Core action reachable only on hover | Touch and keyboard users never see it | Always render on coarse pointers; reveal on `:focus-within` too |
| Icon-only button without a name | Announced as "button" | `aria-label` naming the action ("Close dialog", not "icon") |
| Animated `width`/`height`/`margin`/`padding`/`top`/`left` | Layout runs every frame | `transform`/`opacity` |
| `ease-in` on an entrance, hover or press | Slow start lands exactly when the user watches for a response | `ease-out` or a strong custom curve |
| Animation on a shortcut, command palette, arrow-key navigation or any 100+/day action | Repetition turns motion into delay | Remove it |
| Dynamic number or async value with no reserved space | It will shift neighbours | `tabular-nums`, `min-width` in `ch`, sized skeleton |
| Input under 16px on a coarse pointer | iOS zooms on focus and does not zoom back | `font-size: 16px` under `(pointer: coarse)`; a width breakpoint does not count because an iPad is wide and still zooms |
| Font weight changing on hover/active/selected | Text reflows by a pixel or two | Constant weight; signal with color or background |
| List that is unbounded or can pass 200 rows, rendered directly | Every row costs DOM, style and memory | Virtualize or paginate |
| Movement with no reduced-motion path | Can cause nausea | Swap movement for opacity under `reduce` |

### Report format

Use the same shape for every review so the reader learns where to look. Verdict first; one table; no prose "before/after" lists.

```
Verdict: Blocked | Approve with changes | Ship it   (one line; name the blocker)

| Severity | Where | Before | After | Why |
| Blocking | Drawer.tsx:41 | 500ms ease-in-out | 250ms cubic-bezier(0.32, 0.72, 0, 1) | Slow start reads as lag after the tap |
| Should fix | ... |
| Nit | ... |

Verified by: what was run or viewed, and what was only inferred from code.
```

- **Blocking**: breaks an interaction or the accessibility floor, or is listed under Block in section 2. Any blocking row makes the verdict Blocked. **Should fix**: a real defect that does not exclude anyone. **Nit**: optional polish, labelled as such.
- Every row cites `file:line` and the exact current value and replacement. "Too slow" is an opinion; "500ms, should be about 250ms on a steeper curve" can be applied.
- One root cause with forty instances is one row with a count, fixed at the root.
- Re-read the cited code before filing. A finding that turns out to be by design teaches the author to ignore the next one. If nothing is wrong, say "Ship it" and stop. Invented nits spend the reader's trust.
- A review reports; it does not edit unless asked. A pre-launch sweep (section 6) applies mechanical fixes itself.

## 2. Animation review standard

Judge each animation by walking these questions in order; the first failure is the finding, and earlier questions outrank later ones.

1. **Should it animate at all?** State the purpose in one sentence: feedback, spatial continuity, state change, softening a jarring jump, explanation. "Looks nice" on a daily-use surface fails.
2. **How often is it seen?**

| Frequency | Verdict |
| --- | --- |
| 100+/day, or keyboard-triggered | None. A highlight that follows the cursor or arrow keys is instant, since a fade trails one step behind |
| Tens/day (row hover, sidebar nav) | Remove or make near-instant |
| Occasional (modal, drawer, toast, dropdown) | Standard motion |
| Rare or first-run | Room for something more elaborate |

3. **Easing.**

| Situation | Curve |
| --- | --- |
| Entering or leaving the screen | `ease-out`, preferably a strong custom curve such as `cubic-bezier(0.23, 1, 0.32, 1)`; `cubic-bezier(0.32, 0.72, 0, 1)` for sheets and drawers |
| Moving or resizing while on screen | `ease-in-out`, e.g. `cubic-bezier(0.645, 0.045, 0.355, 1)` |
| Hover, color, background, opacity | built-in `ease` |
| Constant motion (spinner, marquee, timer, hold progress) | `linear` |

   Built-in named curves are weak; if motion feels flat, strengthen the curve before touching duration. `ease-in` is acceptable only on a subtle exit of 150ms or less that is paired with an `ease-out` entrance. (A stricter position bans `ease-in` on UI entirely; use that if the project has no such exits.)

4. **Duration.** Choose the curve first, then the time; a steep curve can carry a longer duration, a weak one cannot.

| Element | Duration |
| --- | --- |
| Press, hover, color and shadow change | 100-150ms |
| Tooltip, small popover | 125-200ms |
| Dropdown, select | 150-250ms |
| Modal, drawer, toast | 200-300ms; a full-height sheet may reach 500ms on the steep sheet curve |
| Page-level transition | 300-400ms |
| Exit | 20-30% shorter than its entrance, and simpler |

   Product UI over 300ms needs a stated reason (size, distance, steep curve). Gesture springs are judged by how quickly they settle, not by a millisecond cap. Marketing one-shots get more room because they are seen rarely.

5. **Origin and physical plausibility.** Enter from `scale(0.95)` plus opacity (0.97 for small elements), never `scale(0)`, because nothing real appears from a point. Anchored surfaces scale from the trigger: `transform-origin: var(--radix-popover-content-transform-origin)` or Base UI's `var(--transform-origin)`. Press is `scale(0.97)`; hover scale stays at 1-2%. Travel 8-16px unless the element truly comes from off-screen.
6. **Interruptibility.** Anything toggled or stacked quickly (toasts, toggles, drawers, accordions) uses transitions or springs, which retarget from the current value; `@keyframes` restart from zero and jump. Motion that tracks a finger 1:1 writes a raw value, not a spring, since a spring lags. Release springs use `{ type: "spring", visualDuration: 0.5, bounce: 0 }`; default bounce to 0 and allow a little only at the end of a drag.
7. **Compositor-only.** Movement and size go through `transform`, `opacity`, `filter`, `clip-path`. Short color, background and shadow transitions on hover are fine.
8. **Accessibility.** Under `prefers-reduced-motion: reduce` keep opacity and color and drop movement; removing all feedback is itself a defect. Hover motion sits inside `@media (hover: hover) and (pointer: fine)`.
9. **Asymmetry.** Deliberate phases (a hold, a destructive confirm) are slow; the system's reply snaps. Hold-to-confirm fills with `linear` and releases fast with `ease-out`.
10. **Cohesion.** Parts of one component share duration and curve (modal and backdrop, tooltip and arrow). Exit goes back the way it came. Forward moves left, back moves right. One entrance per container: a panel that slides in does not also stagger its children.

### Additional triggers

| Flag | Fix |
| --- | --- |
| Hover scale above 2% (`hover:scale-105`), or a hover transition over 200ms | `scale(1.02)`, 100-150ms |
| `translateY` or scale on the hovered element itself | Animate a child; otherwise the hit area moves away and hover flickers |
| Per-frame CSS variable on a parent driving children's transforms | Set `transform` on the moving element; inherited variables restyle every descendant |
| `exit` prop without an `AnimatePresence` ancestor, or a presence child without `key` | The exit never plays |
| `AnimatePresence` around toggles and tabs without `initial={false}` | Resting UI animates on page load |
| Stagger with identical delay over 80ms, or total over about 400ms | 30-50ms per item (up to 80), capped by total; lead with the most important item |

On Motion: current versions hardware-accelerate both `x`/`y`/`scale` and the full `transform` string. Older `framer-motion` accelerates only the string, so check the installed version before flagging shorthands. `layout`/`layoutId` animations and animated CSS variables always run on the main thread; move predetermined motion that fires during navigation or data loading to CSS.

### Do not flag

A false flag teaches the author to skip the real ones. Leave these alone: `transform-origin: center` on a viewport-centered modal; `linear` on constant motion; built-in `ease` on hover, color and opacity; the fast `ease-out` snap-back after a hold; long durations on a one-shot marketing intro; `@keyframes` on loops or sequences that cannot be re-triggered mid-flight; Tailwind v4 `hover:` classes without a media query (the variant already includes `(hover: hover)`); bounce or pacing a design note records as deliberate.

### Preferred fixes, in order

Delete it; reduce it (shorter, smaller, fewer properties); fix the curve; fix origin and scale values; make it interruptible; move it to the compositor; make timing asymmetric; then polish (2px blur to bridge a crossfade, varied stagger). Earlier moves are cheaper and remove more risk.

### Verdict

- **Block** when any of these is present: motion on a keyboard or 100+/day action; `scale(0)` entrance; `ease-in` on an entrance, hover or press; sluggish or weak-curve motion on a primary interaction; a layout-property animation with a direct `transform` equivalent; large movement with no reduced-motion path.
- **Approve** when nothing above applies, no animation should plainly be deleted, durations and curves are inside the tables, re-triggerable motion is interruptible, and reduced motion is handled.

Report with the section 1 table (Before / After / Why per row), then group remaining commentary in this order: feel-breaking, should be removed or reduced, performance, interruptibility and timing, origin and cohesion, accessibility. When feel cannot be judged from code, say so and ask for a recording reviewed at 10% speed (DevTools Animations panel) instead of guessing.

## 3. Stress-testing with worst-case data

Demo data is chosen, usually unconsciously, to flatter the layout: names that fit, counts without separators, every optional field filled. Undo that choice one field at a time.

### Rules

1. **Plausible or schema-backed.** Each value is something a real person produces or the longest the backend accepts. `aaaaaaaa...` gets dismissed as "never happens" and proves nothing.
2. **Change data, not markup.** Inject through the same boundary the demo data uses (fixture, props, mock, API stub). Hand-editing CSS to force a break tests the edit.
3. **Go past long text.** The breaks that ship are the short name, the missing avatar, the count of exactly 1, the empty list, the translated badge.
4. **Spread failures across rows.** Row 1 long name, row 2 long email, row 3 one-letter name, because that is what real lists look like and the first rows are what is on screen.
5. **Report before fixing.** Several breaks are design decisions (truncate or wrap, hide a missing role or reserve its line).

### Process

1. **Map every rendered value**: field, source, type, limit, optional. Include counts in headers, timestamps, badge text, labels from data, avatars and the list length itself. Find limits in validation schemas, migrations, API types and `maxLength`. "No limit found" is a finding; a 50-character input saving to a 255-character column means the longer value arrives via import or API.
2. **Build one worst-case fixture** beside the demo fixture, same shape. Add separate states for **empty**, **exactly one**, and **huge** (1,000+ rows if unpaginated).
3. **Add a dev-only switch** between states (a `?data=worst` param read where the fixture is chosen, or a prototype route). Persist in the URL so a reload keeps it; gate it out of production.
4. **Look** at the real container width, then 320px, then the widest layout; at 200% zoom; in the other theme; with `dir="rtl"` if supported. State which findings were seen and which were inferred from CSS.

### Values that break things

Use `example.com` or `.test` domains so fixtures never point at a real inbox.

| Kind | Values | What they expose |
| --- | --- | --- |
| Names | `Aleksandra Wiśniewska-Kowalczyk`; `Christopher Alexander Montgomery III`; `Jo`; `J`; `Đặng Thị Ngọc Hân`; `王秀英`; `نور الهدى عبد الرحمن`; `🦊 Fox`; `  Sam   Lee `; missing | Wrapping, initials logic (suffixes, single word, emoji surrogate pairs, empty words), diacritics clipped by tight line-height, RTL, fallback |
| Unbreakable strings | `bartholomew.fitzgerald@northwind-industries-holdings.example.com`; `a@b.test`; a 100-character URL with query string; a UUID; `Q3 Board Deck — FINAL (revised) v12 [approved].pdf` | Siblings pushed off the row; end-truncation hiding the part that differs |
| Labels from data | `Senior Product Design Engineer, Platform Infrastructure`; `Invitation expired 12 days ago` in a badge; `Benachrichtigungseinstellungen`; twelve tags; one 45-character tag; empty or whitespace title; `<script>alert(1)</script>`, `&amp;`; a newline in a one-line field | Badge wrap, 30% translation growth, tag walls, zero-height rows, escaping |
| Numbers | `0`; `1`; `1284`; `1000000`; `12345678.9` as currency; `-42.5`; `0.1 + 0.2`; `142%`; `null`/`NaN`; a live `99 -> 100` | Plurals, separators, raw floats, meters past bounds, literal `undefined`, width jump |
| Collections | 0; 1; page size and page size + 1; 1,000+; one item 10x taller; duplicate names | Missing empty state, lone card, off-by-one pagination, scroll cost, stretched rows |
| Time | now; 12 days, 11 months, 3 years ago; a future date; `1970-01-01`; `23:30` at a UTC offset | "0 seconds ago", "-3 days ago", epoch shown as real, wrong day |
| Media | 404 avatar; no avatar; 4000x200 and 200x4000 images; transparent logo in the other theme; slow image | Broken-image icon, distortion, invisibility, shift |
| States | loading; API error; partial optional fields; every enum value at once; no permission; current user in the list | Skeleton mismatch, raw error text, misaligned rows, varying badge widths |

### Failure signatures

| What you see | Cause | Fix |
| --- | --- | --- |
| Avatar or icon squashed into an oval | Flex child shrinking | `flex-shrink: 0` on every fixed-size box |
| Text overflows instead of truncating | Flex/grid child defaults to `min-width: auto` | `min-width: 0` on the text column; `minmax(0, 1fr)` in grid |
| Email or URL runs past the edge | No break opportunities | `overflow-wrap: anywhere` (also shrinks min-content, which `break-word` does not) |
| Trailing menu pushed off or clipped | Middle took all the space | `min-width: 0` on the middle, `flex-shrink: 0` on the action |
| Badge wraps to two lines | Badge allowed to shrink | `white-space: nowrap; flex-shrink: 0`, and decide what yields instead |
| Avatar floats beside a three-line name | `align-items: center` on variable-height rows | `align-items: flex-start` once text can wrap |
| Wrong or garbled initials | `name.split(' ')[0][0]` | `Intl.Segmenter` graphemes, first + last word, skip suffixes, uppercase, icon fallback |
| Orphaned dash or blank line | Placeholder for a missing optional field | Omit the line, or reserve its height on purpose |
| "1 members" | Hardcoded plural | `Intl.PluralRules` |
| `1284`, `0.30000000000000004`, `NaN` | Raw number | `Intl.NumberFormat` with the user's locale; guard null |
| Translated label overflows a button | Fixed `width` | Content width plus `min-width` |
| Ellipsis with no way to read the rest | Truncation alone | `title` or tooltip, plus the full value in a detail view |
| 1,000 rows stutter | All rendered | Virtualize or paginate, and say which |

### Truncate, wrap or clamp (decide per field)

| Choice | Use for | Note |
| --- | --- | --- |
| Wrap | Text needed in full to identify the thing (names, titles in detail views) | Four lines means the column is too narrow |
| End-truncate | Secondary metadata whose start carries meaning | Always pair with a way to read it |
| Middle-truncate | Values that differ at the end: file names, long-domain emails, paths, hashes | End-truncation makes them identical |
| Clamp (`-webkit-line-clamp: 2`) | Multi-line previews in cards | Keeps card heights predictable |
| Never truncate | Numbers, amounts, dates, anything compared | Give them the room |

### Report

A table, worst first: `# | Severity | Field | Worst-case value | What happens | Fix (file:line)`. Severity is **Broken** (unreadable content, unreachable action, wrong data), **Ugly** (readable but visibly wrong) or **Fragile** (one realistic step from breaking: no limit, no fallback). Follow with "Decisions for you" (one line each, with a recommendation) and "What held up", which shows the test was real and what not to touch. After fixing, flip through every state again including demo, and keep the worst-case fixture as the regression test.

## 4. Finding and fixing layout shift

A shift is movement nothing the user did explains: data arriving, a font swapping, a banner mounting, a result landing a second after the click. Movement that happens as the user asks for it (opening an accordion, adding a row) is the interface responding and is not a finding.

### Method

1. **Slow, cold, two widths.** Throttle to Slow 4G, disable cache, test at 390px and 1440px, with scrollbars set to always visible. Most shifts never occur on a warm cache, so an unthrottled pass proves nothing.
2. **Measure, then watch.** Paste this before load (or inject it via the browser tool) and read the log:

```js
let cls = 0;
new PerformanceObserver((list) => {
  for (const e of list.getEntries()) {
    if (!e.hadRecentInput) cls += e.value;          // within 500ms of input = probably expected
    console.log(Math.round(e.startTime), e.value.toFixed(4), e.hadRecentInput ? "after input" : "",
      e.sources.map((s) => [s.node, s.previousRect.y, "->", s.currentRect.y]));
  }
  console.log("CLS", cls.toFixed(4));
}).observe({ type: "layout-shift", buffered: true });
```

   DevTools equivalents: Performance panel "Layout Shifts" track, and Rendering > "Layout Shift Regions". The API misses transforms, cross-origin iframes, boxes that grow without displacing anything, and off-screen shifts; text changing width in place is the usual miss, so watch a recording as well.
3. **Check after load**, where mis-taps happen: submit a form with errors; click every button whose label changes; let counters, prices and relative times tick; hover every tab and link; open every dialog and menu; scroll an infinite list to its end; wait past a toast, cookie notice or "new version" bar.
4. **Diagnose the cause, not the mover.** The entry names what moved; the cause is usually the thing above or beside it that changed size. Group by cause: twelve shifted rows are often one unsized avatar component.
5. **Fix at the source** (the shared component), so the final size is known before content arrives. Never hide the page until loaded, fade the jump, add `min-height: 100vh` to a wrapper, or delay render; that makes the page slower and the shift remains.
6. **Prove it**: same throttling, same widths, before and after numbers (and a recording when possible).

Rank findings **Mis-tap** (an interactive element moves while tappable), **Jump** (visible content moves unprompted), **Jitter** (small or repeated). Report per cause: where, what moved and by how much, cause, fix with `file:line`. List separately what code here cannot fix (third-party embeds, ad fill) with the mitigation.

### Causes and fixes

| You see | Cause | Fix |
| --- | --- | --- |
| Whole page nudges early; lines rebreak | Web font swaps over a fallback with different metrics | Metric-matched fallback `@font-face` (below); preload shortens the window but does not remove the reflow |
| Headings, bold or italic shift separately | Font file discovered late, or weight synthesized then swapped | `<link rel="preload" as="font" type="font/woff2" crossorigin>` for above-the-fold fonts; one variable file for all weights |
| Content jumps when an image loads | No intrinsic size | `width`/`height` attributes plus `height: auto; max-width: 100%`; store dimensions at upload for user images |
| Avatar slot 0x0 then 32x32 | Size on the image, not the slot | Size the wrapper; the fallback uses the same box |
| Video, iframe, embed grows | 300x150 default or injected content | `aspect-ratio` on the wrapper; `min-height` for embeds and ad slots; never collapse an empty slot |
| Section appears between others after load | Conditional block rendered once data arrives | Reserve its space, render on the server, or place it where it pushes nothing |
| Spinner becomes a tall list; lazy component pops in | Loading state smaller than content; `fallback={null}` | Skeleton or fallback at content size; do not lazy-load above the fold |
| Filter or sort collapses the list and refills | Data cleared during refetch | Keep previous data with a quiet pending indicator (`placeholderData: keepPreviousData`) |
| Table columns reflow | Auto table layout | `table-layout: fixed`, explicit widths, `tabular-nums` |
| Rows grow when skeleton is replaced | Skeleton bar sized to font-size, not line-height | Put bars in a box of the full line-height |
| List length or spacing changes on load | Fixed skeleton row count; separate skeleton component drifted | Count from page size or last visit; render the real component in a loading state |
| Neighbours jitter as a number ticks | Proportional digits | `font-variant-numeric: tabular-nums` |
| 9 -> 10 pushes siblings | String got longer | `min-width` in `ch` for the realistic maximum, or right-align at the row end |
| Button resizes when its label or spinner swaps | Width follows the current label | Stack all labels in one grid cell (below) |
| Text shifts when bold on hover/selected | Bold is wider | Keep weight constant; if bold is required, reserve width with a hidden bold copy (`::after { content: attr(data-text); font-weight: 600; display: block; height: 0; visibility: hidden }`) |
| 1-2px nudge on hover/focus | Border appears only in that state | Transparent border always, or `box-shadow`/`outline` |
| Submit moves when an error appears | Message inserted into flow | Reserve one line under each field |
| Toast, "Copied", banner pushes content | Rendered in flow after load | Fixed overlay, or reserve space from first paint via the server |
| Page shifts sideways about 15px | Scrollbar appears, or scroll lock removes it | `scrollbar-gutter: stable` on `html` |
| Full-height section resizes during mobile scroll | `dvh` follows the collapsing toolbar | `svh` for in-flow sections and heroes; `dvh` for app shells and overlays that should track the visible area |
| "Sign in" swaps to avatar; sidebar snaps; theme flips | State read on the client after paint | Session and layout state from a cookie on the server; theme via a blocking inline `<head>` script |
| Nothing then content; mobile layout then desktop | `if (!mounted) return null`; JS media query defaulted on the server | Server-safe version at the same size; CSS media queries for layout |
| Reader's position jumps | Content inserted above the viewport | Do not insert above the reader; show a "3 new" pill. When prepending, add the `scrollHeight` delta to `scrollTop` |

```css
/* Fallback matched to the web font. Generate the numbers from the font file
   (next/font, fontaine, Capsize); guessed values only relocate the shift. */
@font-face {
  font-family: "Brand Fallback";
  src: local("Arial");
  size-adjust: 107%; ascent-override: 90%; descent-override: 22%; line-gap-override: 0%;
}
body { font-family: "Brand", "Brand Fallback", system-ui, sans-serif; }

/* Button as wide as its longest label */
.labels { display: inline-grid; }
.labels > * { grid-area: 1 / 1; }
.labels > [aria-hidden="true"] { visibility: hidden; }

```

## 5. Performance beyond animation

Fast UI comes mostly from work not done. Prefer deleting or deferring over clever optimization.

| Area | Rule | Why | How |
| --- | --- | --- | --- |
| Long lists | Virtualize anything unbounded or able to pass 200 rows | The dev database had forty rows; the first import has ten thousand | Existing virtualizer (`@tanstack/react-virtual`, Virtuoso). The inner spacer needs `position: relative` or rows position against the wrong ancestor |
| Per-frame work | No `setState` in scroll, drag, pointer-move or rAF handlers | The subtree re-renders every 16ms | Write `ref.current.style.transform` or a motion value |
| Images above the fold | Preload the LCP image; never `loading="lazy"` on it | It should be in flight before CSS finishes | `<link rel="preload" as="image">` or one `priority` image; `priority` on all equals none |
| Images below the fold | `loading="lazy" decoding="async"` with dimensions | Keeps them from competing with critical requests | |
| Image size | Serve the size shown | A 4000px file for a 64px avatar costs bytes, decode time and memory on the weakest devices | Image component with `sizes`, or `srcset`; WebP/AVIF for photos, SVG for drawn art |
| Fonts | `woff2`, subset, only used weights, preloaded with `crossorigin`, metric-matched fallback | Late discovery reflows every line; without `crossorigin` the preload is fetched twice | Prefer one variable file; `font-synthesis: none` exposes a missing weight |
| Code splitting | Dynamic-import heavy, rarely opened UI (editor, charts, highlighter) | Every visitor pays for a screen few open | `dynamic(() => import(...), { loading: SizedSkeleton })` |
| Static content | Build blog, docs, changelog, pricing ahead of time | Per-request fetch adds latency for content that does not vary | `revalidate`; avoid `force-dynamic`, `no-store`, and reading cookies in a marketing layout |
| Input handlers | Debounce search about 300ms and abort stale requests | Out-of-order responses overwrite newer ones | `AbortController` in the effect cleanup |
| Scroll/resize | Passive listeners; no layout reads per event | Forced reflow on every event | `{ passive: true }`, throttle, `IntersectionObserver` |
| Off-screen work | Pause loops, video, canvas, polling | Battery and frame budget spent on nothing visible | `IntersectionObserver`, `visibilitychange` |
| Theme switch | Suppress transitions for the swap | Each component tweens at its own speed and the page ripples | Add a `no-transitions` class, set the theme, remove after two `requestAnimationFrame`s |
| `will-change`, blur | `will-change` only after an observed first-frame hitch, only `transform`/`opacity`/`filter`/`clip-path` | Each layer holds GPU memory; on layout properties it does nothing. Keep animated `blur()` and full-viewport `backdrop-filter` at or under 20px | |
| Waiting | Indicator for waits over 400ms, delayed about 150ms | Silence reads as broken; a flash on fast responses reads as flicker | Skeleton for content, spinner only inside a control |

Tailwind's bare `transition` is a fixed list (colors, opacity, shadow, transform), not `all`; it is acceptable on a simple hover, but name properties when you know them. `transition-transform` covers `translate`, `scale` and `rotate`; mix others with `transition-[opacity,scale]`.

Find main-thread stalls without extra tooling as below. Measure against a production build; CPU throttling models a slow processor, not a weak GPU or small memory budget, so frame-rate claims need a mid-range phone over remote debugging.

```js
new PerformanceObserver((l) => l.getEntries().forEach((e) =>
  console.log("long frame", Math.round(e.duration), e.scripts?.map((s) => s.sourceURL))))
  .observe({ type: "long-animation-frame", buffered: true });   // fall back to "longtask"
```

## 6. Pre-launch sweep by lane

The sweep covers the whole app, an inch deep, and leaves it safe to ship. Bias toward applying fixes: most items are one attribute, declaration or meta tag.

### Ground rules

- **Run every lane**, even if asked only about speed; skip marketing only when no public routes exist, and say so.
- **Defects, not taste.** A finding names what breaks and for whom. Redesign ideas go on the human list for after launch.
- **Apply what a diff can fix; ask when a fix changes a decision** (removing an animation, changing a CTA, restructuring markup, deleting a route).
- **Never invent a value**: theme colors, descriptions, OG images, header height, real copy. Read it from the project or put it on the human list.
- **Gate, do not delete** dev tools and scratch routes; deletion is the owner's call.
- **Use the project's tokens and styling system**; a parallel scale added during a sweep is a regression.
- **Respect documented trade-offs** (note, do not "fix"), and **never claim hardware behavior from code or emulation**.

### Process

1. **Recon**: stack and styling, root layout and `<head>`, global CSS, theme mechanism, tokens, product versus marketing routes, scratch routes, every overlay/form/long list/animated surface, every data-driven view (each has loading, empty, error and full branches; a missing branch is the finding), and where dev tooling mounts.
2. **Sweep** each lane. Use a grep that ignores `.gitignore` filters scoped to source. High-yield patterns: `transition: all|transition-all`, `ease-in`, `scale(0)`, `outline: none|outline-none`, `onClick` on non-buttons, `autoFocus`, `100vh|h-screen`, `user-scalable|maximum-scale`, `font-size: 1[0-5]px`, `z-index: 9`, `<img` without dimensions, `localStorage` inside `useEffect`, `console.log|debugger`, `TODO|FIXME`, `lorem|example.com|localhost`, `force-dynamic`.
3. **Vet** every hit at its `file:line`; drop anything by design or exempt (`100vh` on a desktop-only admin tool, `console.error` in an error boundary).
4. **Severity**: stop at the first yes.
   - Excludes a group outright (keyboard, screen reader, low vision, motion-sensitive, touch)? **Blocker.**
   - A typical user hits it in the first session on any device? **Blocker.**
   - Leaks secrets, debug output, dev tools or fake content? **Blocker.**
   - Invisible on the dev machine but visible on another device, theme, network or data state? **Should fix.**
   - Otherwise **Polish.**
5. **Fix order**: blockers (accessibility first, leaks second), then the global baseline, then per-component fixes grouped by file, then polish if the diff is still reviewable. Minimal edits, no reformatting. Anything larger than a few lines (a focus trap, virtualizing a table, a designed dark theme) goes on the human list.
6. **Verify**: run typecheck and build; report commands and results verbatim.

### Global baseline

Merge into existing root rules; never add a second viewport tag or global stylesheet. One change here resolves dozens of instances.

```html
<html lang="en">  <!-- the content's real language -->
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, interactive-widget=resizes-content">
<meta name="theme-color" media="(prefers-color-scheme: light)" content="...">  <!-- header background, read from tokens -->
<meta name="theme-color" media="(prefers-color-scheme: dark)" content="...">
```

```css
html {
  -webkit-text-size-adjust: 100%;
  -webkit-tap-highlight-color: transparent;   /* every control now needs its own :active */
  font-synthesis: none;
  color-scheme: light dark;                   /* only the schemes actually designed */
}
:focus-visible { outline: 2px solid var(--strongest-neutral); outline-offset: 2px; }
@media (pointer: coarse) { input, textarea, select { font-size: 16px; } }
button, a, input, select, textarea, [role="button"] { touch-action: manipulation; }
button, [role="button"] { user-select: none; -webkit-user-select: none; }   /* never on body */
h1, h2, h3 { text-wrap: balance; }
p { text-wrap: pretty; }
[id] { scroll-margin-top: var(--header-height); }
@media (prefers-reduced-motion: no-preference) { html { scroll-behavior: smooth; } }
.no-transitions, .no-transitions * { transition: none !important; }
```

Two structural gates complete it. **Hover**: every `:hover` rule inside `@media (hover: hover) and (pointer: fine)` (built into Tailwind v4; `future.hoverOnlyWhenSupported` in v3). **Reduced motion**: swap movement for opacity at the token or keyframe level, and set `<MotionConfig reducedMotion="user">` (its default is `never`). Do not use a blanket `* { animation: none !important }`; it removes the fades that confirm something happened. `viewport-fit=cover` is what makes `env(safe-area-inset-*)` non-zero. `interactive-widget=resizes-content` makes Android Chrome shrink the layout viewport for the keyboard; iOS Safari ignores it, so a bottom composer there needs `visualViewport` handling and a real-device check.

In the tables below, **B** = blocker, **S** = should fix, **P** = polish (defaults; the severity tree overrides). "Human" marks what code cannot settle.

### A. Accessibility

| Check | Fix | Sev |
| --- | --- | --- |
| Icon buttons named | `aria-label` naming the action; `aria-hidden` on icons beside visible text | B |
| `div`/`span` with `onClick` | `<button type="button">`; navigation is `<a href>`. A bare `<button>` in a form submits | B |
| `outline: none` without replacement | `:focus-visible` ring in a neutral color; if clipped by `overflow: hidden`, use negative `outline-offset` | B |
| Label not tied to input; placeholder as label | `for`/`id` or wrap; `aria-label` on label-less search fields | B |
| Hand-rolled modal | Project's dialog primitive or `<dialog>.showModal()`: focus in, trapped, Escape closes, focus restored, background `inert`. Building a trap from scratch: Human | B |
| Closed drawer/panel still tabbable (`opacity: 0`, off-screen translate) | `inert` or `visibility: hidden` (`transition: visibility 0s 200ms` keeps the exit) | B |
| Error shown by color only | Color + icon + text beside the field, `aria-invalid`, `aria-describedby` | B |
| Movement without reduced-motion path | Fade instead of slide/scale; no autoplay video; loops paused on a representative frame via negative `animation-delay` | B large / S |
| Contrast in each theme | Measure text against its nearest opaque background; adjust lightness only, keeping hue and chroma. Placeholder text is not exempt; do not dim disabled text with `opacity` | B body / S |
| Images and decoration | Informative `alt`; `alt=""` or `aria-hidden` for decoration; `role="img"` + label on code-built illustrations | S |
| Visual order differs from DOM (`order`, `row-reverse`, positive `tabindex`) | Reorder markup | S |
| Structure | One `<h1>`, no skipped levels, `<main>`, `lang`, title updated on client navigation, skip link before long nav | S |
| Silent async result | `role="status" aria-live="polite"` (exists before the message) or `role="alert"` | S |
| Focus lost after deleting the focused row | Move focus to the next row or heading | S |

Human: complete the main flow with keyboard only; listen to each main screen with a screen reader.

### B. Performance

Apply section 5. Sweep-specific defaults:

| Check | Fix | Sev |
| --- | --- | --- |
| Media without reserved space | `width`/`height` or `aspect-ratio`; sized parent for fill-mode images | B |
| Layout-property animation on a frequent interaction | `scale()` for size, `translate()` for position, `grid-template-rows: 0fr -> 1fr` or a clip for auto height, pseudo-element opacity for shadow | B frequent / S |
| Unbounded list; `setState` per frame | Virtualize when simple, otherwise Human; ref write or motion value | B |
| `transition: all`; fonts not preloaded or extra weights; hero not preloaded; oversized images; heavy imports in the root layout; content routes dynamic; undebounced search; theme toggle rippling; blur over 20px; per-frame CSS variable on a parent | Section 5 | S |

Human: profile on a mid-range phone; run Lighthouse against the production build and read LCP and CLS.

### C. Mobile

| Check | Fix | Sev |
| --- | --- | --- |
| `user-scalable=no`, `maximum-scale=1` | Remove; they exist to hide input zoom, so fix the input | B |
| Input under 16px on touch | 16px under `(pointer: coarse)` (`text-base pointer-fine:text-sm`). Add `inputmode`, `autocapitalize="none"`, `enterkeyhint` while there | B |
| Ungated hover | Hover gate; press feedback through `:active` | S |
| Hit area under 44px | `::before` with negative `inset` on a `position: relative` control; areas must not overlap | S |
| No press feedback | `:active { transform: scale(0.97) }` over 150ms; never below 0.95 | S |
| `100vh`, `h-screen` | `100dvh` for app shells and bottom-pinned UI, `100svh` for heroes | S |
| Fixed bars ignore safe areas | `padding-bottom: env(safe-area-inset-bottom)` plus `viewport-fit=cover` | S |
| Scroll chaining / pull-to-refresh in app UI | `overscroll-behavior: none` on the root of an app shell, `contain` on inner scrollers; never `preventDefault` in `touchmove` | S |
| Gesture surface without `touch-action` | Carousel `pan-y`, vertical sheet handle `pan-x`, free 2D drag `none`; prefer `scroll-snap` over JS carousels | S |
| Autoplay video; `autoFocus` on touch | `muted playsinline`, no autoplay under reduced motion; focus in an effect only when `(pointer: coarse)` does not match, since it opens the keyboard unasked | S |
| Horizontal page scroll | Fix the overflowing element (`overflow-wrap`, `overflow-x: auto` on tables and `pre`, no `100vw`); `overflow-x: hidden` on `body` hides it and breaks sticky | S |

Human: on a phone a few years old, check input zoom, sticky hover, safe areas, the keyboard over a bottom composer, overscroll and landscape. None of these reproduce in emulation.

### D. Forms

Sweep auth and checkout first, since they cost most when broken.

| Check | Fix | Sev |
| --- | --- | --- |
| Submit can fire twice | `disabled` while pending, label says what is happening, width held stable, re-enabled in `finally` | B |
| Inputs outside a `<form>` | `<form onSubmit>` so Enter, password managers and the mobile return key work; `type="button"` on Cancel; Cmd/Ctrl+Enter submits textareas | B auth / S |
| Failed submit silent or clears fields | Check `response.ok`; keep values, re-enable, say what happened and what to do | B |
| Validation on first keystroke | Validate on blur or submit; after an error shows, revalidate on change (`mode: "onTouched"`, `reValidateMode: "onChange"`) | S |
| Errors only in a summary; vague text | Under the field, naming the fix ("Use at least 8 characters"); focus the first invalid field after submit | S |
| Wrong `type`/`autocomplete` | `email`, `tel`, `current-password`, `new-password`, `one-time-code` + `inputmode="numeric"`; `spellcheck="false"` on slugs and keys; never `autocomplete="off"` on identity fields | S |
| Destructive action fires immediately | Confirmation dialog whose button names the outcome, or an undo window; not `window.confirm`. Adding one where no pattern exists: Human | S / B irreversible |
| Checkbox/radio text that does not toggle; icon as a sibling of a borderless input | Wrap control and text in one `<label>`; position the icon over the real input with `pointer-events: none` and padding on the input | S |

Human: per critical form, submit offline, double-click the pay button and count requests, use autofill and a password manager.

### E. Stability and states

| Check | Fix | Sev |
| --- | --- | --- |
| Empty list renders nothing or "No items" | Headline + one line + the action that creates the first item, sized like the filled state; search-empty says what was searched and offers to clear. Branch is code; missing copy: Human | B first-run / S |
| Failed request renders nothing, spins forever, or says only "Something went wrong" | What happened plus a specific recovery (retry, a working link); styled error and 404 routes | B |
| Waits over 400ms with no indicator; spinner collapsing a page; state corrected after paint; changing numbers; late banners | Section 5 waiting rule, skeleton matching the loaded box, section 4 fixes; client-only state via a lazy `useState` initializer | S |
| Ad hoc `z-index` | Move strays onto the existing scale; without one, fix provable collisions only and note the rest | S |
| User strings with no overflow handling | Section 3 signatures | S |
| Decorative overlay eats clicks | `pointer-events: none` | S |
| Optimistic update without rollback | Restore the previous value on failure and say so | S |

Human: sign up with a fresh account and view every screen before adding data; click through offline; hard-refresh each route with a saved theme and collapsed sidebar; stack modal + dropdown + tooltip + toast.

### F. Motion

Ship-check subset of section 2: only what reads as broken or slow on product routes. Retiming for taste waits until after launch.

| Check | Fix | Sev |
| --- | --- | --- |
| Animation on keyboard or high-frequency action | Remove. Ask before removing anything that is not plainly a mistake | B if it delays input / S |
| `ease-in` entrance; durations of 400ms+; `scale(0)`; popover scaling from center | Section 2 values | S |
| `@keyframes` on toggled UI | Transition on a state attribute | S |
| Paired elements (modal and backdrop) with different timing; entrance with no exit | Same duration and curve; presence wrapper with an exit of about 150ms, opacity plus a small nudge | S |
| Resting elements animate on load | `initial={false}`; not on a real first-run entrance | S |

Human: open and close each drawer, menu and accordion as fast as possible; watch first frames on a mid-range phone.

### G. Theming

First establish the case: single theme (run rows 1 and 7 only), two reachable themes (all rows), or dead dark classes with no way to activate (row 2, then 7).

| Check | Fix | Sev |
| --- | --- | --- |
| Single-theme app declaring the wrong `color-scheme` (or none) | Declare exactly the designed scheme so native controls and scrollbars match | S |
| Half-built dark mode reachable by OS setting or toggle | Finish it or make it unreachable: Human, with both options | B |
| Text unreadable in the second theme | Check every pair twice; on a dark surface neutral body text wants OKLCH lightness of 0.85 or more | B body |
| Hardcoded hex, `bg-white`, `fill="#000"` | Existing semantic token; `currentColor` in icons; no scattered per-component dark overrides. Raster logo with baked text: Human | S |
| Shadow-only edges vanish on dark | Dark value at the token: a single ring such as `0 0 0 1px rgb(255 255 255 / 0.08)` | S |
| Images, diagrams, embeds (code blocks, payment and auth widgets) stay light | Per-scheme asset via `<picture>` or theme class; pass the resolved theme to the widget. Missing asset: Human | S |
| Browser chrome | `theme-color` per scheme, legible `::selection`, autofill background override on dark forms | P |

Human: visit every route, overlay, empty and error state in the other theme; toggle with a modal open.

### H. Content and leftovers

| Check | Fix | Sev |
| --- | --- | --- |
| Placeholder content: lorem, "John Doe", `href="#"`, framework default title or favicon, placeholder image hosts | Remove or wire up; real copy: Human | B public |
| Fabricated proof: invented testimonials, customer counts, logo walls, compliance badges | Trace each claim to a source in the repo; with none, remove or flag. Never reword a false claim. Human confirms what is real | B |
| Dev tools mounted in production (inspectors, control panels, query devtools, debug overlays) | Gate on the dev environment with a dynamic import inside the gate; a static import still ships the bytes. Check that panel-driven defaults are the approved values | B |
| Scratch routes reachable (`/lab`, `/test`, `/playground`, `/debug`) | `notFound()` in production, plus robots disallow as a second layer | B |
| Debug output | Remove `console.log`, `debugger`, rendered `JSON.stringify`; keep `console.error` in catch and boundaries | B if user data / S |
| Secrets or dev URLs in client code (`localhost`, public-prefixed env names containing `SECRET`, key-shaped literals, tracked `.env`) | Report file and variable name, never the value; say at the top of the report that rotation is urgent | B |
| Vague labels ("Submit", "OK", "Click here") | Name the outcome from the handler when obvious; otherwise flag. Sentence case | S |
| Faux bold or italic | `font-synthesis: none`, then list weights used but not loaded | S |
| Commented-out code, `.only`, `@ts-ignore`, stale `TODO` | Delete dead code. Read each TODO: one on an auth, payment or deletion path is reported verbatim | S |
| Typography characters: `...`, straight quotes, uppercase typed in markup | `…`, curly quotes, `text-transform` in CSS; leave code and identifiers alone | P |

Human: read every word on public pages; click every header and footer link.

### I. Marketing and SEO

| Check | Fix | Sev |
| --- | --- | --- |
| Route without title/description; same title everywhere | Title template and per-route metadata from the `<h1>` and existing copy; set the metadata base URL or OG paths resolve to localhost | B |
| No link preview; default favicon, no touch icon | OG image at 1200x630 and `summary_large_image`; product icons. Missing assets: Human | S / B for share-driven launches |
| Leftover `Disallow: /` or `noindex`; sitemap missing or listing scratch routes; no canonical | Fix `robots` and `sitemap` | B if de-indexed / S |
| Scroll-triggered reveals on every section, scroll hijacking, auto-advancing carousel | Ask before removing. Fix outright: content stuck at `opacity: 0` when the observer never fires, and a carousel with no pause control | S |
| Hero shifts or overflows | Fonts and image preloaded with dimensions, `min-height: 100svh`, balanced headline checked at 375px | S |
| Submenu content mounted only on hover | Keep it in the DOM, hidden; reveal on click and focus | S |
| "Sign up" shown to signed-in users | Resolve the CTA on the client so the page stays static | S |
| Conversion path: dead CTA links, page prices differing from billing config, test-mode payment links, forms posting nowhere | State both values and ask which is right | B |
| Analytics missing, duplicated or render-blocking | One snippet in the root layout with `async`/`defer`. Whether a consent banner is required: Human | S |

Human: open the production URL in a private window over cellular; paste it into chat apps and check previews; complete the purchase flow in live mode.

### Sweep report

1. **Verdict**: **Ship** (no open blockers, baseline in place, remainder on the lists) or **Not yet** with each blocker in one line. A leaked secret is stated above the verdict.
2. **Findings**: one table per lane with findings, in order A to I, using the section 1 columns plus **Status** (Fixed / Open and why). A clean lane gets one line.
3. **Needs a device** and **Needs a human**: two lists. Each device item says exactly what to do and what to look for; each human item gives the reason and the exact change you would make if told to.
4. **Verification**: commands run and their output. If something failed or could not run, say so.

A short diff on an app already in good shape is a valid result.

## 7. Common mistakes

- [ ] Verdict buried under nits, polish ranked above a broken interaction, or findings without `file:line` and exact before/after values.
- [ ] Inventing findings to look thorough, or filing an exempt pattern (centered modal origin, `linear` spinner, gated Tailwind v4 hover).
- [ ] Approving motion on a keyboard-triggered or all-day action because the animation itself is well made.
- [ ] Fixing a sluggish animation by shortening it when the curve is what is weak.
- [ ] Stress-testing with gibberish instead of plausible or schema-limit values, or stopping at long strings and skipping 0, 1, missing, and huge.
- [ ] Forcing a break by editing markup or CSS rather than changing the data.
- [ ] Truncating without a way to read the full value, or end-truncating strings that differ at the end.
- [ ] Testing layout shift unthrottled, with a warm cache, or only at load and never after interaction.
- [ ] Masking a shift with a fade, a delay, or a hidden page instead of reserving the final size.
- [ ] Blaming the element that moved rather than the one above it that changed size.
- [ ] Skeletons sized to font-size, with a fixed row count, or built as a separate component that drifts from the real one.
- [ ] Declaring mobile, screen-reader or frame-rate behavior verified from code or device emulation.
- [ ] Inventing copy, colors, metrics or testimonials during a sweep, or deleting scratch routes and tools instead of gating them.
- [ ] Writing a sixty-row report for things a one-line edit would have fixed, or redesigning during a ship check.
