# Motion implementation

How to build an animation so it behaves correctly: which mechanism to use, working patterns for CSS, Motion for React, SVG and scroll, how to stay inside the frame budget, and how to diagnose motion that feels or behaves wrong.
Read this when writing or fixing animation code. Whether to animate, which easing and duration, choreography and gesture feel are decided in `motion.md`; this file assumes those decisions are made.

**Contents:** 1 Pick the mechanism · 2 CSS transitions · 3 CSS keyframes · 4 Enter and exit without a library · 5 Transforms and transform-origin · 6 clip-path and mask · 7 View Transitions · 8 Motion for React · 9 SVG · 10 Scroll · 11 Performance · 12 Reduced motion · 13 Choosing a library · 14 Debugging procedure · 15 Common mistakes

## 1. Pick the mechanism

Check `package.json` first. If an animation library is already installed, use it; adding a second one is a defect, not a choice.

| The animation | Build it with | Reason |
| --- | --- | --- |
| Hover, press, open/close, any user-driven state change | CSS transition | Retargets from the current value, so reversing mid-flight glides instead of snapping |
| Re-triggered while still running (stacking toasts, toggles) | CSS transition or a spring | Keyframes restart from frame one and cause a jump |
| Infinite loop (spinner, marquee, orbit) | `@keyframes` + `infinite` | Nothing to interrupt; `linear` is correct here |
| Runs once on its own (page intro, staggered text) | `@keyframes` with `backwards`/`both` fill | No JS, no mounted flag |
| Enter of a newly rendered element | Transition + `@starting-style` | No effect or state needed |
| Exit inside a headless primitive (Radix, Base UI) | CSS on the primitive's state attributes | The primitive delays unmount until the CSS finishes |
| Exit of a React element anywhere else | Motion `AnimatePresence` | The node is gone; CSS has nothing left to animate |
| Morph between elements, reorder, animate `flex-direction` | Motion `layout` / `layoutId` | CSS cannot interpolate layout |
| Drag, momentum, velocity-preserving interruption | Motion springs and `drag` | CSS `linear()` only approximates a spring and carries no velocity |
| Must stay smooth while the main thread is busy | CSS, or `element.animate()` when logic lives in JS | Compositor-driven; a rAF-driven library is not |
| Full-page or cross-route swap, theme wipe | View Transitions API | Snapshots the old state for you |
| Scroll reveal / scroll-linked progress | `IntersectionObserver` / CSS `animation-timeline` | Neither needs a dependency or a scroll listener |

Mixing CSS and Motion in one project is normal: CSS for simple and compositor-critical motion, Motion for dynamic, gesture-driven or layout motion.

## 2. CSS transitions

- List properties explicitly: `transition: 150ms ease; transition-property: background-color, border-color, transform;`.
- Declare the transition on the base state. On `:hover` only, the way back is instant.
- Never `transition: all`. It animates properties you did not intend, including layout and paint properties added later, and hides the cost from review.
- Write the easing explicitly, even `ease`; readers assume the default is `linear`. Put `transition-delay` on its own line, since a fourth shorthand value reads like a duration.
- The declaration on the target state governs the trip into that state, so the two directions can differ when they mean different things:

```css
.hold-fill { clip-path: inset(0 100% 0 0); transition: clip-path 200ms ease-out; }      /* release: fast */
.button:active .hold-fill { clip-path: inset(0); transition: clip-path 1.5s linear; }  /* hold: even progress */
```

- Gate hover motion so a tap on touch does not leave a stuck hover state, and mirror informational hover reveals on keyboard focus (Tailwind v4 gates `hover:` by default):

```css
@media (hover: hover) and (pointer: fine) { .card:hover .details { transform: translateY(0); } }
.card:focus-visible .details { transform: translateY(0); }
```

- Hover flicker: if the hovered element itself moves, it leaves the cursor, loses `:hover` and oscillates. Keep the hover target still and transform an inner child.

## 3. CSS keyframes

```css
@keyframes rise { from { opacity: 0; transform: translateY(12px); } }
.item {
  animation: rise 500ms cubic-bezier(0.19, 1, 0.22, 1) backwards;
  animation-delay: calc(var(--i) * 40ms);
}
```

