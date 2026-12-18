# Components and interaction

Covers component API design, buttons and controls, forms, the timing and distance rules behind press, hover, menus, timers and drags, small polish details, mobile behaviour, and interaction accessibility.
Read it when building or reviewing anything a user presses, types into, hovers, drags or tabs through. Easing curves and durations for transitions live in the motion reference; this file keeps only the interaction timings (delays, thresholds, press feedback).

## Contents

1. Before you build
2. Component API
3. Buttons: role, count, order, size
4. Control states
5. Forms and inputs
6. Selection controls
7. Press and hover intent
8. Tooltips and hover-opened surfaces
9. Menus, selects and popovers
10. Timers, toasts and loading indicators
11. Dragging
12. Keyboard, wheel and trackpad
13. Polish details
14. Touch and mobile
15. Interaction accessibility
16. Common mistakes

## 1. Before you build

- **Find the primitive first.** Check what the project already has (Base UI, Radix, React Aria, Vaul, Sonner, Motion). Most rules below are a prop on an existing component (`skipDelayDuration`, `closeThreshold`, `dragMomentum`). Hand-build only when asked; when fixing hand-written code, fix it in place and mention the library instead of migrating unasked.
- **Distrust library defaults.** They are tuned to work, not to feel right: Radix tooltips wait 700ms, Base UI 600ms, shadcn's `Tooltip` gives each tooltip its own provider at 0ms, Motion drag coasts with momentum, a native range input stops dead at its end.
- **Write styles in the project's existing system** (Tailwind, CSS Modules, CSS-in-JS). The values matter; the syntax does not.
- **Run each interactive element through six questions.** Each yes points to a rule below.

| Question | If yes |
|---|---|
| Can it fire by accident (pointer passing, scroll starting on it, wobbly tap)? | Add intent: a delay or a distance it must clear first |
| Will people do it many times in a row? | The second time skips what the first needed; no animation on high-frequency actions |
| Can they push past the end? | Give with tension and spring back; never a hard stop |
| Does speed mean something (flick, throw)? | Decide on distance OR velocity |
| Does the pointer cross gaps between parts? | Close the gaps so travelling is never "leaving" |
| Can they look away or change their mind? | Pause timers; let every press and drag be abandoned |

## 2. Component API

**Composition before configuration.** Expose structure as children, not as config objects or a growing list of props. Config objects cannot express a reordered, omitted or custom part, so consumers fork.

```jsx
// Avoid: every variation needs a new prop
<Dialog trigger="Open" title="Delete file?" closeText="Cancel" />

// Prefer: parts share state through context; order and presence are the consumer's
<Dialog>
  <Dialog.Trigger>Open</Dialog.Trigger>
  <Dialog.Content>
    <Dialog.Title>Delete file?</Dialog.Title>
    <Dialog.Close>Cancel</Dialog.Close>
  </Dialog.Content>
</Dialog>
```

- **Use compound parts when** several elements share implicit state, the component has slots, or the order and presence of children varies. **Do not when** the structure is fixed and the component takes one to three props; compound parts there are ceremony.
- **Content shape decides the mechanism:** `children` for plain content, a slot prop (`footer={<Button />}`) for an optional region, a render prop (`renderItem={(user) => ...}`) only when the child needs data from the parent.
- **Customisation ladder, in this order:** `variant`, then `size`, then `className` as the escape hatch, then `asChild` to swap the rendered element (a button that is really a link). Stop there. Style props (`paddingX`, `hoverBackground`) create an API nobody can hold in their head.
- **Enumerated variants, not boolean soup.** `variant="primary" size="lg"` cannot express an invalid combination; `primary large rounded` can.
- **Icons are children,** not `leftIcon` / `rightIcon` / `iconSpacing` props.
- **Name props as the platform does** and keep them identical across components: `disabled` (not `isDisabled` on one and `readonly` on another), `open`, `value` / `defaultValue`, `onChange`, `onOpenChange`. Booleans are positive. Handlers start with `on`.
- **Stateful components work controlled and uncontrolled.** Treat `value !== undefined` as controlled; otherwise hold internal state seeded from `defaultValue`. Call `onChange` in both modes.
- **Pass `ref` through** on anything that wraps a DOM node (a plain prop in React 19, `forwardRef` in 18 and earlier). Without it, focus management and popover anchoring break for whoever composes the component.
- **Spread remaining props** onto the root so `aria-*`, `data-*` and test ids arrive.
- **Compose handlers; do not let a spread replace yours.** Call the consumer's handler first and skip your own behaviour if `event.defaultPrevented`.
- **Default `type="button"`.** A bare `<button>` inside a form submits it. With `asChild`, do not force `type` onto the child.
- **Extract late.** Wait until the same code has been written two or three times; an abstraction made from one use encodes the wrong seams.

```jsx
function Button({ asChild, variant = "primary", size = "md", className, ...props }) {
  const Comp = asChild ? Slot : "button";
  return (
    <Comp
      {...(!asChild && { type: "button" })}
      className={cn(buttonStyles({ variant, size }), className)}
      {...props}
    />
  );
}
```

## 3. Buttons: role, count, order, size

Choose the role before the look.

