# Mobile motion patterns

Covers the seven motion patterns this command builds, with construction rules, values and failure modes for each.
Read the section for the pattern in hand before writing code. The values and rules come from studying 29 recorded interactions from seven shipped iOS apps (23 from one wallet app, then one each from a mood tracker, a health app, a notes app, an assistant app, an app store and a clock app); springs marked measured were matched to the recordings frame by frame, the rest are starting points.

These are worked applications of `principles.md`. Read that file first. When a situation is not here, derive it from the principles; do not bend the nearest pattern to fit.

## Contents

1. [What the study showed](#1-what-the-study-showed)
2. [Values](#2-values)
3. [Construction rules](#3-construction-rules)
4. [Container morph](#4-container-morph)
5. [Shared element across screens](#5-shared-element-across-screens)
6. [Travelling status](#6-travelling-status)
7. [Text and numbers](#7-text-and-numbers)
8. [Collections](#8-collections)
9. [Data](#9-data)
10. [Character](#10-character)
11. [Common mistakes](#11-common-mistakes)

---

## 1. What the study showed

| Parameter | Across 29 interactions |
|---|---|
| Easing | spring 28, ease-out 1 (a pure fade) |
| Timing | fast 13, medium 16, slow 0 |
| Bounce | subtle 26, bouncy 2, none 1 |
| Stagger | subtle 15, none 12, pronounced 2 (both onboarding arrivals) |
| Trigger | tap 25, drag or swipe 3, system event 1 |

What follows from it:

- **Springs are the default, with little bounce.** Damping sits between 0.78 and 0.94 for nearly everything.
- **Nothing is slow.** A transition that takes more than about half a second to settle is outside the range.
- **Bounce needs a physical reason:** something thrown, dropped or landing. Two of 29.
- **Anything typed, scrubbed or repeated has no stagger.** Stagger is for things that arrive once.
- **Continuity carries the design.** 20 of 29 are one object becoming another. A new surface replacing an old one is the exception.
- **The pattern holds across apps.** The six interactions from other apps all sit in the same band: medium timing, spring, subtle bounce.

## 2. Values

`examples/Motion.swift` holds these as named constants. Use the project's own motion tokens where they exist; these apply where it has none.

| Job | Value | Source |
|---|---|---|
| Sheet changes height in place | `spring(response: 0.36, dampingFraction: 0.86)`, up to 0.94 for a large growth | measured, about 20 frames |
| Sheet becomes a much larger sheet | `spring(0.5, 0.78)` | measured |
| Card grows to the full screen | `spring(0.5, 0.78)` both ways; feed behind blurs 7 and dims 16% | spring is this skill's choice, blur and dim measured |
| Drag to dismiss an expanded card | scale down by drag / screen height, capped at 18%; offset 12% of the drag; commit past 95pt, or past 45pt with a flick; return `spring(0.46, 0.78)` | measured |
| Pill grows into its card | open `spring(duration: 0.48, bounce: 0.04)`, close `spring(duration: 0.43, bounce: 0.13)`; content in `easeOut(0.25)` after 120ms, out `easeOut(0.15)` at once | measured |
| Button collapses into a progress ring | about 250ms; ring turns about 510 degrees a second; travel to its destination about 320ms | measured |
| Chart scrub | cursor has no animation; numbers `easeOut(0.22)`; direction arrow `spring(0.28, 0.88)`; colour `easeInOut(0.4)`; one selection haptic per step | measured |
| Context menu | `spring(0.35, 0.8)`, scale from 0.9 anchored at the trigger corner, with opacity | measured |
| Selection ring, checkbox, chip | `spring(0.22 to 0.25, 0.75 to 0.85)` | measured |
| Digit typed | `spring(0.24, 0.9)` | measured |
| Dragged surface returns to rest | `spring(0.3, 0.85)` | measured |
| Shared element travel | `spring(0.42, 0.84)` | starting point |
| Thrown or landing object | `spring(0.35, 0.6)` | starting point |
| Press | scale 0.97, opacity 0.72, ease-out 120ms | measured |
| Backdrop dim | black at 30%, ease-out 200 to 250ms | measured |
| Screen push with no shared element | outgoing to scale 0.95 and transparent, incoming from 0.95 | described in the study |
| Stagger step | about 40ms per item in the recordings. `Motion.stagger(index)` uses shrinking gaps (70, 52, 39, 30ms) capped at 280ms in total | step measured, the shrinking shape is this skill's choice |
| Sheet drag | follows the finger at 0.65 of its travel past rest; dismisses beyond 100pt | measured |
| Content crossfade inside a morph | old gone by about two thirds of progress, new full by about three quarters | measured |
| Reduce Motion | no travel or scale; a 120ms opacity change or none | measured |

Corner radius on a floating sheet is 34 to 36 with the continuous style, inset 12 to 16 from the screen edges.

## 3. Construction rules

These matter more than the values. A morph with perfect springs and the wrong construction still looks wrong.

1. **One state change, one transaction.** Height, position and content fades all hang off a single state change inside one `withAnimation`. Separate animations drift apart, most visibly when interrupted.
2. **For a two-state morph, one progress value.** Compute height and both opacities from a single animated number (`ProgressMorph` in `examples/MorphingSheet.swift`), so new content can never arrive ahead of the expanding edge.
3. **Fix an anchor.** In a sheet the bottom edge and the action button do not move; only the top edge travels. In a shared element, the element is the anchor and everything else moves around it.
4. **The container persists.** Change the surface's size and swap its content. Do not dismiss one sheet and present another.
5. **Outgoing content leaves first.** Old content fades in the first two thirds; new content is fully visible only in the last quarter. A straight 50/50 crossfade shows both at half strength.
6. **Feedback starts on touch down.** Use a `ButtonStyle` that reads `isPressed`; do not wait for the action.
7. **One haptic per step, on the same frame as the state change.** Light impact for a step, selection tick for a toggle or digit, success for a confirmed outcome. Never on scroll or on appearance.
8. **Every animation has a Reduce Motion form.** Read `accessibilityReduceMotion` and pass the animation through one resolver, so no call site is missed.
9. **Everything is interruptible.** State-driven springs retarget for free. Avoid chains of `DispatchQueue.main.asyncAfter` and completion handlers that assume the first animation finished.
10. **Original content only.** Recreate motion, never another app's copy, brand or artwork.

## 4. Container morph

One sheet whose height and content change between steps. Example: `examples/MorphingSheet.swift`.

**Use when** a flow has several short steps in the same context: choose, then amount, then review.
**Do not use when** the next step needs the full screen or a keyboard. Then grow the sheet into the screen (section 5).

- Key the content by step with `.id(step)` and `.transition(.opacity)`. The surface, the clip shape and the action row sit outside the keyed view.
- Animate `frame(height:)` on the surface with the sheet-resize spring. Measure the content, or use known heights per step.
- Clip the surface so incoming content never draws outside the moving edge.
- The action button keeps its position and changes its label and enabled state in place.
- A close control steps back one level before it dismisses.
- When the larger state has a different header colour or an illustration, the surface still morphs; the illustration arrives afterwards and may bounce.

**Variant: the trigger becomes the container.** A pill in a row grows into the card that holds its details, in place. The pill is the surface from the start: animate its frame and corner radius, fade its label out early and the card content in late (rule 5), and let the siblings shrink, slide aside or fade in the same transaction. The card keeps the pill's colour, so the eye never loses it. Collapsing is the same motion reversed into the same slot. No stagger.

**Variant: tied to the keyboard.** A composer above the keyboard collapses into a compact floating bar as the keyboard leaves, and grows back when it returns. Change the composer's state in the same transaction as the focus change, and position it from the keyboard safe area so the system moves it at the keyboard's own speed. Do not run a separate spring with a guessed duration beside the keyboard; the two will visibly separate. The container resizes, the placeholder and inner icons crossfade, and the control the user tapped stays under their finger where possible. This variant is described from the recording and was not built or measured here.

**Fails when:** two sheets are swapped; the bottom edge moves; text reflows during the height change (give text a fixed width); content is not clipped.

## 5. Shared element across screens

One element exists in both layouts and travels between them. Example: `examples/SharedElement.swift`.

**Use when** the user picked a thing and the next screen is about that thing: a row becomes the header chip, a card becomes the hero, a large card shrinks to a badge in the navigation bar.
**Do not use when** the two screens share nothing. Use the 0.95 scale crossfade from section 2.

- The same view, with the same id in one `@Namespace`, appears in both branches with `matchedGeometryEffect`. Put the modifier after padding and background so the whole shape is matched.
- Everything that is not travelling fades. Rows that were not chosen leave with opacity; new controls (a keypad, a button) arrive from the edge they belong to, slightly after.
- The reverse path is the same motion backwards, to the same slot.
- For a push inside a `NavigationStack`, prefer the system zoom transition (`navigationTransition(.zoom(sourceID:in:))` with `matchedTransitionSource`, iOS 18) over a hand-built overlay. It keeps the back gesture.
- Text inside a travelling element should keep its size. If the two ends need different sizes, crossfade two text views; do not scale one.

**Variant: a card becomes the screen.** A card in a scrolling feed expands until it fills the viewport, and closing returns it to the same slot.

- The card's frame and corner radius animate; the hero image keeps its aspect ratio and re-crops as the frame grows. It is never stretched.
- The feed behind blurs and dims as the card leaves it, which says the feed is still there underneath.
- Body content that did not exist on the card fades in below the hero, late in the motion. The close control crossfades in at the top trailing corner.
- The tab bar slides out downward in the same transaction and returns on close.
- Closing is the same motion reversed, into the card's current position in the feed. If the feed scrolled, or the card is no longer on screen, fall back to a plain dismissal.
- A drag down on the expanded card should shrink it with the finger before it commits to closing.

**Variant: the morph includes a rotation.** A portrait preview card expands and turns to become a full-screen landscape view. Rotation is one more property on the same element in the same transaction, with no stagger, and everything else on the screen simply fades. The preview must show the same content as the destination (the same gradient, the same time), or the turn reads as a swap.

**Fails when:** the source stays visible beside the travelling copy; the corner radius distorts during a scale (animate the frame, not `scaleEffect`); the travelling element passes under a sibling (raise its `zIndex`); the edge-swipe back gesture is lost.

## 6. Travelling status

A loading or status element moves to the place where its result lives. A confirm button collapses into a spinner, the spinner becomes a mark that flies to the tab bar; or a glow travels from the sheet to the card that changed.

**Use when** an action in one place changes something elsewhere and the user would otherwise lose the link.
**Do not use** for routine saves.

- Three beats: the control becomes the indicator in place (width collapses to a circle); the indicator travels with a shared element; the destination acknowledges (a short scale pulse and a haptic).
- Build it as section 5 with one extra state. The indicator is a real view in the hierarchy the whole time.
- The wait is honest. If the work takes three seconds, the indicator spins for three seconds; do not stretch a fake wait to show the animation.
- No stagger. One object, one path.

## 7. Text and numbers

Example: `examples/TextAndNumbers.swift`.

- **A count inside a label:** only the number animates. Keep the words as separate `Text` views so they stay still, and give the number `contentTransition(.numericText(value:))`.
- **An amount being typed:** `monospacedDigit()`, the numeric content transition, and the digit spring. Grouping separators then slide to their new places with the digits.
- **An amount that outgrows its line:** fixed frame height, `lineLimit(1)` and `minimumScaleFactor`, so it shrinks and nothing below it jumps.
- **A value hidden for privacy:** crossfade to placeholder characters with a 200ms ease-out. A slow shimmer across them says the data is hidden on purpose, not missing. This is the one case with no spring.
- **A validation message:** slides in 8pt with opacity. It may change its wording as the error grows.
- Never stagger characters of something the user is typing.

**Fails when:** the whole label is replaced, so the words flicker; digits are proportional width and the number jitters; the amount wraps to two lines.

## 8. Collections

Example: `examples/Collections.swift`.

- **Regrouping or sorting:** each item keeps its identity and travels to its new slot. Within one container, changing the order inside `withAnimation` is enough. Across containers (a flat grid becoming grouped sections), give each item a `matchedGeometryEffect` id.
- **Stagger** 40ms per item by index, total under about 300ms. Group headers fade in with a small offset.
- **Drag to reorder:** the lifted item scales up slightly (about 1.03 to 1.05) with a deeper shadow and tracks the finger exactly; the others move aside with the settle spring. A selection haptic fires each time the order changes.
- **Collecting several items into one place** (selected items into a bin or a stack): each flies with the bouncy spring and a small stagger, rotating a few degrees so the pile reads as a pile; the rest of the screen blurs or fades back.

- **Paging between large items** (a carousel of characters or cards): the page tracks the finger exactly, then a spring snaps to the nearest page on release, chosen from the release velocity as well as the distance. Use the system paging scroll behaviour before building one by hand. The text that belongs to the page crossfades; it does not slide with it.

**Fails when:** items fade out and in at new positions; the stagger makes a long list take a second; the dragged item lags the finger because it is driven by a spring.

## 9. Data

- **Chart changing range:** the line morphs from one shape to the other. Give both paths the same number of points and animate the values; a path that is replaced cannot morph. The range selector's indicator slides between tabs as a shared element, and the change figure rolls as a numeric transition while its colour changes.
- **Scrubbing:** everything is tied to the finger with no animation: guide line, handle, price, percentage. Only secondary changes animate, such as the direction arrow turning when the value crosses zero. A selection haptic per data point is acceptable; nothing heavier.
- On release, the guide fades and the figures return to the period values with the digit spring.

## 10. Character

The rare tier. One or two per product.

- **Path draw:** a hand-drawn arrow in an empty state draws itself with `trim(from:to:)` over about 600 to 900ms after the screen has settled, pointing at the control to use.
- **Escalating copy:** an error whose wording gets more playful as the mistake gets bigger.
- **Physical metaphor:** a destination that looks like what it is (a bin), with bouncy springs for what lands in it.

- **Ambient colour that follows the selection:** a large, soft background glow takes the colour of the selected item (a mood, a character). It changes more slowly than the foreground, on an ease-in-out of roughly 400 to 600ms (starting point), so it reads as the room changing and not as another moving object. Keep text contrast safe against every colour it can take.
- **Idle loops:** a character blinks or floats while at rest. Keep the amplitude small (a few points, a few percent of scale) and the period long (two to four seconds), stop the loop when the view is off screen, and show a still pose under Reduce Motion. An idle loop never runs on a control the user is trying to read or tap.

- **Gradient backing:** the background is part of the entrance, not decoration added afterwards. The plain screen the user was on changes into the hero screen (onboarding, an assistant introduction, a success screen), and the background is the first thing to move. Example: `examples/GradientBacking.swift`, which holds two forms.
  - **Wash (`GradientWash`), the default:** one hue comes down from the top of the same screen and fades out before the text, with a bright haze under the hero. The chrome that was already there (the tab bar) stays put, so it reads as this screen changing and not a new one arriving. The words and the action sit on the plain surface, so contrast is never in question. At rest only the haze breathes, about 4% over 4 seconds. Seen in an assistant app's mascot introduction; the arrival was read from one-second frames, so its timing here is a starting point.
  - **Drift (`GradientBacking`):** two or three related hues as soft blobs that move slowly and out of step. Use it when the whole screen is the moment and there is little text.
  - **Order of arrival:** the backing fades in first over about 800ms ease-in-out; the hero object scales from 0.6 with `spring(0.5, 0.78)` about 150ms later; words and the action rise 16pt with opacity after that, about 90ms apart. This is the one place a pronounced stagger belongs, because the screen arrives once.
  - **Then almost nothing moves:** the backing drifts, the hero floats a few points on a 2.6s ease-in-out, and a hint above it may cycle every two to three seconds with an 8pt rise and a 300ms fade.
  - **Drift is slow and out of step.** Give each colour blob its own period (11 to 20 seconds) and phase, so the field never visibly loops.
  - **Draw it cheaply.** Radial gradients on a `Canvas` inside a `TimelineView` at 30 frames a second need no live blur. A large `.blur` over moving shapes costs battery on every frame. On iOS 18 and later, `MeshGradient` with animated control points is the alternative.
  - **Keep it behind.** Two or three related hues, light enough that body text keeps its contrast at every point of the drift. Put a solid or near-solid surface under anything that must be read.
  - **Stop it** when the view leaves (drive loops from `.task`, which cancels) and under Reduce Motion, where the backing is a still gradient and the hero does not float.
  - These timings are starting points written for the example, not measured from a recording.

These go in last, on screens that are already evenly finished, and each one has a Reduce Motion form that shows the end state immediately.

## 11. Common mistakes

- [ ] A second sheet presented where the first could have changed shape.
- [ ] Height and content animated by separate calls that drift apart.
- [ ] A 50/50 crossfade that shows old and new content at half strength together.
- [ ] `scaleEffect` on a rounded container, which distorts the corner radius and stretches text.
- [ ] A hero image stretched during an expansion when it should re-crop.
- [ ] An expanded card that closes to where it used to be after the feed has scrolled.
- [ ] The source of a shared element left visible while its copy travels.
- [ ] Bounce on a routine transition.
- [ ] Stagger on digits, scrubbing or anything used repeatedly.
- [ ] Press feedback that starts when the finger lifts.
- [ ] Delays chained with `asyncAfter`, which break when the user taps mid-animation.
- [ ] No Reduce Motion path, or one that removes the state change itself.
- [ ] A haptic that fires before or after the frame it belongs to.
- [ ] A composer animated on its own timing beside the system keyboard.
- [ ] A gradient backing built from a live blur over moving shapes, or bright enough to hurt text contrast.
- [ ] An idle loop that keeps running off screen or under Reduce Motion.
- [ ] Judged from still screenshots. Stills prove the end states, not the motion.