- Omit `from` or `to` and the element's own computed value fills in. An exit keyframe with only `to` starts from wherever the element is.
- `forwards` holds the last frame; without it the element snaps back when the end state differs from its resting style. `backwards` applies the first frame during the delay; without it every staggered item flashes in place before its turn. `both` does both.
- `animation-play-state: paused` pauses; transitions cannot pause.
- Re-adding the same class does not replay. In React change the element's `key`; in plain JS remove the class, force a reflow (`el.offsetWidth`), re-add.
- More than a handful of steps, or anything depending on runtime values, belongs in Motion or WAAPI.
- Text stagger: wrap each unit in a `span` with `display: inline-block` (inline boxes ignore transforms), set `--i` inline, put `overflow: hidden` on the line if units rise from below, and keep the step small (about 30ms per character) because delays accumulate. Uniform versus varied stagger is a choreography call; see `motion.md`.

## 4. Enter and exit without a library

`@starting-style` defines the style an element transitions from on its first rendered frame, so no mounted flag is needed:

```css
.toast {
  opacity: 1;
  transform: translateY(0);
  transition: opacity 300ms ease, transform 300ms ease;
  @starting-style { opacity: 0; transform: translateY(100%); }
}
```

`display` flips instantly unless told to wait. For an exit to `display: none`, list `display` (and `overlay` for top-layer elements) with `allow-discrete` so the element stays rendered until the other properties finish. The base rule is the exit state; the open rule holds the visible state and the starting style:

```css
[popover] {
  opacity: 0;
  transform: scale(0.95);
  transition: opacity 150ms ease-out, transform 150ms ease-out,
              display 150ms allow-discrete, overlay 150ms allow-discrete;
}
[popover]:popover-open {
  opacity: 1;
  transform: scale(1);
  @starting-style { opacity: 0; transform: scale(0.95); }
}
```

The same shape works for `dialog[open]` and `::backdrop`. Where `overlay` or `allow-discrete` is unsupported the exit cuts, which is an acceptable fallback. Keep `@starting-style` inside or after the open-state rule so order and specificity do not override it. If `@starting-style` itself is unavailable, render hidden and flip a `data-mounted` attribute in an effect.

Headless primitives keep the node mounted until the CSS animation or transition on it ends:

```css
/* Radix: keyframes keyed on data-state */
.content[data-state="open"]   { animation: pop-in 150ms ease-out; }
.content[data-state="closed"] { animation: pop-out 120ms ease-out; }
@keyframes pop-in  { from { opacity: 0; transform: scale(0.95); } }
@keyframes pop-out { to   { opacity: 0; transform: scale(0.95); } }
```

Base UI uses a transition instead: put the hidden values on `.popup[data-starting-style], .popup[data-ending-style]`. Prefer that form when the popup can be toggled quickly. For tooltips opened in sequence, Base UI marks later ones with `data-instant`; set `transition-duration: 0ms` there so sweeping a toolbar does not animate each one.

Height to `auto` does not interpolate by default. Options, in order: transition `grid-template-rows: 0fr` to `1fr` on a wrapper whose child has `overflow: hidden; min-height: 0`; opt in with `interpolate-size: allow-keywords` where supported; or measure in JS (section 8). All three animate layout, so confine them to small, isolated regions.

## 5. Transforms and transform-origin

- Percentages in `translate` refer to the element's own size. `translateY(100%)` hides a sheet of any height; a pixel value fits one size only. Include any margin or border-like shadow: `translateY(calc(100% + var(--gap)))`. If the moving thing is smaller than its clipping container (an icon in a button), 100% will not clear the edge; use about 150%.
- Order matters: `rotate() translateX()` and `translateX() rotate()` end in different places. The individual `translate`, `rotate`, `scale` properties apply in a fixed order and transition independently, so one state cannot overwrite another's transform.
- `scale` scales children, text and radius together, which is right for press feedback and is why `scaleX`/`scaleY` alone look distorted. Inline elements need `display: inline-block` before any transform applies.
- Popovers, menus and tooltips scale from their trigger, not their center. Use the positioning library's variable: `transform-origin: var(--radix-popover-content-transform-origin)` (Base UI: `var(--transform-origin)`). A centered modal has no trigger anchor and keeps `center`.
- Index-driven stacks take any count without `nth-child` rules: `transform: translateY(calc(var(--i) * -12%)) scale(calc(1 - var(--i) * 0.05))` with the front item at `--i: 0`. With unequal heights percentages break; measure and offset by the summed heights in front.
- 3D: `perspective` goes on the parent and `translateZ` is invisible without it. Add `transform-style: preserve-3d` on the parent when a child must pass behind a sibling, and `backface-visibility: hidden` on flip faces. An orbit is `rotateY(a) translateZ(r) rotateY(-a)`; the trailing counter-rotation keeps the item facing forward.

