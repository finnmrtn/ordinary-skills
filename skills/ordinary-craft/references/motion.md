# Motion decisions

Covers the decisions behind UI motion: whether something moves at all, which curve, how long, spring or curve, how it enters and leaves, how groups move together, how it behaves when interrupted or dragged, and what it becomes under reduced motion.
Read it before adding, changing or reviewing any animation or gesture. For CSS, Motion for React, SVG and scroll techniques, performance and debugging, see `motion-implementation.md`.

## Contents

1. [Decide whether it animates](#1-decide-whether-it-animates)
2. [When to remove or reduce](#2-when-to-remove-or-reduce)
3. [Where motion genuinely helps](#3-where-motion-genuinely-helps)
4. [Easing](#4-easing)
5. [Duration](#5-duration)
6. [Springs versus curves](#6-springs-versus-curves)
7. [Enter and exit](#7-enter-and-exit)
8. [Origin, direction, travel and scale](#8-origin-direction-travel-and-scale)
9. [Continuity: transform, do not swap](#9-continuity-transform-do-not-swap)
10. [Choreographing several elements](#10-choreographing-several-elements)
11. [Interruptibility](#11-interruptibility)
12. [Gestures](#12-gestures)
13. [Reduced motion](#13-reduced-motion)
14. [The motion brief](#14-the-motion-brief)
15. [Common mistakes](#15-common-mistakes)

---

## 1. Decide whether it animates

Answer these in order and stop at the first "no". The default answer is no: each animation lowers the value of the others, and people using a product want to finish a task, not watch it.

**Gate 1: who caused it.** State that is settled on load or by the system snaps into place, with no animation on first paint (a toggle's indicator, a switch knob, a restored tab). Only a change the user just caused, or a rare system message, is a candidate.

**Gate 2: how often one person sees it.** Imagine the 50th use of the day, not the demo.

| Frequency | Examples | Decision |
|---|---|---|
| 100+/day, or any keyboard trigger | shortcuts, command palette, arrow-key list navigation, focus jumps, typing | No animation. Any duration reads as input lag. |
| Tens/day | hover, tab and segmented-control switches, sidebar items, list rows, in-app route changes | Instant, or colour/opacity only at 150ms or less. No movement, with one exception: a pointer or touch tab switch may slide its content a few pixels in the direction of the chosen tab (section 9). |
| Occasional | modal, drawer, sheet, toast, popover, step change, confirmation | Standard animation within the duration budget. |
| Rare or first time | onboarding, first success, empty state, celebration, marketing | The delight budget: longer, bouncier, choreographed. |

Two fixed exceptions:
- Press feedback (`scale(0.97)` on `:active`) passes at any frequency, because it makes the interface respond sooner rather than later.
- A selection highlight the cursor or arrow keys sweep across is instant. A fading or sliding highlight trails one step behind the pointer; direct connection beats smoothness.

**Gate 3: name one purpose.** Finish the sentence "this animates so that...".

| Purpose | Example |
|---|---|
| Feedback | a press scale, a tick, a shake on a blocked action |
| Spatial consistency | a menu growing from its trigger, a sheet leaving the way it came |
| State indication | a label swapping to "Saved", a pulse meaning "live" |
| Bridging a jarring change | a toast easing in, height following new content |
| Explanation | a marketing or onboarding sequence that shows how something works |
| Delight | rare tier only, so it stays a surprise |

"It looks good" is not a purpose on anything seen often.

**Gate 4: does it sit between the user and the goal.** Data the user reads or acts on (tables, figures, charts, dashboards) does not move for style. A number may tick from old to new when the user changed it; it does not count up on every mount. Drag, resize and typing are never animated, because the user is already producing the motion.

Marketing pages get more room than product UI: they are seen less often and are mostly non-interactive. Product UI must feel fast.

## 2. When to remove or reduce

When reviewing existing motion, reverse the burden of proof. "It is already there" is not a defence.

Delete outright:
- Enter/exit animation on anything opened by a shortcut.
- Slides or crossfades on tabs, segmented controls, sidebar navigation and in-app route changes.
- Fade-in-on-scroll applied to every section. It holds content back from people who scroll fast and repeats on every visit. One hero entrance can stay.
- Hover scale or lift on cards and rows that are not the primary action.
- Infinite loops on persistent elements (pulsing badges, glowing borders, gradient orbs) that do not signal a live state.
- Charts that redraw from zero and numbers that count up on every mount or refresh; table rows that animate in when data loads.
- Staggered entrances on lists and menus opened many times a day.
- Spinners and skeleton shimmer on operations that resolve in under 300ms. The flash reads as a glitch.

Reduce, keeping the same motion in a smaller form:

| Today | Reduce to |
|---|---|
| Hover with scale, lift or growing shadow | colour or opacity only, 150ms or less |
| Slide or scale entrance on a frequent surface | opacity only, 150ms |
| Over 300ms on something that is not a modal, drawer, sheet or toast | 200 to 250ms, same curve |
| Stagger over 80ms per item or over 300ms total | 30ms per item, or fade the group as one |
| Loop on a persistent element | run once, or keep the static end state |

If the reduced version no longer carries its purpose, delete it.

Do not delete motion that bridges a change (a toast that would otherwise teleport, a panel that shows where it came from). Removing it trades a slow interface for a disorienting one.

Check what depends on an animation before removing it, because removal is not find-and-replace:
- A hidden start state (`opacity: 0` in a base class, an `initial` prop, a reveal class waiting for an observer) leaves the element invisible forever. Remove it with the animation.
- Code that waits for the animation (`animationend`, `transitionend`, exit-complete callbacks, timeouts sized to a duration) keeps pausing for motion that no longer exists.
- Focus moved in an animation callback must now move immediately.
- A layout animation may be hiding a layout jump. If the jump appears, keep the animation and report the shift as the real bug.

## 3. Where motion genuinely helps

Look for these shapes; each still has to pass the gate. For a whole app, five to seven additions is a lot.

- A pressable element with a hover state and nothing on `:active`. An interface that reacts to the cursor but not the click feels as if the click was not received.
- Something occasional that appears or vanishes instantly: toast, dialog, popover, drawer.
- A panel anchored to a trigger that scales from its own centre.
- Something that enters from a direction and then only fades out.
- A view that opens from a thumbnail or card but crossfades in full screen. Expanding from the source keeps the eye on the object it was tracking.
- A container whose height jumps between steps; a state swap the user deliberately caused (form to success, selection to confirmation), where motion makes two states read as one object.
- Text whose change alters what the next click does. Morphing it draws attention to the change.
- An instant destructive confirm. Hold-to-confirm gives time back and shows it passing.
- A drag or swipe with no physical response on release; a slow spinner (faster rotation makes the same wait feel shorter).
- A marketing hero that appears all at once, where ordered timing lets the eye read in sequence.

## 4. Easing

Pick the curve before the duration; duration is tuned to the curve.

| Situation | Category | Why |
|---|---|---|
| Entering or leaving the screen; anything the user just caused | ease-out | Moves immediately at the moment the user is watching, then settles. |
| Moving or morphing while both ends stay on screen | ease-in-out | An object already at rest accelerates, then brakes. |
| Hover, colour, background, opacity with no movement | `ease` keyword | Small, slightly asymmetric; the one built-in that is good enough. |
| Constant motion: spinner, marquee, shimmer, progress of a hold | `linear` | It shows time or steady rotation; any other curve misreports how much is left. |
| Breathing loops: skeleton pulse, live ring | `ease-in-out` keyword, alternating | Reads as breathing rather than blinking. |
| Unsure | ease-out | |

Rules:
- Never use ease-in on UI. It delays the first frames, which is exactly when the user is looking, then accelerates into the stop. The same 300ms feels slower.
- Treat `ease-out` and `ease-in-out` as categories, not values. The built-in keywords accelerate too gently, so movement feels flat. Use a real cubic-bezier for anything that moves.
- When an animation feels flat, strengthen the curve before touching the duration.
- Prefer asymmetric curves with a steep start and a long settle; they read like a spring without one.
- Reuse the project's existing easing tokens before adding any. Keep them sorted weakest to strongest per category.

```css
:root {
  --ease-out:        cubic-bezier(0.23, 1, 0.32, 1);       /* default for user-caused motion */
  --ease-out-strong: cubic-bezier(0.19, 1, 0.22, 1);       /* reveals, larger entrances */
  --ease-out-soft:   cubic-bezier(0.25, 0.46, 0.45, 0.94); /* press feedback */
  --ease-in-out:     cubic-bezier(0.645, 0.045, 0.355, 1); /* on-screen moves */
  --ease-in-out-strong: cubic-bezier(0.77, 0, 0.175, 1);   /* large on-screen moves, folds */
  --ease-sheet:      cubic-bezier(0.32, 0.72, 0, 1);       /* edge-attached sheets; pair with 500ms */
  --ease-resize:     cubic-bezier(0.25, 1, 0.5, 1);        /* container height or width changes */
}
```

Alternative: a product may run hover and colour changes on `--ease-out` as well, so there is one curve for everything user-caused. Pick one convention per product.

## 5. Duration

Product UI stays under about 300ms unless size, travel distance or a very steep curve justifies more.

| Element | Duration |
|---|---|
| A fade that carries no news (chart bars on a new range) | 80ms |
| Press feedback | 100 to 160ms |
| Hover colour | 100 to 150ms (300ms feels swimmy) |
| Tooltip, small popover | 125 to 200ms |
| Dropdown, select, menu | 150 to 250ms |
| Text or label swap | 200ms |
| Modal | 200 to 300ms |
| Side panel, small floating drawer | 200 to 270ms |
| Edge-attached sheet | 300 to 320ms on `--ease-out`, or 500ms on `--ease-sheet` |
| Container resize | 220 to 300ms |
| Large element crossing the screen | up to about 1s |
| Marketing, explanatory | freer; 500 to 600ms entrances are fine |
| 400 to 500ms | springs and long geometry only, never a plain fade |

Rules:
- Duration and curve are one decision. A steep curve can afford a long duration because most of the travel happens in the first third; `--ease-sheet` at 500ms does not feel slow, and at 250ms it feels abrupt. A weak curve must be short.
- Scale duration with element size and distance travelled. Larger things read as heavier.
- When the size of a change varies, derive the duration from it so small changes do not over-animate: for a resizing container, `clamp(150ms, Δheight / 500 s, 270ms)`.
- Match the product's personality. A developer dashboard runs near-instant; a calm consumer product can run slightly slower on `ease` and feel elegant rather than slow.

Position taken: modals and drawers top out at 300ms; 500ms is reserved for the steep sheet curve. Some guidance allows 200 to 500ms for any modal or drawer; treat that upper end as sheet-only.

Hold times (how long something stays, not how long it moves): toast about 6s; a "copied" tick 1 to 1.5s; rotating hint text long enough to read the longest option. Tooltips wait briefly before the first one opens; once one is open, neighbours open with no delay and no animation.

## 6. Springs versus curves

| Use a spring when | Use a curve when |
|---|---|
| A finger or cursor drives the motion, or it ends a drag | The motion is predetermined and short |
| It can be reversed or retargeted mid-flight | Only colour or opacity changes |
| It must inherit velocity (fling, snap point) | It must stay smooth while the page is busy loading (curves run off the main thread) |
| An element should feel alive (a morphing container, a knob, a pill) | Adding a library just for this is not worth the bundle |
| A value follows the pointer decoratively and needs lag and momentum | |

Describe springs by duration and bounce, not stiffness and damping, so the numbers stay readable and comparable. In Apple's terms these are response and damping ratio: bounce 0 is damping 1.0 (critically damped); bounce 0.2 is roughly damping 0.8.

| Case | Spring |
|---|---|
| Default for any UI state change; pans and repositioning | bounce 0, duration 0.3 to 0.5s |
| Segmented-control pill | bounce 0.12, duration 0.4s |
| Switch knob, height reveal, release into a snap point | bounce 0.2, duration 0.35 to 0.5s |
| Celebration or reward, rare tier only | bounce 0.3 to 0.45, duration 0.5 to 0.7s |

Rules:
- Bounce defaults to 0. Overshoot implies force, so add it only when a gesture supplied the force (a flick landing on a snap point) or on a small part held inside its control. A menu that fades in and overshoots looks wrong; a card the user threw and overshoots looks right. The same sheet closed by a button gets none.
- Smaller elements need more bounce to read the same; a large view with the same bounce takes longer to settle and looks heavy. Tune per state.
- Bounce must fit the room it has. Overshoot is roughly `travel × e^(−π·ζ / √(1−ζ²))` with `ζ = 1 − bounce`: at 0.35 a pill travelling 100px overshoots about 7px and flattens against a 4px inset; at 0.12 it stays under a pixel. `overflow: hidden` is a backstop, not the fix.
- A spring has no real duration; the number is how long it appears to take. If a spring looks odd, raise damping (lower bounce) first.
- Animate x and y as independent springs. One spring on a 2D distance desynchronises when the axes have different velocities.
- CSS cannot do a true spring. `--ease-sheet` at 500ms is the accepted CSS stand-in for an iOS sheet.

## 7. Enter and exit

- **Never enter from `scale(0)`.** Nothing appears from nothing. Start at `scale(0.95)` with `opacity: 0`; range 0.9 to 0.97, closer to 1 for larger surfaces (a wide navigation panel uses 0.98). Icon swaps may go 0.5 to 1 with a crossfade. Only decorative shapes may start smaller.
- **Exits are shorter and simpler than entrances.** The user has decided; get out of the way. Same curve family, about 20 to 40 percent less time, no stagger.

| Element | In | Out |
|---|---|---|
| Menu, dropdown, popover | 150ms | 120ms |
| Text or panel swap | 250ms | 150ms |
| Modal, side panel | 240ms | 200ms |
| Phone sheet | 320ms | 200ms |

- **Slow where the user decides, fast where the system responds.** Hold-to-confirm fills over 1.5 to 2s `linear`, then snaps back in 200ms ease-out on early release. Put the slow transition on the state being entered (`:active`) and the fast one on the base rule; one shared transition makes the release as slow as the hold.
- **An exit retraces its entrance.** What slid in from the right leaves to the right; it does not fade in place. This is also what makes a dismiss gesture discoverable: swipe along the axis it arrived on.
- **Edge-attached sheets and side panels stay solid.** Translate only, no fade or blur, so they read as a physical surface. Floating surfaces (menus, modals, toasts) combine opacity with a small scale or shift.
- **Blur bridges a crossfade.** When two overlapping states are visible mid-swap, add a small `filter: blur()` at the midpoint so they read as one object changing: 2px for labels, 4px for panels and icons, 6 to 8px for a whole step or large panel. Keep animated blur well under 20px; it is expensive, worst in Safari. Flat, minimal surfaces can skip it.
- **No entrance on mount for restored state.** Only animate after a real interaction.

## 8. Origin, direction, travel and scale

- **Scale from the trigger.** A popover, dropdown, menu or tooltip grows from the element that opened it; the default `transform-origin: center` is wrong for all of them. Headless libraries expose the anchor as a CSS variable (`--radix-popover-content-transform-origin`, `--transform-origin`).
- **Modals are the exception.** They are not anchored to anything, so they stay centred and do not scale from their trigger.
- **Navigation direction matches the mental model.** Forward: new content enters from the right, old leaves left. Back is the mirror. If Next and Back slide the same way the motion contradicts the action. Content switching between sibling menus enters from the side of the trigger the user came from.
- **Expand from the source.** A detail view grows from its thumbnail and returns to it.
- **Prefer a hint over a full slide** for small or structurally similar content: 6 to 8px shift, opacity and a light blur. The eye barely moves and the change still reads.
- **Never move the hover target itself.** A `translateY` lift on the hovered element moves it out from under the cursor, hover ends, it drops, and it flickers. Lift an inner child.

Travel grows with the size of what moves:

| Element | Travel |
|---|---|
| Phone menu, tooltip | 2 to 4px |
| Text and label swaps | 6px |
| Step blocks, form views | 8px |
| Page sections, modal card | 12 to 16px |
| Toast exit | 24px |
| Sheet, drawer, side panel | 100% of its own size (percent translate adapts to content) |

Scale amounts: press 0.97 (range 0.95 to 0.98; 0.9 visibly collapses, feedback should be felt rather than seen); hover 1.01 to 1.02 at most (1.05 inflates); entrances as in section 7.

## 9. Continuity: transform, do not swap

The reflex answer to any state change is a crossfade: old thing fades out, new thing fades in. It works, and it tells the user nothing, because two unrelated objects traded places. Where the before and after are the same object, show it as the same object. Walk this order and stop at the first that fits:

| Relationship between before and after | Do | Example |
|---|---|---|
| Same shape, different orientation | Rotate. Interpolating coordinates makes the lines bend and warp on the way | arrow right to arrow down (90deg), plus to cross (45deg), chevron flip |
| Mostly the same, one part differs | Keep the shared part perfectly still; change only the part that differs | "Continue" to "Confirm" keeps "Con"; "Add 1 wallet" to "Add 2 wallets" changes the digit and the plural; an empty-state sentence where one clause updates |
| Same element in a new place or size | Move and resize the one element (shared layout animation or view transition). Never fade a copy in while the original is still on screen | a card that travels into the next view, a thumbnail growing into its detail, an amount that stays put from entry to confirmation |
| Different shapes that can share a structure | Give both the same primitives and interpolate between them | icons drawn as the same number of lines, with unused lines collapsed to an invisible point at the centre |
| Nothing in common | Crossfade, bridged with a small blur (section 7) | two unrelated illustrations |

- **Set the shared structure before animating.** Any-to-any morphing is a modelling decision, not an animation setting. Decide the constraint first (every icon is exactly three lines; every step lives in the same container), then the tween is trivial. Without the constraint, the only available transition is a crossfade.
- **Group by shape.** Put states that are the same shape at different rotations in one group and rotate within it; interpolate coordinates only between groups. Mixing the two is what makes a transition look "janky" with no obvious cause.
- **A persisting element never re-enters.** If something is on screen and will still be on screen after the change, it keeps its identity and position: no fade-out-and-in, no duplicate sliding in beside the original. Duplicates are the most common tell that a transition was assembled rather than designed.
- **Where something goes, it flies.** When an action sends a thing elsewhere (a pending item into the activity tab, an upload into the tray), move it, or a small token of it, to the place the user will later find it. This teaches the location without a tooltip.
- **Tabs and steps move in their direction.** Choosing a tab to the right brings its content in from the right; to the left, from the left. Keep it a flash: 6 to 12px with opacity, 150ms or less, pointer and touch only. Keyboard tab switches and anything in the 100+/day tier stay instant (section 1).
- **Morph a label when the change matters.** (Implementation: `tools.md`, text morphing.) A button that changes from a safe verb to a committing one ("Continue" to "Confirm", "Next" to "Pay") is a moment the user must notice, and a morph draws the eye where an instant swap does not. Labels that change for routine reasons can swap.
- **Successive sheets differ in height.** When one sheet or tray replaces another in a flow, make their heights visibly different, by rewriting copy if needed, so the step forward is unmistakable. Two sheets of equal height read as nothing having happened. Each holds one piece of content or one primary action.
- **Sheet or full screen.** Use a sheet for transient steps (confirmations, warnings, short explanations, a quick choice): it overlays the place the user was, so context is kept, and its small size signals a small task. Use a full screen for work the user settles into. A sheet may grow into a full screen when a flow turns out to be long, and it should emerge from the control that opened it.
- **Continuity is cumulative.** One fluid transition in a static app looks like a bug. Apply the same rules everywhere a given kind of change happens, or not at all.

Implementation routes (layout animation, view transitions, line interpolation) are in `motion-implementation.md`.

## 10. Choreographing several elements

Good choreography is mostly removing moving parts and running the rest in parallel. A sequence that works reads as one gesture; one that does not reads as a queue.

**Cast every element that moves on the event before writing timing.**

| Role | What | Treatment |
|---|---|---|
| Lead | the one thing to notice | starts first, travels furthest, longest on screen |
| Support | secondary content | follows, with shorter and smaller motion |
| Decoration | badges, pills, dividers, accents | fade only, or nothing |
| Static | everything else, including containers | does not animate |

Two elements competing to be lead is a hierarchy problem that motion cannot fix.

**Pick one relationship per pair.**

| Relationship | When | Timing |
|---|---|---|
| Together | same object or same moment; or order carries no meaning | same start, same timing family |
| Overlap (stagger) | order means something (reading order, cause then effect) and both can be visible at once | second starts while first is moving |
| Sequence | showing both at once would look broken | second starts just before first ends |
| Carry | a child's path cannot be controlled directly | animate the parent; children come along |

Rules:
- **One entrance per container.** If the panel slides in, its content is already there. Parent entrance plus child stagger makes the user wait twice.
- **No stagger on high-frequency or keyboard-triggered surfaces**: menu items, dropdown rows, command palettes, tab content.
- **Stagger budget.** Product UI: 30 to 80ms between items, whole group done within about 300ms. Long lists: stagger the first five and let the rest arrive with the fifth. Marketing hero: 100 to 150ms steps on 500 to 600ms entrances.
- **Never uniform.** Identical delay, distance and duration on every item moves like a metronome; it does to a group what `linear` does to one element. Shrink the gaps as the group proceeds (0, 80, 140, 180ms), give the lead the most travel (12px), support less (6 to 8px), decoration none.
- **Order follows importance,** not DOM order. Put elements that read as one unit (title and first line) on the same beat. Direction follows reading order for content, and radiates from the point of interaction for things the user triggered.
- **A leaving element stops taking space at once.** Take it out of flow when the exit starts so siblings close the gap while it fades. If the gap closes only after the exit, two smooth movements with a pause between them feel slow.
- **Swapping views in one container is a simultaneous crossfade,** not out-then-in. Wait for the old view only when the container changes width and height between two dense views, where overlap looks chaotic.
- **One component, one timing family.** A drawer that opens in 500ms and resizes in 200ms reads as two objects. Inner content may use a lighter curve than the container but the same family; never ease-in-out inside ease-out.
- **Tie secondary motion to a moment of the lead** (its start, impact or settle), not to a delay that happens to look right. Accents land with the lead: a short burst in the last 20 percent of its timeline, strongest line first, others about 40ms behind. On hover-then-click, the click's effect fires on the click.
- **Staged collapse.** For a rail or row: contents fade out together (80 to 100ms), geometry changes (140 to 220ms), contents fade back together. Content leaves before its frame.
- **Exits go all at once.** No reverse stagger.
- **Never block interaction.** Everything visible is clickable immediately; a delayed item must not hold back a control.
- **Idle attention loops** wait about 2.5s before the first run, repeat rarely (every 6s or so), stop during interaction and resume only after the reset finishes. Layers of ambient motion use durations that never sync (3s and 4s).

Write the timeline as a table before building:

| Element | Role | Starts | Duration | Motion | Relationship |
|---|---|---|---|---|---|
| Title | Lead | 0ms | 600ms | fade + 12px rise | |
| Subtitle | Support | 80ms | 500ms | fade + 8px rise | overlaps title |
| Actions | Support | 140ms | 500ms | fade + 6px rise | overlaps subtitle |
| Badge | Decoration | 0ms | 400ms | fade | together with title |

## 11. Interruptibility

People close a menu while it is still opening. An animation is finished only when it can be reversed from wherever it is.

- **Animate from the value on screen right now,** never from where the previous animation would have ended.
- **State changes on the input, not when the animation ends.** The animation displays state; it never decides it.
- **Never make the user wait.** No disabled triggers, ignored clicks, queues or `isAnimating` guards. They hide the jump by making the app slower.
- **Choose the mechanism by reversibility.** Transitions and springs retarget from the current value. Keyframes always restart from their first frame, so they are only for what cannot be reversed: spinners, marquees, loops, a one-time page entrance. A toast stack, toggle, accordion, menu or drawer is never keyframes.
- **Springs keep velocity through a reversal;** a curve restarts from zero speed. For anything that can be grabbed or thrown this difference is visible as a hitch.
- **A closing overlay stops catching clicks immediately** (`pointer-events: none` at the start of the exit), or the page stays blocked for the length of the fade.
- **Cancel stale timers and end-listeners on every change,** and check current state before unmounting, or quick toggles leave the element gone or stuck.
- **Sequences stop in-flight animations before starting new ones;** never stack. A chained follow-up (an idle loop after a reset) waits for every reset animation to finish.

Interrupt each animation at about 30 and 70 percent and check:

| Test | Expected |
|---|---|
| Close while opening, open while closing | turns around from where it is |
| Toggle five times in a second | ends in the state of the last input |
| Switch to a third tab before the second settles | no stacked or stuck views |
| Escape halfway | closes; focus returns to the trigger |
| Click the page behind during the exit | the click goes through |
| Grab a moving sheet, then release | follows the finger and keeps its speed |

## 12. Gestures

Use a maintained drawer or sheet primitive for bottom sheets; correct momentum, scroll locking, focus trapping and snap points take weeks of edge cases. Hand-build only what no library covers (swipe cards, custom drags).

Every gesture has two phases, and mixing them up is the main cause of gestures that feel wrong:

| Phase | Rule |
|---|---|
| Track (pointer down) | Position maps 1:1 to the pointer. No easing, no duration, no spring, no transition, or the element trails the finger. |
| Release (pointer up) | Physics finishes the motion: a spring seeded with the release velocity. Never keyframes. |

**Track**
- Respond on pointer-down, not on release, and keep responding continuously through the gesture. Directness collapses the moment lag appears, so audit the input path for anything that is not essential: debounces, artificial timers, waits for a transition to finish, tap delays.
- Detect every plausible gesture from the first movement and cancel the losers once intent is clear. Only support double-tap where it truly exists, because detecting it delays every single tap.
- Let the in-between frames point at the outcome: a surface that opens under a finger grows up and out towards it. People predict the end state from the trajectory.
- Keep the offset from where the element was grabbed; snapping its centre to the finger breaks the illusion.
- Require about 10px of movement before committing to a drag or an axis, then track exactly. Use continuous pointer tracking rather than recognisers that only report a finished swipe.
- Capture the pointer so tracking survives leaving the element; ignore additional touches once a drag has started, or the element jumps to the second finger.
- Derive linked values (overlay opacity, background scale) from drag progress rather than animating them separately. One source of truth stays in sync through reversals; two animations drift.
- Rubber-band past a boundary rather than stopping dead: resistance says "nothing more here", a hard stop says "frozen".

```js
// the further past the bound, the less the element follows
const rubberband = (overshoot, dimension, c = 0.55) =>
  (overshoot * dimension * c) / (dimension + c * Math.abs(overshoot));
```

A linear factor (0.2 of the overshoot) is an acceptable shortcut.

**Release**
- Dismiss on distance or velocity. Distance-only thresholds make a quick flick feel ignored.

| Signal | Threshold |
|---|---|
| Distance | 25% of the element's size along the drag axis |
| Release velocity (instantaneous) | 500 px/s |
| Average velocity (distance ÷ elapsed time) | 0.4 px/ms for a sheet; about 0.11 px/ms for a small toast |

The two velocity measures are not interchangeable; know which one the code computes. A more conservative distance (40 to 50%) is acceptable when velocity is also checked and accidental dismissal is costly.

- For snap points, decide from where the gesture is going, not where it was released:

```js
// d ≈ 0.998 for a scroll-like throw, 0.99 for snappier
const project = (velocityPxPerSec, d = 0.998) => (velocityPxPerSec / 1000) * d / (1 - d);
const target = nearestSnapPoint(position + project(releaseVelocity));
```

- Hand the release velocity to the spring so there is no seam between dragging and animating. Some APIs want it relative: `velocity / (target − current)`.
- Snap-back after a cancelled drag: about 300ms, bounce 0. A slow return feels like the interface arguing.
- Bounce (0.2 or less) only when a throw lands in view on a snap point or slot. None for a button-triggered close, a throw off-screen, or a return from a rubber-band stretch.
- CSS-only sheets may finish with a transition instead of a spring: 500ms on `--ease-sheet` when edge-attached and full-width (or 400ms back, 300ms out), about 200ms on a strong ease-out for a small floating drawer. Turn the transition off while the finger is down.

Position taken: custom drags finish with a velocity-seeded spring; a CSS transition is acceptable for library-driven sheets. Stricter guidance says never use transitions on anything draggable; follow it when flings and mid-flight catches are central to the interaction.

**Other gesture rules**
- Dismiss along the axis of entry.
- Hold-to-confirm: `linear` fill while held, fast ease-out snap-back (section 7).
- Gate hover effects behind `@media (hover: hover) and (pointer: fine)`; touch fires hover on tap. Hit targets are at least 44×44px.
- Haptics and sound, if used, fire on the same frame as the visual event they belong to, and only on meaningful moments (commit, snap, success, error).
- For very fast movement, a slight blur or stretch along the direction of travel encodes speed and reads better than a sharp object skipping across frames. Smoothness is what is in the frames, not only how many there are.
- Test on a real phone. Trackpad emulation misrepresents touch, and a 120Hz screen shows roughness a 60Hz monitor hides.

## 13. Reduced motion

`prefers-reduced-motion: reduce` means gentler, not zero. Remove the movement, keep the meaning. Deleting every transition makes state changes harder to follow, which is the opposite of accessible, so swap each animation for a fade rather than removing it. It is a second pass after the animation feels right, and every animation ships with both variants.

| Normal | Reduced |
|---|---|
| Travel, scale, blur, rotation, parallax | a 150 to 200ms opacity crossfade in place |
| Springs with bounce | no overshoot; a short tween or instant |
| Horizontal slide between steps | crossfade |
| Stagger | no delays, no travel; the group fades together |
| Height and layout animation | instant |
| Sliding pill or switch knob | instant, or a 150ms tween |
| Loop that carries state (live, waiting) | opacity pulse only |
| Decorative loop or idle float | removed; lingering motion implies interactivity |
| Autoplaying video, GIF, looping animation | paused on a representative frame, with controls |
| Explanatory sequence where motion is the content | jump between frames instead of tweening |
| Smooth scrolling | off (enable only under `no-preference`) |
| 1:1 drag tracking | stays; the user is producing it |
| Entrance, fly-off and snap-back around a gesture | fade in place; cancelled drag returns without a spring |
| Press scale | may stay; it is feedback, not travel |

Position taken: small press scale survives because it does not travel across the screen. The stricter reading removes every transform; use it if the product has a vestibular-sensitive audience.

Also avoid, for everyone: full-viewport moving backgrounds, slow oscillations near one cycle per five seconds, and abrupt brightness jumps (ease theme changes).

Watch the reduced variant with emulation on. The usual failure is one transform left behind in a shared class or spring config, and a library-level reduced-motion switch does not reach plain CSS animations or raw transform strings.

## 14. The motion brief

Before building anything non-trivial, or when an animation has been rebuilt and still feels wrong, fill this in. Animations get rebuilt because nobody decided what they were for.

1. Read the code first: the two states, the trigger, the available stack, existing easing and duration tokens, and whether reduced motion is handled globally. Look up facts; ask only for decisions.
2. Settle frequency and purpose first. Either can end in "cut", which is a valid outcome. Do not soften a cut into "a very subtle version".
3. Then, in order: which properties actually differ between the two states (usually fewer than expected); origin and direction; what happens if it is re-triggered or reversed halfway (this decides transition, spring or keyframes); personality; curve and duration as a pair; reduced-motion variant; behaviour at scale (200 items, a mid-range phone, data still loading).
4. When asking a person: one question at a time, each with a recommended answer. Never ask for a number nobody can feel ("what duration?"); ask for a sensation or a reference product, propose the number, and let them react. If they cannot choose, take the default and mark it assumed.

```markdown
## Motion brief: <component>
Verdict: animate | cut
Trigger: <what starts it>
Frequency: <how often> -> <why that permits motion>
Purpose: <one sentence>
Enter: <properties, from -> to>
Exit: <properties, from -> to, or "mirrors enter, shorter">
Origin: <transform-origin / direction>
Easing: <curve>   Duration: <ms>   (or Spring: <bounce / duration>)
Interrupt: <behaviour when re-triggered or reversed>
Reduced motion: <what survives>
Mechanism: <transition | spring | keyframes | layout animation>
Open risk: <least certain part and how to check it>
```

The brief is complete when no field is blank. For groups, add the timeline table from section 10.

### Who judges the result

An agent can confirm that an animation runs, stays on compositor properties and survives interruption. It cannot reliably tell that one feels wrong: whether a stagger reads as a wave, whether a morph bends where it should rotate, how much bounce is right. Code that works is not evidence of feel, so never report motion as "feels right". Hand the judgement to the person, and make judging cheap:

- **Build a judging tool for anything with more than two states.** A throwaway page that lists every state, lets the user click any sequence of them, and has a 0.5x and 0.1x speed toggle. With n states there are n x (n - 1) transitions; nobody finds the bad one by using the real UI. Delete the tool when the values are settled.
- **Say what to watch.** List the two or three transitions most likely to be wrong and what wrong would look like ("arrow to check: the short leg may cross the long one mid-way").
- **Expect the fix to be structural.** Feedback such as "that looks janky" usually points at a modelling problem (section 9), not at a duration.

## 15. Common mistakes

- [ ] Animation on a keyboard-triggered or 100+/day action (command palette, shortcuts, arrow-key navigation).
- [ ] Hover that moves, scales or lifts on rows and cards swept many times a day; hover scale above 1.02; a lift applied to the hover target itself.
- [ ] A selection or hover highlight that fades or slides between rows instead of appearing instantly.
- [ ] Button with a hover state and no press feedback.
- [ ] `ease-in` anywhere on UI, or a built-in keyword on something that moves.
- [ ] Over 300ms on something that is not a modal, drawer, sheet or toast; 500ms without the steep sheet curve.
- [ ] Entrance from `scale(0)`; popover or menu scaling from its centre; modal scaling from its trigger.
- [ ] Exit as slow as the entrance, reverse-staggered, or fading in place when the element slid in.
- [ ] Next and Back sliding in the same direction.
- [ ] Bounce on something no gesture threw; bounce that overshoots its container.
- [ ] Parent entrance plus staggered children; stagger on menus or dropdowns; uniform stagger; a stagger that runs past 300ms or blocks clicks.
- [ ] Out-then-in view swap where a simultaneous crossfade would do; a gap that closes only after the exit finishes.
- [ ] Sub-animations of one component on different durations or curve families.
- [ ] Keyframes on anything that can be re-triggered, reversed or grabbed.
- [ ] Disabled trigger or `isAnimating` guard during a transition; closing overlay still catching clicks.
- [ ] Easing or a spring applied while the pointer is down; drag that snaps the element's centre to the finger.
- [ ] Dismiss threshold on distance only; fixed-duration release that ignores velocity; hard stop at a boundary.
- [ ] Charts, figures or table rows animating on mount or refresh; anything animating on first paint of restored state.
- [ ] No reduced-motion variant, or one that deletes all transitions, or one that still moves.
- [ ] Decorative infinite loop on a persistent element; spinner or shimmer for a wait under 300ms.
- [ ] A crossfade between two states of the same object, where a rotation, a shared part held still, or a moved element was available.
- [ ] An element that persists across a change fading out and back in, or a duplicate entering beside the original.
- [ ] Motion reported as "feels right" without a person having watched it; more than two states and no way to step through every transition slowly.