| Role | Use for | Treatment |
|---|---|---|
| Primary | The one action that commits or completes this surface | Strongest fill on the surface |
| Secondary | Every other action: Cancel, Close, Skip, section actions | Raised neutral, never a grey fill in light mode (grey reads as disabled) |
| Utility pill | A light tool attached to one piece of content: Copy on a code block, a filter, the more menu | Fully round, about 28px (36px on touch) |
| Icon / ghost | Per-row tools with a universal glyph; tertiary Remove or Clear | No fill until hover |
| Destructive trigger | Opens a destructive confirm | Secondary with red text, or a soft red tint |
| Destructive confirm | The final yes inside the dialog | Solid red, only here |

- **One primary per surface** (modal footer, flow footer, menu), and a page often has none. Two primaries means neither is.
- **Render a primary only when it is the real next step.** Do not add one to fill space.
- **Destructive is never the primary.** Solid red appears only at the last step so delete never reads as the safe default. The trigger is softer.
- **When the user is about to give something up** (cancel a plan), the safe choice is the primary and leaving is secondary. **When they already chose to destroy,** the confirm is solid red and names the action ("Delete project", not "OK"). `window.confirm()` is the floor; a real dialog is the standard.
- **Shape signals scope:** rectangular buttons act on the surface, round pills act on a piece of content.
- **Disable the primary until it can work** (required field empty, nothing selected). Once it can, keep it enabled and show errors on submit; a permanently disabled submit gives no hint what is wrong.
- **Labels:** sentence case, verb first, short. Loading labels use the -ing form with the real ellipsis character ("Saving…").

| Context | Order |
|---|---|
| Dialog footer | Cancel left, confirm right; buttons hug their labels; Cancel becomes Close once the task is done |
| Page or section group | Secondary first, primary last at the far right |
| Phone, page | Stacked full width, primary on top |
| Phone, dialog or flow | Stacked, confirm on top (iOS alert order), 8px apart |
| Previous / Next | Side by side on a phone too, half and half |

- Desktop footer buttons never stretch full width; phone action stacks always do.

**Sizes.** One control height rules a surface: input, button, select and toggle share it, and anything sitting beside a button takes its height. Reasonable defaults: 36px desktop, 44px on a phone, 32px compact, 28px pills and toggle options, 24px inline row actions, about 22px row icon buttons (with an extended hit area, see section 14).

- Horizontal padding about 14px for text buttons; the side with an icon is 2px tighter, because a glyph carries its own air and equal padding looks lopsided.
- Leading icon 16px; 14px beside small text, with a heavier stroke so it does not look thin next to type.
- Centre an icon on the text line (`inline-flex; align-items: center`), not on the baseline.

## 4. Control states

**Hover**
- Colour only, about 150ms ease-out, listing exact properties (`transition-property: color, background-color, box-shadow`). Never `transition: all`: it animates properties you did not intend and costs frames.
- Nothing moves and nothing changes weight. A weight change reflows the label and shifts neighbours.
- Selected sits further from the ground than hover, so hover never looks selected, and hovering a selected item keeps it selected.
- Gate behind `@media (hover: hover) and (pointer: fine)`, because a tap applies `:hover` and leaves it stuck.

**Press**
- Feedback on press, action on release. Style `:active` so the control answers when the finger lands; fire on `click` so sliding off cancels.
- `transform: scale(0.97)` over 100 to 160ms ease-out is the default. Grade by size: about 0.99 for cards and full-width rows, 0.97 for buttons and pills, down to 0.94 or 0.92 for small round icon buttons. (Stricter alternative: never below 0.95 anywhere. Use it when unsure; a deep squeeze on a large target looks cartoonish.)
- Use a CSS transition, not keyframes, so a quick second press retargets instead of restarting.
- Disabled controls cancel hover and press.
- Skip press animation on controls hit hundreds of times a day through the keyboard.

**Focus**
- Every interactive element has a visible `:focus-visible` state. Never `outline: none` without a replacement.
- `outline: 2px solid var(--focus-ring); outline-offset: 2px`, with the ring in a neutral (grey, black or white) that keeps 3:1 against every surface in both themes. Brand-coloured rings clash with the interface and often fail on tinted surfaces.
- Items moved through with arrow keys (menu items, options) show the highlight fill, not a ring.
- Text fields match `:focus-visible` on click too; accept that mouse users see the ring.

**Disabled**
- Opacity about 0.6 (0.4 for icon buttons), with hover and press off.
- In dark mode a faded light primary still looks live; give it a solid muted fill and no shadow instead.
- Explain why a control is disabled in visible text, not only in a tooltip, since touch has no hover.

**Loading**
- Disable at once to block a double submit; swap the label in place to a spinner plus "Saving…".
- Stack both labels in one grid cell so the button keeps the wider width and never jumps.
- Never show a wrong label while state is unknown: read "Loading…" and stay disabled.
- A frequent, low-stakes write (toggling, reordering in an all-day tool) updates optimistically with no pending state. A rare, consequential write (payment, contact form, settings save) shows pending so the user trusts it went through.

**Copy feedback**
- Swap the icon to a tick on the click itself, before the clipboard promise resolves. Waiting makes the button feel slow.
- Hold about 1000ms on an icon button, 1500ms on a labelled pill, then revert. No toast as well.
- If the clipboard refuses, revert at once so the button never claims a copy that did not happen.

**Shortcut press.** A keyboard shortcut never puts its button into `:active`. Set `data-pressed` for about 150ms so the button visibly answers. Use an attribute, not a class: a React re-render rewrites `className` and wipes it.

## 5. Forms and inputs