## 6. clip-path and mask

`clip-path` hides part of an element without touching layout and animates cheaply, so prefer it over `width`/`height` for reveals. `inset(top right bottom left)` does most of the work: `inset(0)` is fully visible, `inset(0 100% 0 0)` hidden from the right, `inset(0 round 12px)` clipped with rounded corners. Both ends must use the same shape function or nothing interpolates.

| Effect | Technique |
| --- | --- |
| Image or section reveal | `inset(0 0 100% 0)` to `inset(0)`; the box is already laid out, so nothing shifts |
| Before/after slider | Stack two images; set `inset(0 calc(100% - var(--pos)) 0 0)` on the top one from the drag position |
| Tab highlight with exact text color | Overlay a second, fully active-styled copy of the tab list (`aria-hidden`, `pointer-events: none`), clip it to the active tab's rect and transition `clip-path: inset(0 var(--right) 0 var(--left) round 8px)`; there is no color transition to synchronize |
| Hold-to-confirm fill | Clipped overlay holding a recolored copy of the label, with the asymmetric transitions from section 2 |
| Circular reveal | `circle(0 at var(--x) var(--y))` to `circle(150% at var(--x) var(--y))` |

Content inside a fully clipped element is still focusable; add `inert` or `visibility: hidden` once it is hidden.

Use `mask-image` when the edge must be soft, for example scroll-edge fades: `mask-image: linear-gradient(to bottom, transparent, #000 24px, #000 calc(100% - 24px), transparent)`. Gradient stops do not interpolate by themselves; to animate a soft wipe, register the stop as a typed custom property and transition that:

```css
@property --reveal { syntax: "<percentage>"; inherits: false; initial-value: 0%; }
.wipe {
  mask-image: linear-gradient(to right, #000 var(--reveal), transparent calc(var(--reveal) + 15%));
  transition: --reveal 600ms ease-out;
}
.wipe.is-visible { --reveal: 100%; }
```

Animated masks repaint every frame: keep the masked element small, and use `clip-path` whenever a hard edge is acceptable.

## 7. View Transitions

Use for swaps where old and new DOM never coexist: route changes, theme switches, list-to-detail morphs without a React animation library.

```js
function swap(update) {
  const reduce = matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (!document.startViewTransition || reduce) return update();
  document.startViewTransition(update); // in React, apply the state change with flushSync inside update
}
```

```css
/* theme wipe: hold the old snapshot still, reveal the new one over it */
::view-transition-old(root) { animation: none; }
::view-transition-new(root) { animation: wipe 400ms ease-out; mix-blend-mode: normal; }
@keyframes wipe { from { clip-path: inset(0 0 100% 0); } }
```

- Shared element: give the old and new element the same `view-transition-name` and tune it with `::view-transition-group(name) { animation-duration: 300ms; }`. The name must be unique among rendered elements at capture time; a duplicate aborts the whole transition. Assign it only to the element involved, just before starting.
- Cross-document navigation opts in on both pages with `@view-transition { navigation: auto; }`.
- Snapshots are flat images, the page ignores input until the transition ends, and a new transition cuts the running one short. Keep them at or under about 300ms and off rapidly toggled or draggable UI.
- Duplicating the page and clipping one copy also produces a theme wipe; treat that as a prototype technique only.

## 8. Motion for React

```jsx
import { motion, AnimatePresence, MotionConfig, useReducedMotion } from "motion/react";
```

The package is `motion`; `framer-motion` is the old name for the same API. Motion components need `"use client"` under React Server Components.

**Transitions.** With no `transition`, `x`, `y`, `scale`, `rotate` get a spring and `opacity` and colors get a tween. Springs take a time form or a physics form; do not mix them:

```jsx
transition={{ type: "spring", duration: 0.4, bounce: 0 }}             // time form, no overshoot
transition={{ type: "spring", stiffness: 300, damping: 30, mass: 1 }}  // physics form
```

A spring that wobbles or looks buggy is under-damped: raise `damping` or lower `bounce`. Lower `mass` (about 0.1) makes a follower track its input tightly. When several parts of one component move together, set the transition once with `<MotionConfig transition={…}>` so they share a clock, instead of repeating a constant per element.

