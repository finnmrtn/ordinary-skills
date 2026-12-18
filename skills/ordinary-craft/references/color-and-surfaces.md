# Colour and surfaces

Covers how to pick, scale, theme and check colour in OKLCH, and how to build surfaces: elevation, shadows, borders, radius, layering, translucent materials, and depth that survives dark mode.
Read it before choosing any colour value, writing a token, adding a shadow or border, nesting rounded boxes, or touching a second theme.

## Contents

1. [Ground rules](#1-ground-rules)
2. [Reading and writing OKLCH](#2-reading-and-writing-oklch)
3. [Building a tonal ramp](#3-building-a-tonal-ramp)
4. [Neutral steps and semantic tokens](#4-neutral-steps-and-semantic-tokens)
5. [Contrast](#5-contrast)
6. [Gamut and Display P3](#6-gamut-and-display-p3)
7. [Converting legacy colours](#7-converting-legacy-colours)
8. [Dark mode colour](#8-dark-mode-colour)
9. [Theme plumbing](#9-theme-plumbing)
10. [The layer stack](#10-the-layer-stack)
11. [Shadows and elevation](#11-shadows-and-elevation)
12. [Depth in dark mode](#12-depth-in-dark-mode)
13. [Borders, hairlines and image edges](#13-borders-hairlines-and-image-edges)
14. [Radius and nested radius](#14-radius-and-nested-radius)
15. [Gradients and fades](#15-gradients-and-fades)
16. [Translucent materials](#16-translucent-materials)
17. [Common mistakes](#17-common-mistakes)

## 1. Ground rules

- Work inside the styling system the project already has (CSS variables, Tailwind `@theme`, a theme object). A colour or shadow fix is never a reason to add a second theming layer, because two layers drift apart.
- Components reference roles (`--surface-raised`, `--text-muted`, `--shadow-card`), never literals. A literal hex or px inside a component cannot be reached by a theme flip or a rebrand.
- Author new colour in `oklch()`. Its three channels track what the eye sees, so ramps, contrast repair and dark mode become arithmetic instead of guessing.
- A theme change may alter colour and shadow values only, never padding, height, radius or border width. If sizes fork between themes, layout shifts on toggle.

## 2. Reading and writing OKLCH

```css
color: oklch(0.586 0.222 17.6);        /* L C H */
color: oklch(0.398 0.066 227 / 0.9);   /* alpha after a slash, never a 4th comma argument */
```

| Channel | Range | What it tells you |
|---|---|---|
| L | 0 to 1 | Perceived brightness, even across hues. 0.5 looks mid-toned whether it is yellow or blue. |
| C | 0 to about 0.4 | Vividness. 0 is grey. The usable maximum depends on L and H (see section 6). |
| H | 0 to 360 | Hue angle. Landmarks: 20 red, 90 yellow, 145 green, 195 cyan, 260 blue, 330 pink. |

- Three decimals is enough precision. Omit `/ 1`.
- `oklch()` is Baseline since 2023. Add a hex fallback behind `@supports (color: oklch(1 0 0))` only if the project supports older browsers.
- HSL fails for the two things you need most. Its lightness is not perceptual (`hsl(55 100% 50%)` and `hsl(255 100% 50%)` claim the same lightness and look nothing alike), and its hue drifts as lightness changes (a fixed-hue HSL blue slides about 13 degrees toward violet at the pale end, which is why tints "go purple").

Quick reads from L alone:

- A surface with L above 0.6 is light and takes dark content. At or below 0.6 it takes light content.
- On a near-white surface (L 0.95 or more), body text needs L 0.45 or less.
- On a near-black surface (L 0.25 or less), neutral body text needs L 0.85 or more.
- These are first guesses. Mid-tone surfaces (L 0.3 to 0.6) leave no foreground much room, so always measure those.

## 3. Building a tonal ramp

Three decisions per step, with one fixed hue for the whole ramp.

1. **Lightness: anchor the ends, space evenly.** Lightest step near L 0.97, darkest near L 0.22, linear in between. Even L steps look evenly spaced, which is the reason to use OKLCH. Do not run to L 0 or 1, because chroma collapses there and the ends stop belonging to the hue.
2. **Chroma: a curve expressed as a fraction of the ceiling.** Each step gets a percentage of the maximum chroma sRGB allows at that L and H: about 30% at the two ends, rising to about 85% around the 400 to 500 steps. Tints stay airy, shades stay rich, nothing leaves the gamut.
3. **Clamp per step.** The ceiling is different at every lightness, so look it up or compute it for each step (binary-search C against an in-gamut test, or use a colour library's chroma clamp). Losing absolute chroma toward both ends is gamut geometry, not an error.

A pink at H 330, eleven steps:

```css
:root {
  --pink-50:  oklch(0.97 0.007 330);
  --pink-100: oklch(0.895 0.042 330);
  --pink-200: oklch(0.82 0.103 330);
  --pink-300: oklch(0.745 0.189 330);
  --pink-400: oklch(0.67 0.251 330);   /* absolute peak: sRGB is widest here for this hue */
  --pink-500: oklch(0.595 0.231 330);
  --pink-600: oklch(0.52 0.195 330);
  --pink-700: oklch(0.445 0.151 330);
  --pink-800: oklch(0.37 0.105 330);
  --pink-900: oklch(0.295 0.063 330);
  --pink-950: oklch(0.22 0.03 330);
}
```

**Several hues as one family.** Give every hue the same L at each step number and the same fraction of its own ceiling, not the same absolute C. Ceilings differ up to 3x between hues, so one shared C value over-saturates roomy hues and flattens cramped ones.

```css
/* all L 0.65, each at 70% of its own ceiling */
--teal-500:   oklch(0.65 0.08 185);    /* ceiling about 0.115 */
--amber-500:  oklch(0.65 0.096 75);    /* ceiling about 0.137 */
--violet-500: oklch(0.65 0.155 300);   /* ceiling about 0.221 */
```

**Auditing an inherited ramp.** Convert every step to OKLCH and read the H values. A spread above about 10 degrees between ends is visible drift: keep the mid-tone's hue and regenerate.

## 4. Neutral steps and semantic tokens

Use two layers: a raw scale, and role tokens that point into it. Components only touch the roles.

For neutrals, assign each step a job so nobody improvises a grey. A 12-step neutral works well:

| Step | Job |
|---|---|
| 1 | page ground |
| 2 | app ground, stripe, raised surface in dark |
| 3 | quiet fill: field well, chip, selected row |
| 4 | hover on a fill |
| 5 | pressed fill, hairline in dark |
| 6 | hairline, control ring |
| 7 | strong line, hovered border |
| 8 | disabled text on fills (rare) |
| 9 | faint: leading icons, group titles |
| 10 | tertiary: meta, placeholders, chevrons |
| 11 | secondary text |
| 12 | strong text, primary button fill |

An 11-step 50 to 950 scale maps on roughly as 50→1, 100→2 or 3, 200→4 or 5, 300→6 or 7, 400→8 or 9, 500→10, 600→11, 900 or 950→12. Use whichever naming the project has; the jobs matter, the numbers do not.

For hues, only a few positions do real work:

| Role | Light value | Used for |
|---|---|---|
| tint | very light, low chroma (step 3, or 50 to 100) | badge, callout and toast fills |
| tint edge | step 6 (200 to 300) | hairline on a tint |
| solid | step 9 (500 to 600) | dots, bars, switches, destructive confirm |
| solid hover | step 10 | hover on a solid |
| text | step 11 (600 to 700) | text on a tint or on the page |
| on-solid | white, or dark for yellow, amber, lime, mint, sky | label on a solid |

Rules that keep the system coherent:

- **Hue carries meaning, never rank.** Green live or done, red failed or destructive, amber caution, blue info, neutral inactive. Show importance with size, weight and ink step instead, or status colours stop reading as status.
- **Status wins a collision.** If the brand hue sits within about 25 degrees of a status hue, the brand becomes that status scale and identity moves to another hue. One hue must not mean both on one screen.
- **Choose the neutral once.** Tinting it toward the brand at setup is fine (slate with blue, sand with orange). After that, never swap a neutral step for a brand step or mix brand into neutrals ad hoc.
- **Hover is local ground plus one step, selected is plus two.** Keeping hover a step below selected means the two never look identical.
- **Default primary action is neutral-12 on neutral-1.** A coloured primary is an opt-in; when you take it, remove that hue from status use.

**Custom property resolution trap.** A variable built from another variable resolves where it is declared, not where it is used. If `--line: var(--ink-6)` is declared on `:root` and a container later remaps `--ink-6`, `--line` inside it still holds the root value. Redeclare derived tokens (`--line`, shadow tokens that contain a step) on every surface class that remaps steps. In Tailwind v4 this is why `@theme inline` aliases and shadow utilities written as `shadow-[var(--shadow-card)]` behave correctly, while a plain `@theme` alias resolves once at the root.

## 5. Contrast

**Find the real pair first.** Measure the foreground against the surface it actually paints on, usually the nearest ancestor with an opaque background. For translucent or blended layers, measure the composited result.

**Repair by moving L only.** Perceived contrast tracks the lightness gap; hue and chroma contribute almost nothing. Push the foreground's L away from the background's, keep H, keep C unless the new L cannot hold it in gamut, then clamp. Raising chroma to make text "pop" does nothing.

```css
.card       { background: oklch(0.93 0.03 300); }
.card-label { color: oklch(0.72 0.14 300); }   /* fails: L gap 0.21 */
.card-label { color: oklch(0.42 0.14 300); }   /* passes: same hue and chroma */
```

Targets. Design with APCA because it models perception the way OKLCH does; treat WCAG 2 as the hard gate because audits and contracts name it. Compare APCA by magnitude (dark on light is positive, light on dark negative).

| Content | APCA Lc (absolute) | WCAG 2 |
|---|---|---|
| Body text, 14 to 16px UI text | 75 minimum, 90 preferred | 4.5:1 AA, 7:1 AAA |
| Other content text, 24px regular or 16px bold and up | 60 | 4.5:1 below 24px regular or 18.66px bold |
| Large or heavy text (about 36px regular, 24px bold) | 45 | 3:1 |
| Placeholders, disabled text, icons, focus rings, essential borders | 30 | 3:1 for UI components and meaningful graphics |

Token gates worth enforcing when setting up a neutral:

- Strongest text step: at least 7:1 on the three lightest surfaces.
- Secondary text step: at least 4.5:1 on the quiet fill (step 3), not just on white.
- Tertiary and faint steps often miss 4.5:1 (a typical step 10 lands near 3.9:1 on white). Either tune them, or restrict them to placeholders, chevrons and icons and set anything a user must read in the secondary step.
- Text on a tint: at least 4.5:1 against the tint, not against the page.
- Hairline step: at least 1.35:1 against the top surface, or a 0.5px line disappears.
- Focus ring: at least 3:1 against every surface it can land on in both themes. A hardcoded dark alpha ring vanishes in dark mode.

One deliberate exception: brand-coloured short labels on dark (links, tabs, chip text) are held to about 6:1 WCAG rather than Lc 60. See section 8.

**Muted text on a coloured or image surface.** Lowering opacity mixes the text with the backdrop and slides it toward muddy grey. Use a solid dim colour with `mix-blend-mode: plus-lighter` so each pixel becomes backdrop plus text, which reads as a brighter version of the surface's own hue.

```css
.on-colour-muted { color: oklch(0.45 0 0); mix-blend-mode: plus-lighter; }
```

Dim it by lowering the text's L, not by adding alpha. It can only lighten, so dark text on a light ground still needs a real colour. It breaks if any ancestor between the text and the coloured surface creates an isolated group (`opacity` below 1, `transform`, `filter`, `isolation: isolate`).

## 6. Gamut and Display P3

OKLCH can describe colours no screen shows. sRGB is the universal floor; Display P3 is about a quarter larger, with the extra room in intense greens, reds and pinks.

sRGB chroma ceilings to keep in mind:

| Lightness | Roomiest | Reference points |
|---|---|---|
| L 0.5 | violet, H 285, about 0.29 | red H 25 about 0.20; cyan H 195 under 0.09 |
| L 0.7 | pink, H 330, about 0.31 | |
| L 0.9 | spring green, H 130, about 0.24 | |

Cyan and teal are cramped at every lightness, so plan for muted teals in sRGB.

- An out-of-gamut value gets mapped by the browser in ways you did not choose. Clamp it yourself: hold L and H (they carry identity), reduce C to the boundary. `oklch(0.6 0.31 20)` becomes `oklch(0.6 0.241 20)`.
- Ship the sRGB-safe value unconditionally and layer P3 chroma behind a media query. Do not raise the base token's chroma for wide-gamut screens.

```css
.cta { background: oklch(0.66 0.2 330); }
@media (color-gamut: p3) {
  .cta { background: oklch(0.66 0.32 330); }  /* sRGB tops out near 0.30 here, P3 near 0.33 */
}
```

**Tailwind v4.** The stock palette is OKLCH, so write custom scales the same way: `--color-pink-600: oklch(0.52 0.195 330)` inside `@theme` generates `bg-pink-600`, `text-pink-600` and the rest, and `text-pink-600/75` emits the slash alpha with no extra variables. Do not put hex in `@theme`.

## 7. Converting legacy colours

Conversion is value-for-value. The diff should show colour literals changing and nothing else.

- Convert: hex (3, 6 and 8 digit), `rgb()`/`rgba()`, `hsl()`/`hsla()`. Alpha moves behind the slash: `rgba(255, 255, 255, 0.12)` becomes `oklch(1 0 0 / 0.12)`.
- Never convert: keywords (`currentColor`, `transparent`, `inherit`), a gradient's shape and interpolation hints (rewrite only the stops), and values consumed by third-party code that parses hex (chart configs, manifests, email templates).
- Order for a whole file: hex first, then functions, stops inside gradients last. Keep comments, order and indentation.
- Exact conversion preserves the colour, but colours that were approximated by eye in hex often measure slightly off. Re-check contrast-critical pairs afterwards.

## 8. Dark mode colour

Keep the hue. Derive each dark value from its role and the surface it sits on; never pick a second palette by eye.

**Neutral text and lines mirror.** Strong text, secondary text and borders swap with their mirror steps (50↔950, 200↔800, or step N in a scale whose dark values are defined per step). Even L steps mean a pair that was distinct stays distinct, but still check each text pair. In dark, draw structural lines one step darker than the light theme's line step so they do not glow.

**Surfaces invert their order rather than mirror.** In light the working surface is the lightest plane. In dark the furthest-back plane is the darkest and each raised layer gets lighter. See section 12.

**Accents do not mirror.** Mapping brand text 600→300 and its tint 50→950 fails twice: the light end is deliberately low in chroma, so the text turns pastel, and the dark end sits at the surface's own lightness, so the tint disappears. Re-pick per role on the same H:

| Role | Dark value | Reason |
|---|---|---|
| Brand text (links, tabs, chip labels) | Lowest L that clears about 6:1, at the brand's own C, capped near 95% of the ceiling. Usually L 0.66 to 0.72 on near-black. | Every extra 0.05 L costs blues and violets about 0.03 C and buys nothing once contrast is met. |
| Tint behind brand text | About 0.07 L above the surface, C around 0.09 or whatever the ceiling allows (cyan and teal top out near 0.05). | It must read as the hue, not as a dark stain. |
| Fills without text (meters, dots, bars) | L about 0.6 at the brand's C. | Non-text marks only need 3:1, so they can stay deep and vivid. |
| Solid button with white label | Brand with L nudged up by as much as 0.05 until white clears 4.5:1 and the button separates from the surface. | The light-mode brand is often under 3:1 against a dark surface and sinks into it. |

```css
:root {
  --brand-text: var(--pink-600);            --brand-tint: var(--pink-50);
  --brand-fill: var(--pink-600);            --brand-button: var(--pink-600);
}
[data-theme="dark"] {                        /* surface at L 0.215 */
  --brand-text:   oklch(0.72 0.195 330);    /* 6.4:1 on the surface */
  --brand-tint:   oklch(0.29 0.09 330);
  --brand-fill:   oklch(0.62 0.195 330);
  --brand-button: oklch(0.57 0.195 330);    /* white label 5.0:1; 3.5:1 against the surface */
}
```

- Cap at the brand's own chroma even when the ceiling is higher. Filling a roomy hue's ceiling (magenta reaches about 0.29 at L 0.72) turns the brand neon.
- Do not build dark tints from the brand at low opacity. 15% of a vivid indigo over a dark surface lands near C 0.05, a grey-violet, and shifts with whatever is behind it. Use a solid low-L value on the hue.
- Brand text at 8:1 or more on dark has traded chroma for contrast it did not need. Lower L, restore C.
- APCA and WCAG disagree most here. Lc 60 forces brand text to about L 0.77, where blue and violet have roughly 0.11 C left. Keep brand colour to short labels held to about 6:1 (never 4.5:1, since WCAG flatters light-on-dark), and set paragraphs in neutral ink that meets the APCA body targets.

## 9. Theme plumbing

- **Flip variables at the theme root; do not scatter per-component overrides.** One selector (`[data-theme="dark"]`, a class, or `prefers-color-scheme`) redefines the scale and the role tokens. A `dark:` utility on every component is a sign the tokens are missing.

```css
:root               { --surface: var(--gray-1);  --text: var(--gray-12); }
[data-theme="dark"] { --gray-1: oklch(0.18 0.003 90); --gray-12: oklch(0.94 0.002 90); }
.button { background: var(--text); color: var(--surface); }      /* no dark variant needed */
```

- **Declare exactly the schemes that were designed.** `color-scheme: dark` on a dark-only app stops white scrollbars, light form controls and a white flash. A light-only app that declares `light dark` gets dark native controls under a light UI.
- **Half a dark mode is worse than none.** If only some components have dark values and the OS setting can activate them, either finish the theme or make it unreachable (remove the toggle, set `color-scheme: light`, stop the variant firing).
- **Hunt hardcoded values.** `bg-white`, `#fff` in an SVG, `text-gray-900`, `border-gray-200`: each becomes a bright rectangle or invisible text in the other theme. Point them at tokens. Icons use `stroke="currentColor"` or `fill="currentColor"` so they follow the text.
- **Assets.** Transparent images with dark text or linework need a second asset. With an OS-driven theme use `<picture>` with a `prefers-color-scheme` source; with a class toggle render both and hide one.
- **Third-party surfaces.** Pass the resolved theme to syntax highlighters, payment and auth widgets, maps and embeds, or they stay white.
- **Browser chrome.** Set `theme-color` per scheme, a legible `::selection`, and override autofill if it breaks a dark form:

```css
input:-webkit-autofill {
  -webkit-text-fill-color: var(--text);
  box-shadow: 0 0 0 100px var(--well) inset;
}
```

- **Check every pair twice.** Contrast verified in one theme says nothing about the other. Open every route, menu, popover, tooltip, toast and empty state in the second theme and confirm each floating surface still has a visible edge.

## 10. The layer stack

Give every surface a level and derive its fill, edge and drop from the level, not from taste.

| Layer | Light | Dark |
|---|---|---|
| Ground (window, sidebar rail) | neutral-2 | about 0.04 L below neutral-1, same hue and chroma |
| Panel (page body) | top surface (white) | neutral-1 |
| Raised (cards) | top surface plus ring and tight drop | parent plus 1 step, outline, tight drop |
| Control (secondary button, pill) | top surface plus ring and drop | parent plus 2 steps, so it reads as pressable |
| Well (inputs, toggle tracks) | one step darker than its surface | one step lighter than its surface |
| Overlay (menu, popover, modal) | top surface, shadow by level | neutral-2, outline, drops by level |

- **Fill, edge and drop are relative to the parent.** A control should have the same contrast against a card, a rail or a table row. When a container's ground is a different step, shift the fill steps (1 to 7) inside it by the same amount and leave text steps alone, so ink is the same everywhere.
- **White on white is fine.** A secondary button on a white card stays white and takes its edge from the ring and drop. Do not grey the fill to separate it.
- **A drop is always darker than what is under it.** A lighter or hue-coloured blurred shadow reads as a glow.
- **Dim to focus, separate to keep flow.** A blocking task (modal) gets a scrim: black at about 30% in light and up to 90% in dark, optionally with a 2px blur. A parallel, non-blocking panel gets elevation and offset but no scrim, because dimming says "everything else is unavailable".
- **Never stack two modals.** Replace the content in place. Anything opened from a modal sits one z level above it.

## 11. Shadows and elevation

**Shadow for elevation, border for separation.** A solid border colour is tuned to one background; a translucent shadow composites with whatever is underneath, so one token works on white, on a tint and on an image. Use shadows on cards, raised buttons, menus, popovers and dialogs. Keep real borders for row dividers, table gridlines and input edges, where a visible outline is doing layout or accessibility work.

**Build every level from the same recipe:** a 1px ring that replaces the border, a tight 1px drop, then at most one short extra drop whose negative spread keeps it under the object. No large soft blurs: they read as haze, not height.

```css
:root {
  --shadow-rgb: 0 0 0;   /* or the darkest neutral as RGB when the neutral is tinted */
  --shadow-control: 0 0 0 1px rgb(var(--shadow-rgb) / .08), 0 1px 2px 0 rgb(var(--shadow-rgb) / .12);
  --shadow-card:    0 0 0 1px rgb(var(--shadow-rgb) / .07), 0 1px 2px 0 rgb(var(--shadow-rgb) / .12),
                    0 3px 4px -2px rgb(var(--shadow-rgb) / .08);
  --shadow-menu:    0 0 0 1px rgb(var(--shadow-rgb) / .08), 0 1px 2px 0 rgb(var(--shadow-rgb) / .12),
                    0 4px 8px -4px rgb(var(--shadow-rgb) / .16);
  --shadow-modal:   0 0 0 1px rgb(var(--shadow-rgb) / .07), 0 1px 2px 0 rgb(var(--shadow-rgb) / .14),
                    0 6px 8px -4px rgb(var(--shadow-rgb) / .14);
}
```

- The ring inside the token is the edge. Do not also add a `border`, or you get a double line.
- A ring drawn with `box-shadow` takes no layout space, so swapping a 1px ring for a 0.5px one between themes never changes the box.
- A bordered table uses the drop alone (`0 1px 2px`) under its own frame.
- A coloured badge borrows from itself: ring and drop from `color-mix(in srgb, currentColor 14%, transparent)` and 16%, so each hue tints its own edge.
- A solid dark primary on a light ground can take a 1px ring in the local surface colour, which makes it read a pixel smaller and prevents a halo on off-white grounds.
- For hover lift, raise the alpha slightly (for example .05 to .07 or .08) and transition only the shadow: `transition: box-shadow 150ms ease-out`. `transition: all` makes it feel heavy and animates properties you did not intend.
- Bigger floating surfaces take the deeper level. A shadow may be heavier over busy content and lighter over a plain ground, since its job is separation.

Softer alternative: a three-layer stack at 5% each (`0 0 0 1px`, `0 1px 3px`, `0 4px 10px -4px`) suits airy marketing layouts. Use the crisp ladder for dense product UI.

## 12. Depth in dark mode

Black shadows are close to invisible on a dark ground, so cards and popovers that relied on shadow for their edge dissolve. Express elevation with lightness and an edge instead.

1. **Lighter fill per level.** Raised surfaces step up from their parent (cards plus 1, controls plus 2, hover one more).
2. **One edge, the same colour all round.** Collapse the stack to a single ring. Portable default: `0 0 0 1px rgb(255 255 255 / .08)`, about .14 on hover. In a full step system use a solid 0.5px outline about three steps above the element's own fill, redeclared per surface because a solid step does not adapt the way alpha does.
3. **Keep only tight black drops.** `0 1px 2px 0 rgb(0 0 0 / .5)` under controls and cards, plus the one extra drop for overlays at .4 to .5. Drop the wide soft layers entirely.

```css
[data-theme="dark"] {
  --shadow-control: 0 0 0 1px rgb(255 255 255 / .08), 0 1px 2px 0 rgb(0 0 0 / .5);
  --shadow-card:    0 0 0 1px rgb(255 255 255 / .08), 0 1px 2px 0 rgb(0 0 0 / .5), 0 3px 4px -2px rgb(0 0 0 / .4);
  --shadow-menu:    0 0 0 1px rgb(255 255 255 / .10), 0 1px 2px 0 rgb(0 0 0 / .5), 0 4px 8px -4px rgb(0 0 0 / .5);
}
```

- No lit top edge (`inset 0 1px 0 rgb(255 255 255 / a)`) and no second line under the outline on opaque dark surfaces. Together they read as a gradient, not an edge. The bright top edge belongs only on translucent materials (section 16).
- Dark drops are black, never the hue's light text colour. A badge's dark edge is its own colour mixed into black: `color-mix(in srgb, currentColor 34%, #000)`.
- Where light hides a border that dark shows, keep the border in both themes (`transparent` in light) so the box does not change size.
- Define the dark value on the token. A shadow token with no dark value is the usual reason a menu has no visible edge.

## 13. Borders, hairlines and image edges

- **One line weight.** Structural lines (dividers, table rules, frames) are hairlines: 0.5px on high-density screens, 1px elsewhere, in the hairline step. Marks and strokes (checkbox rings, icons, spinners) are 1.5px.

```css
:root { --hairline: 1px; }
@media (min-resolution: 2dppx) { :root { --hairline: 0.5px; } }
.divider { border-bottom: var(--hairline) solid var(--line); }
```

- **No double borders.** A bordered child inside a bordered parent, a border inside a shadow ring, a last row's rule doubling the frame's bottom line: all bugs. The last row draws no rule.
- **Remove lines before adding them.** No rules between choice rows, no box around a group that spacing already groups, no border on an empty state.
- **Bar edges are overlays.** Draw the rule under a top bar as an absolutely positioned hairline, not a border, so content centres on the full bar height. Show a sticky header's rule only once content has scrolled under it.
- **Separators in menus run edge to edge**, with space above and below equal to the side padding.
- **Images get a 1px inset outline in pure black or pure white at 10%.** Never a palette neutral or the accent: a tinted line picks up the surface behind it and looks like grime. `outline` costs no layout space, and the negative offset keeps the image's dimensions.

```css
img { outline: 1px solid rgb(0 0 0 / .1); outline-offset: -1px; }
[data-theme="dark"] img { outline-color: rgb(255 255 255 / .1); }
```

## 14. Radius and nested radius

**Derive inner radii; never copy the parent's.** `inner = outer - gap`, where the gap is the padding between the two edges, or the border width for a child that sits flush. A copied radius makes the corner gap pinch, which is the most common giveaway of unpolished UI.

```css
.dialog      { border-radius: 16px; padding: 6px; }
.dialog-body { border-radius: 10px; }             /* 16 - 6 */
.sheet       { border-radius: 14px 14px 0 0; border-top: 0.5px solid var(--line); }
.sheet-head  { border-radius: 13.5px 13.5px 0 0; } /* 14 - 0.5 */
```

- If the parent's edge is a shadow ring rather than a border, a flush child keeps the full outer radius, because the ring sits outside the box.
- Clamp at zero: when the gap exceeds the outer radius the child is square, or takes a small radius of its own.
- Past about 24px of gap the two surfaces read as independent, so choose each radius on its own merits.

**Derive the ladder from one value** so a rebrand changes one token:

| Token | Formula | Default | Used for |
|---|---|---|---|
| `--radius-xs` | control / 2 | 3px | key chips |
| `--radius-sm` | control - 2px | 4px | checkbox marks |
| `--radius-control` | set this (4 to 8px, match icon and typeface corners) | 6px | buttons, fields, menu items, rows |
| `--radius-container` | control + 2px | 8px | cards, tables, menus, popovers, desktop dialogs |
| `--radius-feature` | container x 1.5 | 12px | large notices, feature cards |
| `--radius-sheet` | fixed | 14px | top corners of a phone sheet |
| full | 999px | | pills, badges, dots, avatars, toggle tracks |

## 15. Gradients and fades

- **Ease large gradients.** A two-stop linear gradient between solid colours bands visibly. Add intermediate stops along an easing curve, and interpolate in a perceptual space (`linear-gradient(in oklab, ...)`) to avoid a grey dead zone between hues.
- **Fade with a mask, not an overlay.** `mask-image` composites with any background; a gradient overlay only matches the one colour it was painted in.

```css
.fade-bottom { mask-image: linear-gradient(to bottom, black 80%, transparent); }
```

- **Fades on scroll containers are edge cues only.** Keep them short (about 20px on a sideways row, 24px under a sticky top, 36px on a tall rail) and make the fade length go to zero when that edge is reached, animating it over about 200ms via a registered `@property`. A static fade that covers content at rest hides exactly what the user is scrolling to read, so never apply one.

## 16. Translucent materials

Use `backdrop-filter` for chrome that floats over scrolling content (nav bars, toolbars, sheets). It keeps context visible instead of spending a fixed opaque strip.

```css
.toolbar {
  background: oklch(1 0 0 / .6);
  backdrop-filter: blur(20px) saturate(180%);
  border-top: 1px solid oklch(1 0 0 / .4);   /* light catching the material's edge */
}
@media (prefers-reduced-transparency: reduce) {
  .toolbar { background: var(--surface); backdrop-filter: none; }
}
@media (prefers-contrast: more) {
  .toolbar { background: var(--surface); backdrop-filter: none; border: 1px solid var(--text); }
}
```

- **Weight encodes hierarchy.** Heavier, darker materials separate structural regions such as sidebars; lighter ones draw attention to interactive elements.
- **Never stack one light translucent surface on another.** Each layer lowers contrast and legibility collapses.
- **Larger surfaces read as thicker:** stronger blur and a deeper shadow than a small chip.
- **Text on a material needs more than flat grey.** Raise contrast, go slightly heavier, add a touch of letter-spacing, and put colour on a solid layer, not on the translucent foreground. For dim text use the `plus-lighter` technique from section 5.
- **Scroll edge instead of a hard divider.** Where content meets floating chrome, fade a small blur or gradient mask in place of a 1px rule, and only where the chrome actually overlaps content.
- **Materialise on enter and exit.** Animate blur radius and scale together with opacity so the surface arrives as a material, not a plain fade.
- **A lens that bends what is under it** (refraction, not frosting) is a different technique with its own costs; see `tools.md`, refractive glass.
- **Dark mode.** Swap the fill to a dark alpha (for example `oklch(0.2 0 0 / .6)`) and lower the edge highlight to roughly white at 8 to 12%. The .4 light edge glows on a dark material.

## 17. Common mistakes

- [ ] New hex, `rgb()` or `hsl()` literal in authored colour, hex inside a Tailwind v4 `@theme` block, or comma-style alpha in `oklch()`.
- [ ] A ramp whose ends differ by more than about 10 degrees of hue.
- [ ] One absolute chroma copied across hues instead of an equal fraction of each hue's ceiling.
- [ ] High chroma shipped without a gamut clamp, or P3 chroma in the base token instead of behind `@media (color-gamut: p3)`.
- [ ] Low-contrast text "fixed" by raising saturation instead of widening the L gap.
- [ ] Contrast measured against the page instead of the surface the text sits on, or checked in one theme only.
- [ ] Tertiary or faint grey used for text a user must read to act.
- [ ] Dark-mode brand text or tint taken from the mirrored step, giving pastel text and an invisible chip.
- [ ] Dark tints made from the brand at low opacity; they go grey.
- [ ] Secondary text on a coloured or image surface dimmed with opacity.
- [ ] Hue used to rank importance, or a brand hue colliding with a status hue.
- [ ] Per-component `dark:` overrides, or hardcoded `bg-white` and `#000` fills, instead of role tokens.
- [ ] Missing or wrong `color-scheme`; a half-finished dark theme the OS setting can activate.
- [ ] A derived token (`--line`, a shadow containing a step) declared once at the root while containers remap the steps it reads.
- [ ] A solid border used to fake elevation, or a border plus a shadow ring on the same edge.
- [ ] Large soft blurred shadows, light or coloured glows as drops, or `transition: all` on a shadow hover.
- [ ] Light shadow tokens with no dark value; a lit top edge on an opaque dark surface.
- [ ] A child that repeats its parent's radius; a header band rounder than its container.
- [ ] Tinted image outlines, banded two-stop gradients, gradient overlays where a mask belongs, a static fade over scrollable content.
- [ ] Translucent surfaces stacked on each other, or no fallback for `prefers-reduced-transparency`.
