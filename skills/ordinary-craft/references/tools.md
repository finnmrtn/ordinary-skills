# Tools

Covers the small libraries and techniques this skill prefers for specific jobs, with what each is for, how to call it, and when to leave it out.
Read it when a task matches one of the jobs below, before hand-writing the same thing.

## Contents

1. [Rules for adding a tool](#1-rules-for-adding-a-tool)
2. [Text morphing: torph](#2-text-morphing-torph)
3. [Command menu: cmdk](#3-command-menu-cmdk)
4. [Haptics: web-haptics](#4-haptics-web-haptics)
5. [Refractive glass](#5-refractive-glass)
6. [Pointing at feedback: Agentation](#6-pointing-at-feedback-agentation)
7. [Companion skills](#7-companion-skills)

---

## 1. Rules for adding a tool

- **Check what the project already has first.** If a library that does the job is installed, use it. A second text-animation or command-menu library is worse than a slightly less ideal first one.
- **Propose before installing.** Name the package, what it replaces, and its cost, then wait for a yes. A dependency is the user's decision.
- **Read the installed version's own docs or types** before writing against it. The notes below were checked against the versions named and will drift.
- **A tool does not change the decision.** Whether something should animate, vibrate or be glass is settled by `motion.md`, `delight.md` and `color-and-surfaces.md`. This file only covers how, once the answer is yes.

| Job | Reach for | Not for |
|---|---|---|
| A label, status or number that changes in place and should read as one thing changing | `torph` | text the user is typing; paragraphs; anything in the 100+/day tier |
| A command palette, or a filterable combobox list | `cmdk` | a plain select with a handful of options |
| A physical tap on a phone to confirm an event | `web-haptics` | hover, typing, navigation; any signal that has no visible counterpart |
| A small moving lens on a control | the displacement-map technique in section 5 | large panels, anything holding body text |

## 2. Text morphing: torph

`npm i torph` (checked at 0.2.0, MIT, no dependencies; React 18+, Vue 3+, Svelte 5+ or vanilla). It diffs the old and new string and moves the characters they share, so "Continue" becoming "Confirm" keeps what the two words have in common and only the rest travels. This is the implementation of the label-morph rule in `motion.md` (continuity section).

```tsx
import { TextMorph } from "torph/react";

<button>
  <TextMorph>{step === "review" ? "Confirm" : "Continue"}</TextMorph>
</button>
```

```js
import { TextMorph } from "torph";                       // vanilla
const morph = new TextMorph({ element: document.getElementById("status") });
morph.update("Saved");
```

- Vue: `<TextMorph :text="text" />` from `torph/vue`. Svelte: `<TextMorph {text} />` from `torph/svelte`.
- Options: `duration` in ms (default 400), `ease` as a CSS easing string or a spring `{ stiffness, damping, mass }` (a spring ignores `duration`), `locale`, `disabled`, `decimals` for numeric values, and `onAnimationStart` / `onAnimationComplete`. The default curve is `cubic-bezier(0.19, 1, 0.22, 1)`.
- Reduced motion is respected by default (`respectReducedMotion`); leave it on.
- 400ms is long for product UI. For a button label or status chip set `duration` to 200 to 250, in line with the text-swap row in `motion.md`.
- Plugins change how text is cut and how it moves, imported one by one, for example `import { mask } from "torph/plugins/mask"` then `plugins={[mask()]}`. The set includes `countup`, `odometer`, `roll`, `slot`, `words`, `blur`, `scramble`, `typewriter` and others. The plain default suits product UI; the showier plugins belong to the rare tier in `delight.md`.
- The button or chip around a morphing label will change width. Let the container's width animate with it or reserve the wider size, otherwise neighbours jump.
- For numbers that tick (prices, counters), a dedicated number component such as `number-flow` is the alternative; use whichever the project already has.
- Use it where the change matters (a safe verb becoming a committing one, a count on a button, "Saving" to "Saved"). Routine label changes can simply swap.

## 3. Command menu: cmdk

`npm i cmdk` (checked at 1.1.1, MIT; React 18 or 19; repository at github.com/dip/cmdk). An unstyled, composable command menu that also works as an accessible combobox. You render items; it filters, sorts and handles keyboard navigation.

```tsx
import { Command } from "cmdk";

<Command.Dialog open={open} onOpenChange={setOpen} label="Command menu">
  <Command.Input placeholder="Search or run a command" />
  <Command.List>
    <Command.Empty>No results.</Command.Empty>
    <Command.Group heading="Projects">
      <Command.Item keywords={["new", "add"]} onSelect={createProject}>Create project</Command.Item>
    </Command.Group>
  </Command.List>
</Command.Dialog>
```

- Open it on Cmd+K and Ctrl+K with a `keydown` listener that calls `preventDefault()` and toggles `open`.
- `Command.Dialog` composes Radix Dialog; pass `label` so the menu has an accessible name. Use bare `Command` for an inline list, or inside a popover for a combobox.
- Style through the data attributes: `[cmdk-root]`, `[cmdk-input]`, `[cmdk-list]`, `[cmdk-item]` with `[data-selected]` and `[data-disabled]`, `[cmdk-group]`, `[cmdk-group-heading]`, `[cmdk-separator]`, `[cmdk-empty]`, `[cmdk-loading]`.
- Each item's `value` is inferred from its text; give an explicit `value` when the text is not unique, and `keywords` for aliases. For server-side search set `shouldFilter={false}` and render the results you have. `loop` makes the arrow keys wrap. A custom `filter(value, search, keywords)` returns a rank from 0 to 1.
- The list exposes its height as `--cmdk-list-height`, so the panel can resize smoothly as results change:

```css
[cmdk-list] { height: var(--cmdk-list-height); max-height: 400px;
              transition: height 100ms ease; scroll-padding-block: 8px; }
```

- Nested pages (choosing "Change theme" shows the themes) are plain state: keep a stack of page names, render items per page, and go back on Escape, or on Backspace when the search is empty.
- `useCommandState((s) => s.search)` reads internal state, for example to show the query in the empty message.
- **Craft rules.** A command menu is keyboard-triggered and used constantly, so it opens and closes with no animation or a very short opacity change, and the selected-row highlight is instant (`motion.md`, section 1). Items show their shortcut on the trailing edge. The first result is selected by default so Enter always does something. Groups are hidden rather than unmounted when filtered out, which matters for `:first-child` style rules.

## 4. Haptics: web-haptics

`npm i web-haptics` (checked at 0.0.6, MIT; React, Vue, Svelte or vanilla). A small wrapper for haptic feedback on the mobile web. It is early (0.0.x), so pin the version.

```tsx
import { useWebHaptics } from "web-haptics/react";

const { trigger, isSupported } = useWebHaptics();
<button onClick={() => { save(); trigger("success"); }}>Save</button>
```

```js
import { WebHaptics } from "web-haptics";                // vanilla
const haptics = new WebHaptics();
haptics.trigger("nudge");
```

- Presets: `success` (two taps), `nudge` (a strong tap then a soft one), `error` (three sharp taps), `buzz` (one long vibration). Custom input: a duration in ms, an on/off `number[]`, or `[{ duration, intensity, delay }]`. `trigger(input, { intensity })` takes 0 to 1, default 0.5. `cancel()` stops a pattern; call `destroy()` on teardown outside React.
- `WebHaptics.isSupported` reports the Vibration API. Where that is missing the library appears to fall back to a hidden switch input to produce a tap; this was read from the built code, not confirmed on a device, so test on a real iPhone before relying on it.
- `{ debug: true }` plays a sound in place of the vibration so patterns can be tuned on a desktop.
- Call it from inside a user gesture handler. Browsers ignore vibration that is not tied to one.
- **Where it belongs** (`delight.md`, sound and haptics): one short tap for a physical-feeling event, such as a toggle thrown, a snap point reached, an item dropped into place, a reaction received, a destructive action completing. `success` and `error` only for outcomes the user is waiting on. Never on hover, scroll, typing or routine navigation; never as the only signal; and give the product a setting to turn it off.
- The Vue composable is `useWebHaptics` from `web-haptics/vue`; Svelte uses `createWebHaptics` from `web-haptics/svelte` and needs `destroy` in `onDestroy`.

## 5. Refractive glass

A technique rather than a package: the "liquid glass" look of light bending through a curved lens, done so that it works in Chromium, Safari and Firefox. Ordinary frosted panels (`backdrop-filter`) are covered in `color-and-surfaces.md`; this is for a lens that visibly bends what is under it.

**How it works.** Put the content inside the glass element and bend that content's own pixels with an SVG `feDisplacementMap`. The filter takes two inputs: the painted content, and a displacement map generated from the lens's size and shape. The map's red channel says how far each pixel shifts horizontally and its green channel vertically; everywhere outside the lens it holds the neutral value, so only the region under the lens moves. Extra passes add a faint colour fringe at the edge and a specular highlight. Because the real content is being displaced, and nothing is sampled from behind the element, text under the lens stays selectable and links stay clickable.

Approaches that do not hold up: an SVG filter used inside `backdrop-filter` (Chromium only), and drawing HTML into a canvas (behind a flag).

**Where to use it.** Small lenses on controls, where the lens moves and produces a travelling highlight:

| Component | What the lens does |
|---|---|
| Switch | The thumb is the lens, bending a copy of the track's fill |
| Slider | The handle is the lens over the fill, with a much weaker bend, because the fill must stay readable as a value |
| Segmented control | The lens is the selection indicator, moving between options on a spring |
| Controls over video or imagery | Each control carries its own lens over the live picture |

- **Refract a dedicated layer when legibility matters.** For a switch or segmented control, bend a highlighted copy of the fill or the options, not the labels themselves, so the selected label reads clearly whatever sits behind it.
- **Match bend strength to the job.** Strong where the lens is only a highlight; a fraction of that where a value or label must be read through it.
- **Controls over moving footage** rely on their rim light and specular highlight to stay crisp against any frame.

**Performance and browser quirks.**

- Regenerate the map only when the lens changes shape. When it only moves, shift the filter region; dragging then stays cheap even on a phone.
- A rounded-rectangle lens is symmetric in four quadrants. Compute one quadrant and mirror it, negating X across the vertical axis and Y across the horizontal one, which cuts generation to a quarter.
- Safari caches filter output by filter ID. Give the filter a new ID on every map update or the glass freezes mid-motion.
- Safari has a ceiling on the size of the element a filter can process and tiles or drops the effect beyond it. Keep the refracted element small and simple.
- Safari will not apply an SVG filter to a playing `<video>`, and a canvas has no DOM to filter. For those, feed the same displacement map to a WebGL shader that samples the video or canvas as a texture. The map is the portable part; the renderer changes with the medium.
- Limiting the highlight pass to the lens region is cheaper but flickers at the edge in Chromium; restrict it only in Safari.

**Judgement.** This is a signature effect and belongs with the one or two things a product is known for (`delight.md`, section 8), not on every surface. It is expensive, it is never used for a panel of text, and it needs a plain fallback: under `prefers-reduced-transparency: reduce` or `prefers-contrast: more`, drop the filter and render the solid control. That fallback is this skill's requirement; confirm it on the target browsers, since nothing here was run.

## 6. Pointing at feedback: Agentation

`npm i agentation` adds an overlay on a local dev page for clicking any element, pausing an animation mid-transition and leaving a note. It outputs markdown containing the selector, class names, position and the note. When the user pastes that output, search for the exact selector it names and act on the note; do not reinterpret which element was meant. See the feedback loop in `SKILL.md`.

## 7. Companion skills

These are installed alongside this skill and do a job it does not duplicate. Use them by name when they are available; if one is missing, say so and carry on with the references here.

| Skill | Use it for |
|---|---|
| `ordinary-interfaces` and its `scan`, `rule`, `contrast`, `space`, `a11y`, `review` commands | Checkable values with their evidence grade, and the accessibility gate. See the precedence rules in `SKILL.md` |
| `stageshow` | Faux product UI and animated product demos for marketing |
| `sad-paths` | Enumerating and enforcing the non-happy states of a screen |
| `dataviz` | Charts and dashboards |
| The brand skill for the product in hand | Brand direction, palette and type choices specific to that brand |