**AnimatePresence.**

```jsx
const variants = {
  enter:  (dir) => ({ x: `${110 * dir}%`, opacity: 0 }),
  center: { x: "0%", opacity: 1 },
  exit:   (dir) => ({ x: `${-110 * dir}%`, opacity: 0 }),
};

<AnimatePresence mode="popLayout" initial={false} custom={dir}>
  <motion.div key={step} custom={dir} variants={variants} initial="enter" animate="center" exit="exit" />
</AnimatePresence>
```

- `AnimatePresence` stays mounted and wraps the conditional. The leaving element is its direct child and has a `key` that changes; no key change means no unmount and no exit.
- `initial={false}` stops the first paint from animating.
- `popLayout` runs exit and enter together and takes the exiting node out of flow so siblings reflow (label swaps, steps, list removal). `wait` finishes the exit before the enter (icon swaps, where two overlapping icons look wrong). With `popLayout` the container needs a non-static `position` and a custom component child must forward its ref.
- An exiting element keeps the props of its last render. Pass fresh data through `custom` on both `AnimatePresence` and the child, as above; set the direction in the same handler that changes the step. Use 110% rather than 100% so the panel fully clears its container.

**Variants** propagate by name to `motion` children, so a parent orchestrates without passing props:

```jsx
const list = { hidden: {}, shown: { transition: { delayChildren: stagger(0.05) } } }; // stagger from "motion/react"; older versions: staggerChildren: 0.05
const item = { hidden: { opacity: 0, y: 8 }, shown: { opacity: 1, y: 0 } };
// <motion.ul variants={list} initial="hidden" animate="shown"> … <motion.li variants={item} />
```

**Layout animations.**

- `layout` animates between two real layouts. Change actual styles (class, inline style, DOM order), not `animate`; Motion measures before and after and plays the difference as a transform.
- Siblings that get pushed need `layout` too, or they jump while the main element glides. Use `layout="position"` on text that must not stretch.
- A matching `layoutId` on an element that unmounts and one that mounts morphs between them (tab indicator, card to detail, button to popover): `{active && <motion.div layoutId="indicator" />}`. Scope ids with `LayoutGroup id` when the component can appear twice on a page.
- The morph scales the element, which warps `border-radius` and `box-shadow`. Motion corrects them only when set as inline pixel style: `style={{ borderRadius: 12 }}`, not a class or `rem`.
- You cannot shape the path of a shared-layout morph. For extra movement, animate a parent wrapper and let the children ride along.
- Inside a scrolling container add `layoutScroll` to the scroller so measurements include its offset.

**Dynamic height.** Motion cannot animate from one `auto` height to another. Measure an inner element and animate the outer one:

```jsx
const [ref, bounds] = useMeasure(); // react-use-measure, or a small ResizeObserver hook

<motion.div animate={{ height: bounds.height || "auto" }}>
  <div ref={ref} className="p-4">
    {content}
    <motion.div layout className="actions" />
  </div>
</motion.div>
```

The ref and the animated height go on different elements, or the outer one freezes at its last animated height. Padding sits on the measured inner element so the number includes it. The first measurement is 0, hence the `"auto"` fallback. A footer below changing content stays inside the measured element with `layout` so it travels on the same transition.

**Motion values** update the DOM without re-rendering. Use them for anything driven per frame; never mirror pointer or scroll position into React state.

```jsx
const x = useSpring(0, { stiffness: 400, damping: 40 });
const opacity = useTransform(x, [0, 200], [1, 0]);
const clip = useMotionTemplate`inset(0 ${pct}% 0 0)`; // a plain template literal would never update
// onPointerMove: x.set(e.clientX - rect.left)   render: <motion.div style={{ x, opacity, clipPath: clip }} />
```

Use `useMotionValue` when the value must follow the finger exactly (drag-linked scale or opacity) and `useSpring` when it should chase a target with some life. Give "reset to rest" a softer spring than tracking; at tracking stiffness a reset reads as a snap.

**Gestures.**

```jsx
<motion.div drag="y" dragConstraints={{ top: 0, bottom: 0 }} dragElastic={0.2} whileTap={{ scale: 0.97 }}
  onDragEnd={(_, info) => { if (info.offset.y > 120 || info.velocity.y > 500) close(); }} />
```