**Structure**
- Every input sits in a `<form>` with a submit button, so Enter submits. A lone input with a click handler on a nearby button silently ignores Enter.
- Handle submission in `onSubmit`, not the button's `onClick`, so keyboard and pointer take one path. Guard against re-entry and reset the pending flag in `finally`, or a failed request leaves the button stuck.
- In a textarea Enter is a newline; submit on Cmd+Enter / Ctrl+Enter via `form.requestSubmit()`.
- Enter-to-send must skip IME composition (section 12).

```js
async function onSubmit(e) {
  e.preventDefault();
  if (pending) return;
  setPending(true);
  try { await save(new FormData(e.currentTarget)); }
  finally { setPending(false); }
}
```

**Labels and hit areas**
- Every input has an associated label that focuses it on click (`for`/`id`, or wrap the input).
- Checkbox and radio rows are one `<label>` wrapping control and text, so the gap between them is clickable too. In a choice list the row is the control and the mark is only drawn.
- Prefix and suffix decorations are positioned over the input with padding making room, and set `pointer-events: none`. Rendered as siblings, they sit inside the visual border but clicking them does nothing.
- Buttons inside an input (clear, reveal, stepper) must not take its focus from a pointer: `preventDefault()` on `mousedown` and act on the input, or the caret is lost and the phone keyboard closes. A clear button also refocuses the input. Clear and reveal stay keyboard-focusable; stepper buttons may leave the tab order because arrow keys do the same job.

**Types and keyboards**
- Use the real `type` (`email`, `tel`, `url`, `search`, `password`) for keyboard, validation and autofill.
- `inputmode="numeric"` for codes, `inputmode="decimal"` for amounts.
- `enterkeyhint="send" | "search" | "done"` so the return key says what it does.
- `autocapitalize="none"` and `autocorrect="off"` on usernames and codes.
- Field text is at least 16px wherever the pointer is coarse; iOS zooms into anything smaller and stays zoomed. Gate on `(pointer: coarse)`, not on width: an iPad is wide and still zooms. Never fix this with `maximum-scale=1` or `user-scalable=no`, which lock out low-vision users.

```css
input, textarea, select { font-size: 14px; }
@media (pointer: coarse) { input, textarea, select { font-size: 16px; } }
/* Tailwind v4.1+: text-base pointer-fine:text-sm */
```

**Autofill**
- Never `autocomplete="off"` on username, email, password, one-time code, name, address or payment fields. Give the right token: `username`, `current-password`, `new-password`, `one-time-code` (iOS then offers the SMS code).
- Turn off `spellcheck` and `autocomplete` only where autofill has no meaning (search, slugs, free labels). Silence password-manager overlays on those with `data-1p-ignore` and `data-lpignore="true"`.
- Prefill everything known: the signed-in user's data, and context carried by the link that led to the form.

**Autofocus**
- Focus the first field when a dialog opens, on fine pointers only. On touch, autofocus throws the keyboard up before the user has read the screen.

```js
useEffect(() => {
  if (matchMedia("(pointer: fine)").matches) ref.current?.focus();
}, []);
```

**Validation**
- Reward early, punish late: validate on blur and on submit, never while the first attempt is still being typed. Once a field has shown an error, validate on change so the error clears the moment it is fixed. (Simpler alternative: blur and submit only. Acceptable, but the stale error lingers until blur.)
- On submit, focus the first invalid field.
- Put the message directly under its field, replacing the help text; no summary at the top. Set `aria-invalid`, link with `aria-describedby`, and give the message `role="alert"`.
- Say what to do: "That name is taken. Pick another."
- Mark the invalid field with a ring drawn as `box-shadow`, so nothing shifts.
- Never hide feedback behind hover or inside a modal.

**Look**
- A field never looks like a button: buttons are raised, fields are sunk. A button that opens search wears the field's look.

## 6. Selection controls

- **Segmented toggle:** `role="radiogroup"`, one tab stop, arrow keys move between options. The first placement of the sliding pill snaps; only a real toggle animates. Keep the pill's spring overshoot inside the track padding. If the options do not fit on a phone, it becomes a trigger that opens a sheet.
- **Switch:** position the knob with flex alignment (`justify-content: flex-start` / `flex-end`), not a pixel offset, so it is correct at any size from first paint and cannot slide on load. No animation on mount.
- **Radio vs checkbox:** circles for single choice, squares for multiple. An "Other" option comes last; picking it reveals a field below and focuses it.
- **Menu items:** highlight (pointer or arrow keys, one shared state) is one step from the ground, chosen is two, so highlight never reads as chosen.
- **Steppers:** step once on press, wait 400ms, then repeat every 60ms; stop at min and max. On touch, more than about 8px of movement stops the repeat, because that was a scroll.
- **Sliders and number fields:** Shift+arrow or PageUp/PageDown steps by 10; Home and End jump to min and max.

## 7. Press and hover intent

**Life of a press**

| Event | Result |
|---|---|
| `pointerdown` on target | Show pressed (touch rows inside a scroller: wait about 100ms first) |
| Pointer leaves target | Drop the pressed look; the press is still alive |
| Pointer returns | Pressed look returns |
| Release over target | Fire |
| Release elsewhere | Nothing |
| An ancestor scrolls, or `pointercancel` | Cancel: no look, no action |

