# Typography

Covers how text is chosen, loaded, sized, spaced, wrapped, truncated and finished on the web, plus the accessibility floors under all of it.
Read it when picking or pairing typefaces, building a type scale, or reviewing any screen where text sets badly (jittering digits, ragged headlines, overflowing strings, weak links, faint or tiny copy).

## Contents

1. [Ground rules](#1-ground-rules)
2. [Typefaces and pairing](#2-typefaces-and-pairing)
3. [Formats and loading](#3-formats-and-loading)
4. [Variable fonts and OpenType](#4-variable-fonts-and-opentype)
5. [Numerals](#5-numerals)
6. [Scale](#6-scale)
7. [Leading, tracking, weight](#7-leading-tracking-weight)
8. [Spacing between text roles](#8-spacing-between-text-roles)
9. [Line length, wrapping, alignment](#9-line-length-wrapping-alignment)
10. [Truncation](#10-truncation)
11. [Characters, casing, language](#11-characters-casing-language)
12. [Rendering polish](#12-rendering-polish)
13. [Accessibility floors](#13-accessibility-floors)
14. [Tailwind mapping](#14-tailwind-mapping)
15. [Symptom table](#15-symptom-table)
16. [Common mistakes](#16-common-mistakes)

## 1. Ground rules

- **Treat each text role separately.** A table cell, a hero headline, a form hint and an article paragraph need different size, leading, tracking and wrap settings. One global recipe is wrong for most of them.
- **Write fixes in the project's styling idiom.** Detect Tailwind, plain CSS, CSS Modules or CSS-in-JS first and stay in it; a type fix never justifies a second styling system. Section 14 translates every declaration.
- **A fix is not a redesign.** Wrapping, numerals, underlines, smoothing and floors all work inside the existing family. Change or add a typeface only when that is the task, and never add a commercial font on your own initiative, because licensing and bytes are the owner's decision.
- **Smallest diff.** Do not restructure markup for typography unless the fix needs an element (an animated underline, an expandable truncation).
- **When reviewing,** check the roles actually rendered (body, headings, labels, live numbers, inputs), report only real problems with the corrected declaration, and skip rules the code already follows.

## 2. Typefaces and pairing

### How many

| Count | When |
| --- | --- |
| 1 sans | Always acceptable. Size, weight and color carry the hierarchy. |
| 1 sans + 1 mono | Default for product UI and docs. Mono is for machine values only: code, IDs, keys, terminal output. |
| + 1 heading face | Only when the brand register calls for that voice. Restrict it to display and section titles in one weight; keep it out of controls, tables, badges and body, where it hurts scanning. |
| 3 | Ceiling. Marketing pages get more latitude than app UI. |

Every extra face, weight and size weakens the distinctions the others draw. Never pair two near-identical sans-serifs; it reads as a mistake, not a choice.

### Choosing

- **Start from the system font** (`font-family: system-ui, sans-serif`) when no brand face is specified. It already has optical sizing, size-aware tracking and platform legibility tuning, and costs zero bytes. A brand face needs a reason and a fallback stack with similar proportions, for example `"Graphik", "Helvetica Neue", Arial, sans-serif`.
- **Category sets the tone before the specific font does.** Sans for interfaces (holds at small sizes), serif for long reading and editorial voice, mono where columns must align, display faces only large, script almost never.
- **Match the optical cut to the size.** Families often ship Text, Display and larger cuts of one design. Text cuts have sturdier strokes and looser fit for paragraph sizes; Display cuts have fine contrast that only resolves large. Pick by rendered size, not by the name.
- **Requirements for a UI face:** tabular figures, a real ellipsis glyph, and the weights you use as real masters. If the face lacks tabular figures, set aligned numbers in the mono.

### Why equal sizes look unequal

`font-size` sets the em box, not the visible letter. A face with a tall x-height looks larger than one with a short x-height at the same value. Consequences:

- After pairing, compare faces at their assigned sizes and retune until the heading clearly leads. A small-x-height display face can look barely bigger than the body under it.
- Mono usually looks larger than the sans next to it. Start at `0.875em` to `0.92em` and adjust by eye, or equalize x-heights with `font-size-adjust`.
- When swapping a UI face under an existing scale, `font-size-adjust: <old face x-height / em>` on `:root` keeps apparent size constant so the scale and control heights survive. Example: `0.546` preserves Inter's apparent size.
- Fallback fonts with different metrics shift layout when the web font swaps in; see loading below.

### Picking a UI weight for a new face

Render the same string at body size in 400, 500 and 600 and choose the one that reads solid without looking bold; on a variable font the answer is often between 450 and 550. If two are close, take the lighter. Never rely on a weight the font does not contain.

## 3. Formats and loading

- **Serve `woff2` only.** It has the best compression and universal support. `ttf` or `otf` in a public fonts folder is a bug; `woff` is only for a hard legacy-browser requirement.
- **Static vs variable is a byte count, not a rule.** One or two weights: static files are usually smaller. Many weights, an optical-size axis, or custom axes: one variable file wins.
- **Self-host and subset.** Same-origin files avoid an extra connection; subsetting to the scripts you use (`unicode-range`) cuts most of the weight.
- **Preload only the one or two files used above the fold:** `<link rel="preload" as="font" type="font/woff2" href="..." crossorigin>`. The `crossorigin` attribute is required even same-origin, or the file downloads twice. Preloading everything competes with the LCP resource.
- **`font-display: swap`** for text faces so copy is readable immediately; `optional` when layout stability matters more than the brand face on first visit.
- **Match fallback metrics** so the swap does not shift layout: declare a fallback `@font-face` with `size-adjust`, `ascent-override`, `descent-override` and `line-gap-override` tuned to the web font (framework font loaders generate this automatically; use them when present).

```css
@font-face {
  font-family: "Brand Fallback";
  src: local("Arial");
  size-adjust: 104%;
  ascent-override: 92%;
  descent-override: 24%;
  line-gap-override: 0%;
}
body { font-family: "Brand", "Brand Fallback", sans-serif; }
```

- **Forbid synthesized styles.** If CSS asks for a weight or italic that was never loaded, the browser smears or slants the regular. `font-synthesis: none` on `html` makes the gap an obvious fallback instead of a subtly wrong heading. After adding it, list every weight and italic used in CSS but not loaded, then either load the file (the owner's call, it costs bytes) or use the nearest loaded weight.

## 4. Variable fonts and OpenType

### Axes

| Tag | Axis | Set it with |
| --- | --- | --- |
| `wght` | Weight | `font-weight: 620` (any value 1 to 1000 is real) |
| `wdth` | Width | `font-stretch` / `font-width` |
| `opsz` | Optical size | `font-optical-sizing: auto` |
| `slnt`, `ital` | Slant, italic | `font-style` |
| UPPERCASE | Custom, per font | `font-variation-settings` only |

A font only has the axes it was built with; check before using one.

### Use the high-level property, not the raw tag

High-level properties still work when a fallback font renders; raw tags addressed at a font that did not load do nothing. They also do not clobber each other, whereas each `font-variation-settings` or `font-feature-settings` declaration replaces the whole list inherited from the parent.

```css
/* Do */
.title   { font-weight: 620; font-optical-sizing: auto; }
.timer   { font-variant-numeric: tabular-nums; }

/* Don't */
.title   { font-variation-settings: "wght" 620, "opsz" 32; }
.timer   { font-feature-settings: "tnum" 1; }

/* Raw tags only where no property exists */
.quote   { font-variation-settings: "SOFT" 80; }   /* custom axis */
.logo    { font-feature-settings: "ss02" 1; }      /* ss02: single-storey a in this font */
```

### Features worth knowing

| Need | Property | Tag |
| --- | --- | --- |
| Equal-width digits | `font-variant-numeric: tabular-nums` | `tnum` |
| Lining vs old-style digits | `lining-nums` / `oldstyle-nums` | `lnum` / `onum` |
| Zero distinct from O | `slashed-zero` | `zero` |
| Real fractions | `diagonal-fractions` | `frac` |
| Real small caps | `font-variant-caps: small-caps` | `smcp` |
| Real super/subscript glyphs | `font-variant-position: super` / `sub` | `sups` / `subs` |
| Ligatures off (code, tracked caps) | `font-variant-ligatures: none` | `liga` |
| Stylistic sets, character variants | none | `ss01`-`ss20`, `cv01`-`cv99` |

- **Numbered slots mean nothing by themselves.** `ss01` is a different alternate in every family. Read the foundry's feature list before enabling one and leave a comment saying what it does in this font.
- **Small caps and superiors need real glyphs.** If the font lacks them, the browser fakes them by scaling, which looks thin. Verify before relying on them.
- **Optical sizing** retunes stroke contrast and spacing by size. Leave `font-optical-sizing: auto` on; hand-setting `opsz` is for deliberate effect only.

## 5. Numerals

- **`tabular-nums` on anything that changes in place or lines up in a column:** timers, counters, prices, percentages, table figures, stat tiles. Proportional digits have a narrow 1 and a wide 4, so neighbors shift on every tick.
- Leave prose numbers proportional; tabular digits look loosely spaced inside a sentence.
- Add `slashed-zero` for IDs, codes and serials where 0 and O can be confused.
- Right-align numeric table columns and keep a fixed number of decimals so place values align.
- Format with `Intl.NumberFormat` and `Intl.DateTimeFormat` rather than string concatenation; hand-built formats are wrong outside one locale.
- Join value and unit with a non-breaking space (`42&nbsp;GB`), and use `×` for dimensions, not the letter x.

## 6. Scale

- **Every size comes from a short closed list.** One-off values accumulate until nothing aligns. Treat a size outside the scale as an exception that needs a reason.
- **A ratio only seeds the list.** Start near 1.2 from the base size, round each step to a whole pixel, keep only steps the product uses, and check them on real copy.
- **Adjacent roles must differ at a squint.** A page title sits about 1.75× or more above its lede and adds weight. If a role gives up weight it needs more size.
- **Size in `rem`.** It honors the reader's browser font setting. Use `em` for things that ride with the text (tracking, underline offset, inline icon size). `px` on text ignores user preference.
- **Name steps by role on a team** (`caption`, `body`, `card-title`), because a role name limits where it gets used. Size names (`sm`, `lg`) are fine solo if usage is written down.
- **Fluid display sizes** use `clamp()` with rem bounds, for example `clamp(2rem, 1rem + 4vw, 4rem)`. Include a rem term in the middle value, since a pure `vw` size does not respond to browser zoom.

Two starting points. Pick by surface, do not mix them:

| Role | Reading surfaces (marketing, docs, articles) | Dense product UI |
| --- | --- | --- |
| Display / page title | 32-64px | 32/40, at most one per page |
| Section title | 24px | 20/28 |
| Card or dialog title, lede | 18-20px | 16/24 |
| Body | 16px | 13/20 (14/20 if the face runs small) |
| Caption, meta | 13px | 12/16 |
| Uppercase label | 11-12px | 11-12px |
| Input text | 16px | 13px with fine pointer, 16px on touch |
| Body on phones | 16px | 15/24 |

The dense column trades reading comfort for information density and is only for tools people operate rather than read. Any paragraph longer than a few lines inside such a product goes back to 15-16px.

## 7. Leading, tracking, weight

### Leading shrinks as size grows

| Text | `line-height` |
| --- | --- |
| Body copy | 1.5-1.6 |
| Lede, 20-24px subheads | 1.35-1.5 |
| Titles, 28-40px | 1.15-1.2 |
| Display, 48px and up | 1.05-1.1 |
| Dense single-line UI text | about 1.5, snapped to the grid |

- Faces with long ascenders or descenders, and scripts with tall marks, take the upper end.
- **Write it unitless** so it recomputes when size changes or the user zooms; a fixed `24px` breaks at the first size change.
- Alternative: dense UI systems set absolute pairs on a 4px grid (13/20, 16/24, 20/28) so control heights compute exactly, for example 36 = 20 + 2 × 8. That works only when each pair is a token set together and never inherited by a different size.

### Tracking depends on size and case

| Text | `letter-spacing` |
| --- | --- |
| Sans heading, 24px | -0.01em |
| Sans heading, 32px | -0.02em |
| Sans heading, 48px and up | -0.03em |
| Serif headings | about half of the above; judge the rendered word |
| Body and UI text | 0 |
| Small uppercase label | +0.04em to +0.08em |
| Mono in inputs | 0 to +0.02em |

- Always in `em` so it scales with the text. One fixed value across sizes is wrong at one end.
- These values assume a loosely fitted sans such as Inter. For a tightly fitted face use 0 on headings, and never go below -0.02em at 16px or smaller, because letters start to collide.
- No negative tracking and no uppercase styling on non-Latin scripts (CJK, Arabic, Devanagari); give them a slightly larger base and looser leading (about 14/22 dense, 16/24 on phones).
- Text on translucent or blurred surfaces needs help to stay legible: one step more weight, higher contrast, and a slight positive tracking bump.
- Leave kerning alone. `font-kerning: none` is almost never right.

### Uppercase labels

Capitals fill the full cap height and tracking widens them, so an uppercase label at body size looks bigger than the content it labels. Set it at 11-12px, below the smallest sentence-case text nearby, with positive tracking, and produce the capitals with `text-transform`.

### Weight

- Build hierarchy from size, weight and color together, and prefer weight for emphasis because it adds presence without taking space.
- Keep to two or three weights in total. Regular for text plus medium or semibold for emphasis is enough for most products.
- Alternative for dense tool UI: render everything at one weight (the one that reads solid at 13px, usually 500) and carry hierarchy with size and text color only. It gives a calmer surface but requires a disciplined color ramp.

## 8. Spacing between text roles

Tight heading leading removes air, so return it as margin sized by how closely two elements belong together. Equal gaps make a header read as one block.

| Pair | Gap |
| --- | --- |
| Eyebrow or label to its heading | about 8px |
| Heading to its lede | about 16px |
| Intro block to the content it introduces | 24px or more |

Space above a heading should exceed space below it, so the heading attaches to what follows.

### Trim built-in font space

Fonts reserve room above cap height and below the baseline, which is why a label looks off-center in a button and a heading does not sit flush with the edge above it.

```css
.tag           { text-box: trim-both cap alphabetic; }  /* optically centered label */
.section-title { text-box: trim-start cap; }            /* flush top edge */
```

Support is not universal, so the layout must still look acceptable untrimmed. Do not reduce padding on the assumption the trim applies; gate padding changes with `@supports (text-box: trim-both cap alphabetic)`.

## 9. Line length, wrapping, alignment

- **Cap reading columns at 45 to 75 characters, target about 65.** Longer lines lose the eye on the return sweep. `max-width: 65ch` states it directly; a rem cap is fine if the rendered count lands in range. Recheck after changing size or family, since `ch` follows the font's `0` width.
- **Wrap mode by role:**

| Role | `text-wrap` | Reason |
| --- | --- | --- |
| Headings, short centered text | `balance` | Evens line lengths; avoids a one-word last line |
| Ledes, card descriptions, empty-state copy, paragraphs | `pretty` | Prevents a stranded final word |
| Long body text | `pretty` at most, never `balance` | Browsers stop balancing after a few lines, and balanced paragraphs waste width |

- **Long unbroken strings** (URLs, hashes, emails, user input, long compound words): `overflow-wrap: break-word`, or `anywhere` inside flex and grid children. Flex and grid children also need `min-width: 0`, otherwise they refuse to shrink and nothing wraps or truncates.
- **Labels that must not break** (badges, buttons, key-value labels, value plus unit): `white-space: nowrap`.
- **`hyphens: auto`** only in narrow or justified columns, and only with a correct `lang`.
- **Alignment:** `text-align: start` by default. Center only short display text that wraps to two or three lines at most. Do not justify interface text; without fine hyphenation it opens rivers.

## 10. Truncation

```css
/* One line */
.truncate { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }

/* N lines */
.clamp-3 {
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
  overflow: hidden;
}
```

- The prefixed form is the dependable one; do not rely on unprefixed `line-clamp` alone.
- **Truncation hides content, so always leave a route to the full string:** tooltip, expand control, or detail view. `title` alone does not reach touch or keyboard users. A clipped ID or filename with no way to read the rest is data loss.
- Choose what gets cut. For filenames, emails and IDs the end often carries the meaning, so truncate in the middle or keep the suffix in a separate non-shrinking element.
- Prefer wrapping to two lines over truncating when the text is the main content of the row.
- Test with the longest realistic string, a one-character string, and a string with no spaces.

## 11. Characters, casing, language

| Instead of | Use | Where |
| --- | --- | --- |
| `"` `'` | `“ ”` `‘ ’` | Rendered prose and marketing copy, including apostrophes |
| `...` | `…` | Everywhere users read, including "Loading…" |
| `-` in ranges | `–` (en dash, no spaces) | `Mon–Fri`, `1998–2004` |
| `--` | `—` (em dash) | Asides |
| `x` | `×` | Dimensions |
| space before unit | `&nbsp;` | `42&nbsp;GB`, name plus initial |
| unbreakable long word | `&shy;` at legal break points | Long compound words in narrow columns |

Leave straight quotes in code, `<code>`, identifiers, keys, test IDs and log strings.

- **Casing is presentation.** Store strings in sentence case and apply `text-transform`. Hard-coded capitals can be spelled out letter by letter by screen readers, break search and copy-paste, and must be retyped at the next restyle. Use sentence case for UI labels rather than title case.
- **Declare `lang`** on `<html>` and on inline language switches. Hyphenation, quote glyphs, screen-reader pronunciation and translation prompts depend on it.
- **Write direction-neutral CSS.** Use `margin-inline-start`, `padding-inline-end`, `inset-inline-start`, `text-align: start`. Physical left and right are wrong the moment `dir="rtl"` applies.

## 12. Rendering polish

### Smoothing

macOS renders type heavier than designed. Declare once on the root and let it inherit; do not repeat per component.

```css
html { -webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale; font-synthesis: none; }
```

Check light text on dark backgrounds after enabling it; thin weights can become too thin, so step the weight up one notch there.

### Underlines

Default underlines are a 1px line at a guessed position that cuts descenders. Set them by hand in `em`:

```css
.prose a {
  text-decoration-line: underline;
  text-decoration-thickness: 0.09em;   /* about 1.5px at body size */
  text-underline-offset: 0.2em;
  text-decoration-skip-ink: auto;
  text-decoration-color: color-mix(in oklab, currentColor 40%, transparent);
  transition: text-decoration-color 150ms ease;
}
.prose a:hover { text-decoration-color: currentColor; }
```

- A thicker line needs the larger offset or it crowds the baseline. The muted color keeps it from overpowering the text; hover makes it solid.
- `text-decoration-style: dotted` is the convention for "more on hover": abbreviations, glossary terms.
- Only underline color animates reliably. An underline that grows, slides or thickens must be a separate layer (pseudo-element or background gradient).
- Links inside body text must be distinguishable by more than color alone.

### Selection, placeholders, carets

- `::selection` can carry the brand tint; keep the foreground and background pair readable.
- `user-select: none` belongs on control labels and chrome, where a selection smear looks like a glitch. Never on `body` for a website. Desktop app shells (Electron, Tauri) are the one case for off by default with copyable content opted back in. Check what select-all actually collects.
- `::placeholder` is lighter than entered text but still has to be readable; it is not a label replacement.
- `caret-color` tints the insertion bar. Do not build a custom caret.
- `::target-text` styles text-fragment link targets; the CSS Custom Highlight API paints search hits and ranges without wrapper elements.

### Decorative text

- `background-clip: text` with transparent color for gradient or image fills; keep a solid `color` fallback and check contrast at the lightest part of the gradient.
- `-webkit-text-stroke` works in all modern engines. Seams inside stroked letters come from unmerged contours in variable fonts; CSS cannot fix that, a static instance can.
- `::first-letter` is safe for drop caps; `initial-letter` is an enhancement only.

## 13. Accessibility floors

| Floor | Value |
| --- | --- |
| Body copy on reading surfaces | 16px |
| Controls, menus | 14px (13px in dense tools with a fine pointer) |
| Captions, metadata | 13px, 12px in dense tools |
| Absolute minimum | 12px; 11px only for tracked uppercase labels |
| Input text on touch devices | 16px |
| Contrast, normal text | 4.5:1 |
| Contrast, large text (24px and up, or 18.66px and up bold) | 3:1 |

- **Inputs under 16px make iOS Safari zoom the page on focus.** Gate the smaller size on pointer type, not viewport width, because a tablet is wide and still zooms:

```css
input, select, textarea { font-size: 1rem; }
@media (pointer: fine) { input, select, textarea { font-size: 0.875rem; } }
```

- **Never use `maximum-scale=1` or `user-scalable=no`** to stop that zoom. Safari ignores it for pinch while other browsers obey it and remove zoom entirely, which fails WCAG 1.4.4.
- **Design for changed text.** Users zoom to 200%, raise the default font size and override line spacing. Size spacing around text in `rem` or `em`, avoid fixed heights on text containers (use `min-height`), and confirm nothing clips or overlaps at 200%.
- Check contrast in both themes, including placeholder, disabled-looking helper text, and text over images or translucent surfaces. Muted secondary text is the usual failure, especially in dark mode.
- Do not set meaning-bearing text as images, and do not convey emphasis by color alone.

## 14. Tailwind mapping

Only the non-obvious ones; anything in brackets is an arbitrary value because no named utility exists.

| CSS | Tailwind |
| --- | --- |
| `font-synthesis: none` | `[font-synthesis:none]` |
| both smoothing properties | `antialiased` |
| `font-optical-sizing: auto` | `[font-optical-sizing:auto]` |
| `font-variation-settings: "SOFT" 80` | `[font-variation-settings:"SOFT"_80]` |
| `font-feature-settings: "ss02"` | `[font-feature-settings:"ss02"]` |
| `font-variant-numeric: tabular-nums` / `slashed-zero` | `tabular-nums` / `slashed-zero` |
| `font-variant-caps: small-caps` | `[font-variant-caps:small-caps]` |
| `letter-spacing: -0.02em` | `tracking-[-0.02em]` (`tracking-tight` is -0.025em) |
| `max-width: 65ch` | `max-w-prose` or `max-w-[65ch]` |
| `text-wrap: balance` / `pretty` | `text-balance` / `text-pretty` |
| `overflow-wrap: break-word` / `anywhere` | `break-words` / `wrap-anywhere` |
| one-line ellipsis trio | `truncate` |
| N-line clamp | `line-clamp-3` |
| `text-box: trim-both cap alphabetic` | `[text-box:trim-both_cap_alphabetic]` |
| `text-decoration-thickness: 0.09em` | `decoration-[0.09em]` |
| `text-underline-offset: 0.2em` | `underline-offset-[0.2em]` |
| `text-decoration-skip-ink: auto` | `[text-decoration-skip-ink:auto]` |
| `text-align: start` | `text-start` |
| `margin-inline-start`, `padding-inline-end` | `ms-*`, `pe-*` |
| 16px input unless fine pointer | `text-base pointer-fine:text-sm` (v4.1+) |
| `caret-color`, `user-select: none` | `caret-*`, `select-none` |

Notes:

- Tailwind's `text-*` sizes carry a default line-height. Override with `leading-*` on large headings, since the defaults are looser than the display values above; `text-4xl/[1.1]` sets both at once.
- Never gate input size with a width breakpoint such as `md:text-sm`.
- In v4, define role-named steps in `@theme` with paired line-heights so a role is one utility:

```css
@theme {
  --text-caption: 0.8125rem;  --text-caption--line-height: 1.4;
  --text-body: 1rem;          --text-body--line-height: 1.55;
  --text-title: 2rem;         --text-title--line-height: 1.15;
  --text-title--letter-spacing: -0.02em;
}
```

## 15. Symptom table

| Symptom | Cause | Fix |
| --- | --- | --- |
| Layout twitches as a number updates | Proportional digits | `tabular-nums` |
| Bold looks smeared, italic looks slanted | Weight or style not loaded, browser faked it | Load it or use a loaded weight; `font-synthesis: none` |
| Weight change has no effect on some machines | Set via raw `"wght"` and fallback rendered | `font-weight` |
| Text jumps when the page finishes loading | Fallback metrics differ from web font | Metric overrides on the fallback, preload the critical file |
| Headline wraps with one word on the last line | Greedy wrapping | `text-wrap: balance` |
| Paragraph ends with one stranded word | No orphan control | `text-wrap: pretty` |
| Card or table blown out by a URL | No break opportunity, or flex child cannot shrink | `overflow-wrap: anywhere`, `min-width: 0` |
| `truncate` does nothing in a flex row | Child has `min-width: auto` | `min-width: 0` on the child |
| Underline cuts g, y, p or looks thread-thin | Defaults | Thickness 0.09em, offset 0.2em, skip-ink auto |
| Page zooms when tapping a field on iPhone | Input under 16px | 16px unless `pointer: fine` |
| Label looks off-center in a pill or button | Font's built-in headroom | `text-box: trim-both cap alphabetic`, or adjust padding by eye |
| Uppercase label dominates its content | Caps at body size | 11-12px, +0.04-0.08em |
| Big heading looks loose and gappy | Body leading and zero tracking inherited | Leading 1.05-1.2, negative tracking by size |
| Paragraph is tiring to read | Measure over 75 characters | Cap near 65ch |
| Layout wrong in Arabic or Hebrew | Physical properties | Logical properties, `text-align: start` |
| Stroked text shows seams inside letters | Overlapping contours in a variable font | Use a static instance |

## 16. Common mistakes

- [ ] Font files served as `ttf`, `otf` or `woff` instead of `woff2`; every weight preloaded, or none.
- [ ] No `font-synthesis: none`; weights or italics used in CSS that were never loaded.
- [ ] Registered axes and features set with `font-variation-settings` / `font-feature-settings` instead of `font-weight`, `font-optical-sizing`, `font-variant-*`.
- [ ] A stylistic set enabled with no comment saying what it does in this font.
- [ ] Changing or column-aligned numbers without `tabular-nums`; hand-formatted dates and currency.
- [ ] Font sizes that are not on the scale; neighboring roles too close in size to tell apart.
- [ ] One line-height for every size, or a px line-height inherited by a different font size.
- [ ] One `letter-spacing` for every size; negative tracking on body text; tracking in px.
- [ ] Uppercase labels at body size, or capitals typed into the source string.
- [ ] Equal gaps between eyebrow, heading, lede and content.
- [ ] Reading column with no max width; `text-wrap: balance` on long paragraphs; headings without `balance`.
- [ ] User-supplied or long strings that can overflow; flex or grid text children without `min-width: 0`.
- [ ] Truncation with no way to reach the full text, or `title` as the only route.
- [ ] Straight quotes, three periods, hyphens for ranges and `x` for dimensions in rendered copy.
- [ ] Missing `lang`; physical `left`/`right` properties where direction can vary.
- [ ] Default 1px underlines; animated underlines attempted with `text-decoration` instead of a separate layer.
- [ ] Font smoothing redeclared per component, or `user-select: none` on `body`.
- [ ] Inputs under 16px on touch devices, gated by width breakpoint, or patched with `maximum-scale=1`.
- [ ] Text under 12px, or contrast below 4.5:1 (3:1 for large text), especially muted text in dark mode and placeholders.
- [ ] Fixed heights or px spacing around text that clip at 200% zoom or a larger default font size.
- [ ] A second near-identical sans, a heading face used in controls and tables, or a new typeface added when the task was a fix.