Dismiss on distance or velocity so a short fast flick counts. `drag` keeps momentum after release; set `dragMomentum={false}` for plain repositioning. `dragConstraints` also accepts a ref to a bounding element. For a bottom sheet with snap points, focus trapping and scroll locking, use an existing drawer component. Thresholds and feel are in `motion.md`.

**Other.** `useAnimate()` gives imperative, selector-based sequencing; reserve it for orchestrating many elements across events, and stop running animations before restarting a sequence. Where bundle size matters, use `LazyMotion` with `domAnimation` and `m` components from `motion/react-m`.

## 9. SVG

- Keep a `viewBox` so values are resolution-independent, and set `overflow: visible` on the `<svg>` when anything scales or overshoots.
- Zero-size shapes (`r="0"`, `width="0"`, a line with identical endpoints) do not render, so they cannot be a visible start state; animate `opacity` or `scale`.
- Line drawing: add `pathLength="1"` to the path so the CSS is independent of its real length. Make the gap slightly longer than the dash, or round caps peek through while hidden. Chain strokes with `animation-delay`. In Motion: `<motion.path initial={{ pathLength: 0 }} animate={{ pathLength: 1 }} />`.

```css
path { stroke-dasharray: 1 1.1; stroke-dashoffset: 1; animation: draw 600ms ease-out forwards; }
@keyframes draw { to { stroke-dashoffset: 0; } }
```

- Transform origin: in CSS an SVG element's origin is measured from the viewBox, and `center` means the viewBox center. Choose explicitly: `transform-box: fill-box; transform-origin: center` to pivot on the element's own box, or a viewBox coordinate such as `transform-origin: 50px 50px`.
- Motion applies `fill-box` and a centered origin to SVG elements by default. To rotate around a distant point set `style={{ transformBox: "view-box" }}` with a pixel `transformOrigin`; if an origin given in `style` is ignored, supply it through `initial`.
- Morphing `d` only works when both paths have the same commands in the same order. Otherwise use a path-interpolation library or crossfade.
- Shakes and pulses are keyframe arrays with decaying, alternating values: `animate={{ rotate: [0, 16, -12, 8, -5, 2, 0] }}`. Put the transform on a wrapping `<g>` so nested parts move together.
- Ambient loops: give layers durations that do not divide evenly (3s and 4s) so they never visibly sync, use `repeatType: "reverse"` with ease-in-out, and delay attention loops a couple of seconds.
- Busy scenes with filters drop frames. After measuring, promote and isolate only the animated nodes: `[data-animate] { will-change: transform; contain: layout style paint; }`.

### Morphing icons built from lines

For icons that must turn into one another (menu to close, play to pause, arrow to check), draw every icon with the same fixed number of `<line>` elements and animate their endpoints. An icon that needs fewer lines collapses the spares to a zero-length point at the centre with `opacity: 0`, so every icon has the same structure and any pair can interpolate. This snippet is untested; build the judging page described in `motion.md` before trusting it.

```tsx
import { motion } from "motion/react";

type Line = { x1: number; y1: number; x2: number; y2: number; opacity?: number };
type Icon = { lines: [Line, Line, Line]; rotate?: number };
const HIDDEN: Line = { x1: 7, y1: 7, x2: 7, y2: 7, opacity: 0 }; // 14x14 viewBox centre

const ICONS: Record<string, Icon> = {
  menu:  { lines: [{ x1: 2, y1: 4, x2: 12, y2: 4 }, { x1: 2, y1: 7, x2: 12, y2: 7 }, { x1: 2, y1: 10, x2: 12, y2: 10 }] },
  plus:  { lines: [{ x1: 7, y1: 2, x2: 7, y2: 12 }, { x1: 2, y1: 7, x2: 12, y2: 7 }, HIDDEN], rotate: 0 },
  cross: { lines: [{ x1: 7, y1: 2, x2: 7, y2: 12 }, { x1: 2, y1: 7, x2: 12, y2: 7 }, HIDDEN], rotate: 45 },
};

export function MorphIcon({ name }: { name: keyof typeof ICONS }) {
  const icon = ICONS[name];
  return (
    <motion.svg viewBox="0 0 14 14" width={14} height={14} fill="none" stroke="currentColor"
      strokeWidth={1.5} strokeLinecap="round" initial={false} animate={{ rotate: icon.rotate ?? 0 }}>
      {icon.lines.map((l, i) => (
        <motion.line key={i} initial={false} animate={{ ...l, opacity: l.opacity ?? 1 }} />
      ))}
    </motion.svg>
  );
}
```