- **A scroll cancels a press.** While a press is held, listen for `scroll` on the document in the capture phase. Otherwise a touch that became a scroll leaves a stuck state or fires on lift.
- **Rows in a touch scroller delay the pressed look about 100ms,** so a thumb scrolling the list does not light every row. `:active` cannot be delayed; drive the look from `data-pressed` set by a timer, cleared on scroll, cancel or release. A tap shorter than 100ms still flashes it on release so it visibly registers.
- **A control that acts on `pointerdown`** (stepper, mouse-opened menu) ignores the following `click`, except when `e.detail === 0`: that click came from a keyboard or screen reader.
- **Long press:** 500ms, cancelled by more than 10px of movement. When it fires, swallow the click on release. Set `-webkit-touch-callout: none` and `user-select: none` on the target. A quick press still performs the default action immediately; never make the common case wait to learn it was not a hold. A long press always has another way in (a visible button, right-click, a shortcut).
- **Double-click:** read `e.detail`; do not run a timer, since `detail` follows the user's OS setting. Never delay the single click to wait for a second; make single the first half of double (click selects, double-click opens). Stop rapid clicks selecting nearby text with `if (e.detail > 1) e.preventDefault()` on `mousedown`.
- **Hold to confirm** (heaviest deletes): fill over about 2s linear, since it shows time passing; drain in about 200ms ease-out on early release. Mirrored timing makes backing out feel like a second commitment.
- **On a Mac, Ctrl+click is a right-click.** Anything acting on left `pointerdown` checks `e.button === 0 && !e.ctrlKey`.

**Hover**
- **Hover enhances, never enables.** A row action hidden until hover does not exist on a phone. Hide it only inside the hover media query so it is always rendered on coarse pointers, and reveal it on `:focus-within` for keyboards.
- **Hover comes from a mouse that moved.** JS hover handlers check `e.pointerType === "mouse"` and ignore mouse events for 50ms after a touch `pointerup`, because iOS emits an emulated mouse `pointerenter` after each tap. Content scrolled under a still cursor must not open hover UI: start from `pointermove`, or ignore enters during scroll.
- **The hover target never moves.** If hovering lifts or scales the element, it slides out from under the pointer and flickers at the edge. Listen on a parent that stays put and animate a child.
- **Decorative hover effects wait about 100ms,** and the hover-out animation runs only if the hover-in ran, so a cursor crossing the page leaves no half-played animations.
- **Highlights in menus and keyboard-navigable lists are instant.** An eased background trails one item behind a fast pointer. (Alternative for standalone rows and buttons: a 150ms colour fade on each row's own fill. Never one shared highlight sliding between rows in dense lists.)
- **While something is being dragged, nothing else reacts to hover.**

## 8. Tooltips and hover-opened surfaces

Open delay scales with the cost of an accidental open.

| Surface | Open | Close | Reason |
|---|---|---|---|
| Submenu | 100ms | When the safe area gives up | Small, attached to where the pointer already is |
| Navigation menu | 200ms, then instant for 300ms after one closes | 150ms | The pointer crosses the nav on its way to the page |
| Tooltip | 500ms, then instant for 300ms after the last closes | At once (about 100ms fade) | A label; nothing inside to reach |
| Hover card / preview | Pointer at rest for 600ms | 300ms | Covers content, so it needs real intent; the pointer moves into it |

**Tooltips**
- **One provider around the whole group,** mounted at the app root; the warm window only works between tooltips sharing it. Radix: `delayDuration={500} skipDelayDuration={300}`. Base UI: `delay={500} timeout={300}`. In shadcn/ui, remove the per-tooltip provider from the generated component.
- **A warm tooltip skips its animation too, not only its delay.** Style `[data-instant]` (Base UI) or `[data-state="instant-open"]` (Radix) with `transition-duration: 0ms` / `animation: none`. A zero-delay tooltip that still fades looks like lag.
- **Entrance for the first one:** about 125ms fade with `scale(0.97)` from the trigger side.
- **Clicking the trigger closes the tooltip** and it stays closed until the pointer leaves and returns. Pointer-caused focus does not open it; keyboard focus does, with no delay. Any scroll closes it.
- **Toolbar hit areas touch.** Space buttons with padding inside the hit area, not margins between, or each gap closes and reopens the tooltip.
- **Tooltips label; they do not hold.** Nothing clickable inside, and nothing only a tooltip says, since touch users never see it. On a phone an info tip opens on tap.
- **Show a button's shortcut in its tooltip,** with the modifier for the user's OS.

**Hover cards, previews, nav menus**
- **"At rest" restarts the timer on every movement;** movement under about 1.4px is tremor and does not.
- **Bridge the gap** between trigger and content with a pseudo-element on the content, or the library's grace area, so crossing it is not leaving.
- **Ignore a click on the trigger for 500ms after a hover-open,** or a user already mid-click toggles it shut.
- **Stay open while text inside is selected or the pointer is down inside.**
- **Provide a non-hover way in.** Focus opens it; on touch the tap performs the trigger's own action, so nothing may live only in a hover card.
- **Hover-held groups fill their gaps** (an expanded toast stack): a pseudo-element on each item covers the space, plus 1px for subpixel seams. An item animating out keeps its hit area until gone. Do not collapse on `pointerleave` while the pointer is down.

## 9. Menus, selects and popovers

**Opening**

| Input | Opens on | Why |
|---|---|---|
| Mouse, primary button, no Ctrl | `pointerdown` | Press, drag, release picks an item in one motion, as native menus do |
| Touch or pen | `click` | A scroll that starts on the trigger fires no click |
| Keyboard | Enter, Space, ArrowDown, ArrowUp | Opens with an item highlighted |

- On mouse `pointerdown`, call `preventDefault()` so the trigger does not take focus back from the list or start a text selection.
- **Initial highlight:** an action menu opened by keyboard highlights its first item (ArrowUp: last); opened by pointer it highlights nothing, so Enter cannot do something unchosen. A select always opens on its current value, aligned with the trigger.
- **The release of the opening press picks nothing unless the pointer travelled.** Ignore that `pointerup` if it moved 10px or less since `pointerdown` (alternative: ignore picks for 200ms after opening, 400ms for the aligned item). With neither, every click on a select re-picks the current value and closes.
- **The trigger is not "outside".** If the outside-press handler counts it, the menu closes and the trigger reopens it.
- **Context menus** open on `contextmenu`. Released over an item: pick it. Released elsewhere within 500ms: stay open; later: close. The opening press never counts as an outside press. On touch it is a long press.

**Highlighting**
- **Highlight on `pointermove`, not `pointerenter`, for mouse only.** Arrow-key scrolling slides items under a still cursor, and `pointerenter` would steal the keyboard's highlight.
- **The pointer never scrolls the list; the keyboard does.** Hover-driven focus uses `focus({ preventScroll: true })`, or hovering a half-visible last item makes the list run away. Keyboard highlight uses `scrollIntoView({ block: "nearest" })`.

**Typeahead**
- Typed characters accumulate into one search that resets 1000ms after the last key (500ms cuts off slow typists).
- The same letter repeated cycles through items starting with it.
- A single letter searches from the item after the current one; a longer query starts at the current one. Both wrap.
- Space is part of the query while the buffer is non-empty; otherwise it selects.

**Submenus**
- Open after about 100ms of hover; opening on enter flashes every submenu the pointer passes. The arrow key pointing toward the submenu opens it and highlights the first item; the opposite arrow closes it. Resolve left and right from writing direction.
- **Keep it open with a direction-aware safe area, not a flat grace timer.** A timer makes every ordinary move in the parent lag. Hand-built version: on each throttled `pointermove`, if the movement angle points between the submenu's near corners (widened about 15 degrees), set `pointer-events: none` on the parent menu; any other direction hands the pointer back immediately; a pointer that stops en route gets 1000ms. Skip it on touch and pen. A static `clip-path` triangle does not follow the pointer; do not ship one.

**Dismissing**
- **A press that started inside never dismisses, wherever it ends.** Selecting text and releasing past the edge is still using the popover.
- **An outside press dismisses on `pointerdown` with a mouse, on `click` with touch,** so a scroll that starts outside does not close it.
- **Topmost layer only.** Escape or an outside press closes one layer. A select inside a modal closes the select and leaves the modal; portalled content sits outside the modal in the DOM, so hand-built layers must be told they are nested.
- **Escape during IME composition closes nothing;** it cancels the composition.
- **Focus after closing:** Escape or picking an item returns focus to the trigger. Closing by clicking elsewhere leaves focus where the click put it. Modal dialogs always return focus.
- **A menu stays inside the container it opened in** (modal, sheet, card); shorten the list instead of crossing the edge.
- **Popovers scale from their trigger** (`transform-origin` at the anchor, e.g. Base UI's `var(--transform-origin)`). Modals stay centred because they have no anchor.
- **Menus and palettes opened by a shortcut do not animate.** The user's hands are already ahead.

## 10. Timers, toasts and loading indicators

- **Presentation timers pause** while hovered, pressed, focused within, and while the tab is hidden or the window is unfocused (`visibilitychange` does not fire on app switch; also listen for window `blur` / `focus`). A toast that expires unseen was never shown.
- **Resume from the remainder,** not from the start, or toasts linger whenever someone brushes past.
- **Track reasons, not a boolean.** Hover, press and focus overlap; a plain pause/resume pair subtracts elapsed time twice and the toast expires early. Move between running and paused only when the first reason arrives or the last leaves.

```ts
function pausableTimer(ms: number, done: () => void) {
  const reasons = new Set<string>();
  let left = ms, since = 0, id: number | undefined;
  const start = () => {
    if (left === Infinity) return;            // never setTimeout(fn, Infinity): it fires at once
    since = Date.now();
    id = window.setTimeout(done, left);
  };
  const stop = () => { clearTimeout(id); id = undefined; left -= Date.now() - since; };
  start();
  return {
    hold(r: string) { if (reasons.has(r)) return; reasons.add(r); if (reasons.size === 1 && id !== undefined) stop(); },
    release(r: string) { if (reasons.delete(r) && reasons.size === 0) start(); },
    clear() { clearTimeout(id); },
  };
}
```

- **Pause the whole stack together;** hovering one toast holds all, so none expire behind the one being read.
- After removing a toast that held focus, re-check `stack.contains(document.activeElement)`; no reliable `focusout` follows and the stack can stay paused forever.
- **Lifetimes:** 4000ms to inform, 6000ms with an action such as Undo. Loading toasts never auto-close; their result starts a fresh timer.
- **The same toast fired twice updates the one on screen** (stable id, restart its timer) instead of stacking copies.
- **Real deadlines never pause** (session expiry, reservation hold). Keep the absolute end time and recompute the display when the tab returns.
- **Spinners have a minimum both ways:** wait about 150ms before showing, then keep visible at least 300ms. A 20ms spinner reads as a screen flicker. Only the indicator waits; disabling and the double-submit guard are immediate.

## 11. Dragging

Use a library for sheets and swipeable toasts when one is present. For hand-built drags:

**Starting.** Check in order; any no leaves the gesture to the browser.
1. Primary button only.
2. Not from a child with its own gesture (input, textarea, select, slider, contenteditable). Buttons and links may start a drag; their click is swallowed if it became one.
3. Not while text is selected.
4. For a sheet with scrolling content: not within 500ms of opening, not while any scrollable ancestor is scrolled away from its start, not within 100ms of the content reaching its top (a fast scroll must not become a close), and not toward the open direction while content can still scroll that way.
5. Past the start threshold on the drag axis: 10px touch, 2px mouse, about 6px with a mouse on a surface full of buttons. If the other axis moved further, drop the gesture.

- Once a drag, always a drag; never re-run the checks mid-gesture. Lock the axis once.
- Anchor the drag where it crossed the threshold, so the element starts from rest instead of jumping to catch up.
- On touch, a surface either scrolls or takes a gesture. A canvas or map inside a scrolling page engages on first tap and releases on an outside tap.

**Tracking**
- 1:1 with the pointer; `transition: none` for the duration. Things being moved follow exactly. Decoration that reacts to the pointer (tilt, glow) goes through a spring. Informational readouts (a chart crosshair) are 1:1.
- Write `transform` on the element itself. Not React state per move, and not a CSS variable on a parent, which recalculates styles for every descendant.
- Drive linked values (overlay opacity, background scale) from the same progress value.
- Ignore every pointer after the first, or a second finger makes the element jump.
- Pointer capture: on `pointerdown` if the draggable has no buttons inside; only after the threshold if it does, since earlier capture retargets their clicks.
- After the threshold set `user-select: none` and clear any started selection. `preventDefault()` on `dragstart` and `selectstart` so links and images do not begin a native drag.
- End exactly once and know which kind. `pointerup` commits. `pointercancel`, `lostpointercapture` without a `pointerup`, `contextmenu` and Escape cancel and return to rest; a cancel never dismisses on velocity.

**Past the edge: tension, not a wall.** A hard stop detaches the element from the pointer.

```ts
// End of a legitimate range (slider at max, list at its first item): iOS rubber band.
// `size` is the dragged thing's dimension along the axis.
const rubberBand = (over: number, size: number) =>
  Math.sign(over) * size * (1 - 1 / ((Math.abs(over) * 0.55) / size + 1));

// Disallowed direction (toast swiped up, sheet pulled above its top): gives at most ~20px.
const capped = (d: number, limit = 20) => d / (1.5 + Math.abs(d) / limit);
```

- Motion's `dragElastic` is a constant ratio, not tension. Set it to 0 and apply a curve in `onDrag`.
- A stretch must not open a gap: extend a sheet's background past its edge (`::after` at `top: 100%`, height 200%, `background: inherit`).
- Return to the limit on a spring of about 500ms with no bounce; clamp derived values at 0.

**Release: distance OR velocity.** Distance alone ignores flicks.

| Dragged | Distance | Velocity |
|---|---|---|
| Toast | 45px | 0.11 px/ms, gesture average |
| Sheet / drawer | 25% of its height | 0.4 px/ms gesture average, or 500 px/s release velocity |
| Snap points | under 40% of the viewport: one point | above 0.4 px/ms: exactly one point in the drag direction; above 2 px/ms: jump to the last point or close |

(Alternative sheet tuning for a lighter feel: close past `min(64px, 15% of height)` or a downward flick above 0.11 px/ms measured over the last 100ms.)

- **A threshold only works with the method it was tuned on.** Gesture average is total distance divided by total time; release velocity (Motion's `info.velocity`, px/s) reads several times higher. Never mix them.
- Order of checks: ended at or moving toward rest, return. Pulled back 10px or more from its furthest point, return. Velocity over threshold in an allowed direction, go. Distance over threshold, go. Otherwise return.
- A pointer still for about 90ms before release placed the element; skip the velocity check.
- Finish on a spring seeded with the release velocity, starting where the finger left it. A throw that lands in view may bounce slightly (0.2 or less); the same move triggered by a button gets none.
- Snap back fast: about 300ms, no bounce.
- Motion's `dragMomentum` is on by default; set `dragMomentum={false}` for anything that lands on a target.
- A grab mid-animation takes over from the current position. That rules out CSS keyframes on anything a gesture can touch.

**After**
- Ignore clicks for about 300ms after a drag ends and focus for about 200ms after a fast release, so the element it ended on neither fires nor focuses.

**Reordering**
- On touch without a handle, start on a hold (about 250ms, 5px tolerance), or every scroll that starts on a row becomes a drag. A handle gets `touch-action: none` and drags at once.
- Auto-scroll when the pointer is in the outer 20% of the scroll container, faster nearer the edge.

**Gesture surface CSS**

```css
.sheet       { touch-action: none; }                              /* sheet owns the gesture */
.sheet .list { touch-action: pan-y; overscroll-behavior: contain; }
.carousel    { touch-action: pan-y; }                             /* value names what the browser keeps */
```

Prefer native `scroll-snap-type: x mandatory` for carousels; the browser's physics beat a hand-rolled spring.

## 12. Keyboard, wheel and trackpad

- **Command menus:** build on `cmdk` where the project has no equivalent; see `tools.md`.
- **Keyboard-initiated changes do not animate:** command palette toggle, arrow-key highlight, shortcut-driven reorder.
- **Never fire Enter-to-send or single-letter shortcuts during IME composition.** Check `e.isComposing || e.keyCode === 229`. Safari fires `compositionend` before the keydown that ended it, so also keep a flag cleared about 5ms after `compositionend`.
- Single-letter shortcuts do not fire while focus is in an input, textarea or contenteditable.
- **Key auto-repeat steps but never toggles.** Arrow navigation and steppers accept `e.repeat`; open, toggle and submit ignore it.
- Display and bind the platform modifier (Cmd on Apple, Ctrl elsewhere). Detect after mount, not during a server render.
- Show shortcut key chips on the primary action only, and hide them on coarse pointers.
- Enter submits or continues; Escape closes the topmost layer.
- **A trackpad swipe is one gesture.** Group `wheel` events until about 150ms of silence, pick the axis once, normalise line-mode deltas at 16px per line. Discrete things (carousel, pager) move one step per gesture.
- The wheel changes a number field only while it is focused, with `preventDefault()`. Otherwise scrolling past a form edits it.
- `wheel` with `ctrlKey` is a pinch. Zoom around the cursor and multiply: `scale *= Math.exp(-clamp(e.deltaY, -10, 10) * 0.01)`.

## 13. Polish details

- `font-variant-numeric: tabular-nums` on any number that changes (timers, prices, counters, badge counts).
- Never change font weight on hover or selection; signal with colour.
- Reserve space for everything that loads: explicit image dimensions or `aspect-ratio`, skeletons sized to the loaded state, empty states sized like the filled state.
- **No flash on refresh.** Render the real state on first paint: a cookie read on the server for server-rendered state (sidebar collapsed, active tab), a blocking inline script in `<head>` for the root theme, a client-only surface in a sized placeholder for anything else in `localStorage`.
- **Stacking:** use a fixed z-index scale (for example dropdown 100, modal 200, tooltip 300, toast 400), never 9999. Better, `isolation: isolate` on a component root gives a local stacking context so children cannot leak above unrelated UI. `position: relative` alone does not create one.
- Decorative layers get `pointer-events: none` so they cannot steal clicks.
- **Empty states teach:** a short headline, one line of explanation, and the action that creates the first item.
- Leave the page scrollbar native. Thin custom scrollbars only inside small scrollers (`scrollbar-width: thin; scrollbar-color`), with a light thumb in dark mode. Hiding the bar on a horizontally scrolling strip on a phone is fine if an edge fade or cut-off item says there is more.
- `[id] { scroll-margin-top: <header height>; }` so anchors clear a sticky header.

## 14. Touch and mobile

Gate by capability, not device. Touch and mouse coexist (iPad with trackpad, touch laptop); never sniff the user agent or infer touch from width. A desktop browser in device emulation reproduces almost none of the problems below.

**Baseline for any phone-facing app**

```html
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, interactive-widget=resizes-content">
<meta name="theme-color" media="(prefers-color-scheme: light)" content="#ffffff">
<meta name="theme-color" media="(prefers-color-scheme: dark)" content="#0a0a0a">
```

```css
html {
  -webkit-tap-highlight-color: transparent;  /* then every tappable needs its own :active */
  -webkit-text-size-adjust: 100%;
  overscroll-behavior: none;                 /* app shells; drop where pull-to-refresh is welcome */
}
button, a, input, [role="button"] { touch-action: manipulation; }   /* no double-tap wait */
button, [role="button"] { user-select: none; -webkit-user-select: none; -webkit-touch-callout: none; }
@media (hover: hover) and (pointer: fine) { /* every :hover rule */ }
```

| Symptom | Fix | Why |
|---|---|---|
| Hover stuck after tap | Hover media query above (Tailwind v4 `hover:` does this; v3 needs `future.hoverOnlyWhenSupported`) | A tap applies `:hover` until the next tap elsewhere |
| Wrong height, bottom button under the URL bar | `100dvh` for app shells, `100svh` for heroes; avoid `100vh` / `h-screen` | `vh` is the viewport with chrome collapsed; `dvh` on a hero shifts layout mid-scroll |
| Page zooms into a field | 16px field text on coarse pointers | iOS zooms below 16px and stays zoomed |
| Tap feels late | `:active` feedback plus `touch-action: manipulation` | Feedback on release reads as lag even at 0ms |
| Taps miss | 44px hit area | A finger pad is about 44px |
| Page moves behind a sheet | `overscroll-behavior: contain` on inner scrollers; a dialog primitive that locks scroll | `overflow: hidden` on `body` is unreliable on iOS |
| Content under the notch or home bar | `viewport-fit=cover` plus `env(safe-area-inset-*)` on fixed bars, sheets, toasts | Without the meta tag every `env()` inset is 0 |
| Keyboard covers the composer | `interactive-widget=resizes-content` plus `dvh` on Android; on iOS lift by `innerHeight - visualViewport.height - visualViewport.offsetTop` on `visualViewport` resize and scroll | iOS only resizes the visual viewport |
| Fixed CTA hides the last field | Pad the scroller by CTA height plus bottom safe area | The last input must scroll clear |
| Long press selects a label | `user-select: none` on controls only | Content (addresses, errors, order numbers) must stay copyable; never on `body` |
| Video goes fullscreen or will not autoplay | `muted playsinline`; start from script after a reduced-motion check | iOS requires both |
| Status bar colour mismatch | One `theme-color` per scheme, matching the top of the page | A single value is wrong in one theme |

- **Hit areas:** 44px on coarse pointers, 40px with a mouse where it fits. Keep the visual small and extend with a pseudo-element. Two hit areas never overlap: shrink to the largest non-colliding size or add spacing.

```css
.hit { position: relative; }
.hit::after {
  content: ""; position: absolute; left: 50%; top: 50%;
  width: max(100%, 44px); height: max(100%, 44px);
  transform: translate(-50%, -50%);
}
```

- **On coarse pointers show the hover look on `:active`,** wrapped in `:where()` so a control's own active style still wins. Every control then answers a press.
- Never use a non-passive `touchmove` with `preventDefault()` to stop overscroll. The one valid use is a hand-built sheet taking over from its inner list at the top while pulling down.
- Give `env()` a fallback inside `calc()`: `calc(1rem + env(safe-area-inset-bottom, 0px))`.
- **Phone layout:** controls 44px; list rows at least 44px, sheet rows 48px; page actions move under the title, stacked full width; dialogs become bottom sheets with a grab handle whose hit area is far larger than the bar; filter rows scroll sideways and never wrap; a toolbar search goes first at full width.
- **Verify on hardware.** Open the dev server by LAN IP on a phone a few years old, with the keyboard open, once in landscape, and as an installed PWA if that is a target. If you cannot, say which fixes were verified from code only.

## 15. Interaction accessibility

- **Real elements.** Clickable things are `<button>` or `<a>`. A `div` with a click handler is invisible to keyboards and screen readers.
- **Icon-only buttons get `aria-label`;** hide the glyph with `aria-hidden`. Decorative code-built illustrations get `aria-hidden="true"`; meaningful ones `role="img"` with a label saying what they show.
- **Tab order contains only what is visible.** Closed drawers, off-screen slides and inactive panels use `inert` or `visibility: hidden`. `opacity: 0` and transforms leave them focusable.
- **Focus lands clear of sticky chrome:** `scroll-padding-top` on `html` equal to the header height.
- **Dialogs move focus in on open and return it to the trigger on close.** Never leave focus on a removed node; it falls to `<body>` and the user starts from the top.
- **Anything revealed on hover is revealed on `:focus-visible` or `:focus-within`,** and on touch is always visible.
- **Composite widgets take one tab stop;** arrow keys move inside (toggle groups, menus, tabs, radio groups).
- **Errors and status are announced and adjacent:** `role="alert"` on error messages, `aria-describedby` from the field, `aria-invalid` on the input.
- **Reduced motion means gentler, not none.** Keep opacity and colour changes that aid comprehension; remove movement. No autoplaying video; show controls instead.
- **Build on accessible primitives** (Base UI, Radix, React Aria) for dialogs, menus, selects and tooltips. Focus trapping, typeahead and layered dismissal are easy to get subtly wrong by hand.

## 16. Common mistakes

- [ ] Config props (`title`, `footer={{...}}`, `leftIcon`) where children or compound parts belong; boolean variant soup.
- [ ] Wrapper component drops `ref` or `...props`, or its handler is overwritten by the consumer's.
- [ ] `<button>` without `type="button"` inside a form; a `div` with `onClick`.
- [ ] More than one primary on a surface, or solid red on a trigger instead of only the final confirm.
- [ ] No `:active` state, press deeper than the size warrants, or `transition: all`.
- [ ] Hover that moves the element, changes font weight, or is not gated to `(hover: hover) and (pointer: fine)`.
- [ ] An action or piece of information reachable only by hover or only in a tooltip.
- [ ] Focus outline removed or brand-coloured; hidden panels still tabbable; focus lost when a dialog closes.
- [ ] Input outside a `<form>`; submit that double-fires or sticks after a failed request; Enter-to-send firing during IME composition.
- [ ] Field text under 16px on touch, or zoom disabled to hide it; `autocomplete="off"` on credentials; autofocus on touch.
- [ ] Validation on every keystroke; error summary far from the field; dead zone between a checkbox and its label; input icon as a non-clickable sibling.
- [ ] Each tooltip waits its own delay; a warm tooltip still fades; dead strip between toolbar buttons.
- [ ] Submenu opens on enter or closes on the diagonal; select re-picks on a plain click; `pointerenter` highlight fighting arrow keys.
- [ ] Outside click closes every layer; a press that started inside dismisses; popover scales from centre.
- [ ] Toast timer ignores hover or a hidden tab, or restarts from full on leave; spinner flashes for a few frames.
- [ ] Drag with a hard stop, a distance-only release, `dragElastic` as "rubber band", momentum left on, or a click firing at the end.
- [ ] Animation on keyboard-triggered UI (command palette, arrow highlight).
- [ ] Numbers that jiggle (no `tabular-nums`); layout shift on load; state flashing on refresh; `z-index: 9999`.
- [ ] `100vh` app shell; `env()` insets without `viewport-fit=cover`; `overflow: hidden` on `body` as scroll lock; `user-select: none` on `body`.
- [ ] Hit area under 44px on touch or overlapping a neighbour; declared fixed from device emulation without a real phone.