- Icons that are one shape at different angles (the four arrows, the four chevrons, plus and cross) share coordinates and differ only in `rotate`. Rotating keeps the lines straight; interpolating their coordinates bends them through awkward in-between shapes.
- Keep line order consistent across icons (for example top, middle, bottom) so a line travels to its nearest counterpart instead of crossing the others.
- `initial={false}` stops the icon animating in from nothing on first render.

## 10. Scroll

Decide which kind it is; they are not interchangeable. A triggered reveal starts a normal timed animation when a threshold is crossed. A scroll-driven animation uses scroll position as its clock, so it has no duration and uses `linear`; easing or smoothing makes it lag behind the scrollbar.

**Triggered reveal.**

```css
.reveal { transition: opacity 500ms ease-out, transform 500ms cubic-bezier(0.19, 1, 0.22, 1); }
.reveal[data-reveal="pending"] { opacity: 0; transform: translateY(12px); }
```

```js
const io = new IntersectionObserver((entries) => {
  for (const e of entries) {
    if (!e.isIntersecting) continue;
    e.target.dataset.reveal = "done";
    io.unobserve(e.target);                       // once only
  }
}, { rootMargin: "0px 0px -10% 0px" });           // fire slightly inside the viewport
document.querySelectorAll(".reveal").forEach((el) => { el.dataset.reveal = "pending"; io.observe(el); });
```

- JS applies the hidden state, so content is visible if the script fails or never runs.
- Unobserve after firing; replaying on every pass makes content flicker during normal reading.
- Do not scroll-reveal anything in the initial viewport, and do not both reveal a container and stagger its children.
- With Motion present: `useInView(ref, { once: true, margin: "-100px" })`. Reveal images with `clip-path`, not `height`, so nothing below shifts.

**Scroll-driven.** CSS first; it runs off the main thread and stays attached to the scrollbar while the page is busy.

```css
@supports (animation-timeline: view()) {
  .figure {
    animation: fade-up linear both;
    animation-timeline: view();          /* scroll(root) for page progress */
    animation-range: entry 0% cover 40%;
  }
}
```

Declare `animation-timeline` after the `animation` shorthand, which resets it. The unsupported fallback is the finished, static state. Use Motion's `useScroll({ target: ref, offset: ["start end", "end start"] })` with `useTransform` only when progress feeds React logic or combines with springs; it runs on the main thread.

- Parallax: transforms only, decorative layers only, layer difference at most about 15% of scroll distance, off on small screens and under reduced motion.
- Pinned storytelling sections: progress maps monotonically, pinned length at most 2 to 3 viewport heights, and continuing to scroll always exits.
- Never hijack scrolling or rewrite wheel deltas; native scroll responsiveness is worth more than a floaty effect.

## 11. Performance

Budget: 16.7ms per frame at 60Hz, about 8ms at 120Hz. Two things decide whether you hold it: how much work each frame costs, and whether the main thread can block it.

| Tier | Properties | Instead animate |
| --- | --- | --- |
| Composite (cheapest, can run off the main thread) | `transform`, `opacity`; in current engines usually `filter`, `clip-path` | |
| Paint (redraw every frame) | `box-shadow`, `border-radius`, `color`, `background`, masks | Opacity of a pseudo-element carrying the final shadow, or `filter: drop-shadow()`; `clip-path: inset(0 round Npx)` for radius |
| Layout (re-measure, then paint) | `width`, `height`, `padding`, `margin`, `top`/`left`, `grid-template-*` | `scale` or a `clip-path` reveal to resize; `translate` to move |

- A layout animation on an absolutely positioned leaf may be fine, but the transform version looks the same and cannot regress on a weaker device. Layout properties also push neighbors, usually an unwanted side effect.
- Where it runs: CSS and WAAPI animations of composite properties can run on the compositor. Anything computed in JS per frame cannot. Motion hands `opacity`, `filter`, `clipPath` and a full `transform` string to WAAPI; the `x`/`y`/`scale`/`rotate` shorthands and all layout animations stay on the main thread:

```jsx
<motion.div animate={{ x: 100 }} />                         // main thread
<motion.div animate={{ transform: "translateX(100px)" }} /> // can be accelerated
```

- Use the shorthands by default for readability. Switch to the string form or plain CSS for motion that plays during navigation, data loading or hydration. Acceleration is granted by the browser and can be withheld silently; test it.
- React: do not drive frames through state. `setState` in a pointer, scroll or rAF handler re-renders every frame; write `ref.current.style.transform` or a motion value.
- Layout thrash: reading layout (`getBoundingClientRect`, `offsetHeight`, `getComputedStyle`) after writing styles forces a synchronous layout. Read first, then write; measure once at gesture start, not on every move; never alternate reads and writes in a loop.
- CSS variables: changing a custom property on a container recalculates style for every descendant, so a drag that writes `--offset` on a list wrapper slows as the list grows (noticeable past roughly 20 items). Write `transform` directly on the moving element. Suspect this whenever a transform-only animation degrades with content size.
- Long lists: animate only what is visible (stagger the first 10 or so and let the rest appear), skip per-item `layout` on lists of hundreds, and give off-screen rows `content-visibility: auto`.
- `will-change`: browsers already promote elements while they animate `transform` or `opacity`. Add `will-change: transform` only to fix an observed problem (a 1px shift or text flicker at the start or end, stutter on a large filtered element), on that element only, and keep the layer small. Each layer costs GPU memory.
- Blur: animated `filter: blur()` and `backdrop-filter` get expensive fast, especially in Safari. Stay under about 20px; 2 to 5px is enough to soften a crossfade.
- Verify on a real mid-range phone over remote debugging, recording before and after in the Performance panel. Desktop CPU throttling does not model a weak GPU or low memory.

## 12. Reduced motion

Reduced means less movement, not no feedback: keep opacity and color changes; remove translation, scale, rotation and auto-play. Purely decorative motion (ambient loops, parallax, illustration scenes) goes fully static. Avoid the blanket `* { animation-duration: 0.01ms }` reset: it also kills useful fades and leaves JS-driven motion untouched.

```css
.sheet { transition: opacity 200ms ease; }
@media (prefers-reduced-motion: no-preference) {       /* movement as an opt-in enhancement */
  .sheet { transition: opacity 200ms ease, transform 300ms cubic-bezier(0.32, 0.72, 0, 1); }
  html { scroll-behavior: smooth; }
}
@media (prefers-reduced-motion: reduce) {              /* freeze a loop on a representative frame, not frame 0 */
  .loop { animation-play-state: paused; animation-delay: -0.4s; }
}
```

- Animated images: put `media="(prefers-reduced-motion: no-preference)"` on the animated `<source>` elements in a `<picture>` with a static `<img>` fallback, so the animated file is never downloaded.
- Autoplay video: add `autoplay` from JS only when the query is `no-preference`, and always provide a play/pause control.
- Motion: `<MotionConfig reducedMotion="user">` disables transform and layout animation app-wide while keeping opacity and color. For finer control call `useReducedMotion()` once per component and audit every moving property; movement usually hides in three places:

```jsx
const reduce = useReducedMotion();
<motion.div animate={reduce ? {} : { height: bounds.height }}>
  <motion.div variants={reduce ? fadeVariants : slideVariants} initial="enter" animate="center" exit="exit" />
  <motion.div layout={!reduce} />
</motion.div>
```

- Swap in a second, opacity-only variant set instead of patching individual values.
- Without Motion, write the hook with `matchMedia("(prefers-reduced-motion: reduce)")` read inside an effect plus a `change` listener, starting from `false` so server markup matches. Because the first render is always `false`, branch animation values with it and never let it decide what mounts.

## 13. Choosing a library

- CSS: hover, press, simple enter and exit, loops. No springs, no velocity.
- Motion for React (vanilla `motion` outside React): springs, exit of unmounted nodes, layout and shared-element morphs, drag. Costs bundle size and is opaque when it misfires. Do not add it for a fade, a hover or a viewport check.
- GSAP: long scripted timelines on marketing pages. No physical springs and not React-shaped; use its React hook.
- React Spring: fine spring control in a smaller package, at the price of more code.
- Overlays (menu, dialog, popover, tooltip, tabs, select): headless primitives such as Radix or Base UI; toasts: Sonner; drawers: Vaul. Do not hand-roll focus management and keyboard handling to gain animation control; the primitives expose state attributes and origin variables for that. Stay with whichever primitive library is installed.
- Recommend one tool. Treat bundle size as a trade-off to state, not a veto: users perceive the result, not the technique.

## 14. Debugging procedure

1. Reproduce on the device and refresh rate where it feels wrong.
2. Slow it down: DevTools Animations panel at 10 to 25%, or a screen recording stepped frame by frame. Wrong origins, late fades and two-object crossfades become obvious.
3. Classify the symptom with the table and check causes in order.
4. Change one variable, re-record, compare. Settle easing before duration, because the right duration depends on the curve.
5. Confirm at full speed, and again later with fresh eyes. When diagnosing from code without running it, say so, and give fixes as an ordered sequence, not a batch of simultaneous edits.

| Symptom | Check in this order |
| --- | --- |
| Jumps when re-triggered quickly | Keyframes restarting; convert to a transition or spring |
| Exit never plays | Missing or unchanged `key`; `AnimatePresence` inside the conditional; leaving node not a direct child; then try another `mode` |
| Slide exits the wrong way | `custom` not passed to both `AnimatePresence` and the child |
| Corners or shadow warp during a morph | Radius or shadow from a class or `rem`; move to inline pixel `style` |
| Height snaps or freezes | Target is `auto`; ref and animated height on the same element; first measurement of 0 not handled |
| Siblings jump during a layout change | They lack `layout` |
| Animated string never updates | Motion value in a plain template literal; use `useMotionTemplate` |
| Flash of final state before the enter | Hidden state applied after first paint; use `@starting-style`, a CSS initial state or `initial` |
| Delayed items visible early / snap back at the end | Missing `backwards` / missing `forwards` fill |
| Hover oscillates / fires on touch | Hover target is the moving element; missing `(hover: hover) and (pointer: fine)` gate |
| Scales from the wrong place | `transform-origin` not set to the trigger; in SVG, missing `transform-box: fill-box` |
| 1px shift or blurry text at start or end | Layer hand-off; add `will-change: transform` to that element |
| Stutter | Layout or paint property animating (check `transition: all`); main thread busy; per-frame React state; inherited CSS variable; blur over 20px; too many nodes |
| Replays when scrolled back, or on first paint | Observer not unobserved or `once` unset; `initial={false}` missing on `AnimatePresence` |
| Spring wobbles or looks broken | Raise `damping` or drop `bounce` |
| Feels slow, flat or cheap with correct code | Curve, duration or start values; see `motion.md` |

If a crossfade still reads as two separate objects after easing and duration are right, add a 2 to 4px `filter: blur()` during the swap as a last step, never a first one.

## 15. Common mistakes

- [ ] `transition: all`, or a transition declared only on `:hover`.
- [ ] `@keyframes` on something that can be re-triggered mid-animation.
- [ ] Staggered keyframes without `backwards` fill; enter keyframes that snap back without `forwards`.
- [ ] Exit expected from an element that toggles `display: none` without `allow-discrete`, or from a React node removed without `AnimatePresence` or a primitive's state attribute.
- [ ] `AnimatePresence` child without a changing `key`, or `AnimatePresence` placed inside the condition.
- [ ] Direction-aware exit without `custom` on both levels.
- [ ] `layout`/`layoutId` element with a class-based or `rem` border radius.
- [ ] Measuring ref on the same element as the animated height, or animating to `auto` and expecting interpolation.
- [ ] Popover, menu or tooltip scaling from its center instead of the trigger origin variable.
- [ ] SVG rotation without `transform-box: fill-box` or an explicit viewBox origin.
- [ ] Pixel translate where a percentage of own size was needed, or a percentage that forgets the margin.
- [ ] Animating `width`, `height`, `top`, `left`, `margin`, `box-shadow` or `border-radius` where `transform`, `opacity` or `clip-path` gives the same result.
- [ ] Pointer or scroll position stored in React state; a scroll listener used for a viewport check.
- [ ] Per-frame writes to a CSS variable on a container with many descendants.
- [ ] `will-change` shipped preemptively or on many elements; animated blur above about 20px.
- [ ] Scroll reveal that replays, hides content when JS fails, or targets above-the-fold content.
- [ ] Scroll-driven animation given a duration, easing or smoothing; `animation-timeline` declared before the `animation` shorthand.
- [ ] Hover effect not gated for touch; informational hover reveal with no `:focus-visible` equivalent.
- [ ] No reduced-motion path, a blanket kill-all reset, or a reduced variant that still animates height or `layout`.
- [ ] Motion imported from `framer-motion` in new code, or added to the bundle for a fade or hover.
