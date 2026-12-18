# Delight and character

Covers where an interface is allowed to do more than work: moments of delight, surprise, meaning carried by surfaces, deliberate friction, and sound and haptics.
Read it after the screen is structurally right and polished, when the brief asks for personality, or when a product feels correct but lifeless. Timing values and motion rules live in `motion.md`; this file decides where a special moment belongs and how strong it is.

## Contents

1. [Order of work](#1-order-of-work)
2. [Selective emphasis](#2-selective-emphasis)
3. [Kinds of moment](#3-kinds-of-moment)
4. [Meaning carried by the surface](#4-meaning-carried-by-the-surface)
5. [Deliberate friction](#5-deliberate-friction)
6. [Sound and haptics](#6-sound-and-haptics)
7. [Presence in shared spaces](#7-presence-in-shared-spaces)
8. [Choosing a product's character](#8-choosing-a-products-character)
9. [Common mistakes](#9-common-mistakes)

---

## 1. Order of work

Delight is the last layer, and it only lands on an even base.

1. **Works.** Utility, speed and correctness are assumed; nothing here compensates for their absence.
2. **Simple.** The fundamentals are in reach and everything else appears when it becomes relevant, not all at once.
3. **Continuous.** Changes are shown as changes (`motion.md`, continuity section), so the user is never lost.
4. **Evenly polished.** People notice the one neglected screen, and it lowers their opinion of the rest, the way a dirty bathroom lowers a good restaurant. Before adding a special moment anywhere, bring the rarely visited screens (settings, account deletion, error pages, empty states, the fifth step of onboarding) up to the standard of the main one.
5. **Then delight**, placed selectively.

If steps 2 to 4 are not done, do them instead. A confetti burst on a screen with a misaligned form reads as misplaced effort.

## 2. Selective emphasis

The value of a special moment falls every time it is seen. The tenth sweet is less good than the first. So the strength of a moment goes up as the frequency of the feature goes down.

| How often one person meets it | Budget | Examples |
|---|---|---|
| Many times a day | Tiny, functional details only. Nothing that delays, nothing that plays more than about 200ms, nothing that draws the eye away from the task | separators in a number that shift into place as digits are typed; an arrow that flips with the sign of a value while scrubbing a chart; a count on a button that updates in place |
| Weekly or occasional | One small flourish tied to the action's meaning | items tumbling into a trash can; rows that stack and settle while being reordered; a shimmer showing a hidden value is still updating |
| Rare or once | The full budget: an interactive or choreographed moment that marks the occasion | creating an account or first project; completing a backup; a first successful payment |
| Never required, found by curiosity | A surprise hidden in plain sight | tapping a QR code ripples it; dragging across it changes the dots |

Rules:
- **Imagine the fiftieth time.** If the moment would annoy then, it belongs one row lower or not at all.
- **Do not skip rare features; raise them.** Infrequent flows are where most products are plainest and where a special moment has the most effect, because it is still new each time it is seen.
- **One moment per flow.** Two flourishes in one flow compete, and the user remembers neither.
- **Tie it to meaning.** The moment should say something about what just happened (security task done, item gone for good, value hidden but live). Decoration with no referent is noise.
- **Never block.** The interface stays interactive throughout; anything celebratory can be skipped by simply carrying on.

## 3. Kinds of moment

Pick the kind that matches what the user just did.

- **Reward.** After an effortful or important task, mark completion briefly: confetti on a completed backup, a satisfying settle on a finished checklist. Keep it under about 1.5s and reserve it for tasks the product wants repeated.
- **Guidance with warmth.** A first-run empty state that points at the one action to take (an animated arrow towards "New tab") is friendlier than a paragraph and stops once the feature has been used.
- **Tactile response.** Things that behave like objects: a slider whose face changes expression with the rating, a bin that fills as a message grows and shakes when full. These make routine input feel handled rather than logged.
- **Anticipation.** For discovery and matching, a short build-up (a slot-machine roll, a field of stars that speeds up when the button is pressed) makes the result feel found rather than fetched. Only where a wait already exists or the result is a small event; never inserted in front of routine data.
- **Surprise.** An easter egg on something used often enough to be discovered but not so often that it grates. It responds only to an action the user would not take by accident, so it never interferes.
- **Play.** Where the product is social or creative, let outputs interact (reactions that collide, a button that can be spammed). Not everything needs a purpose in those products, but keep it away from anything involving money, health or irreversible actions.

## 4. Meaning carried by the surface

Let the container say what kind of moment this is before the words are read.

- **Destructive flows tint the whole surface**, not just the button. A sheet for deleting an account with a red-tinted background communicates seriousness at a glance; a red button on a normal sheet is easy to tap through.
- **Context sets the theme.** A sheet opened from a dark flow is dark. A step that belongs to a named mode (private, test, offline) carries that mode's colour.
- **Time is shown, not stated.** A notification that will disappear shows a border or bar counting down its remaining time, so the user knows whether they must act now.
- **State is shown on the thing itself.** Someone present gets a solid ring, someone looking elsewhere a dashed one; a concealed balance shimmers to show it is live. Prefer changing the object over adding a label beside it.
- **Position can be content.** A reaction placed exactly where the user tapped says what it refers to. Store such positions as percentages of the target, not pixels, so they hold across screen sizes.

## 5. Deliberate friction

Speed is the default, and a few moments deserve the opposite. Add friction only where a pause protects the user or others, and make the friction itself feel considered.

- Before an irreversible or high-stakes action, ask for a small deliberate gesture: press and hold, type the name, tick a short checklist.
- Before entering a space with strangers or shared consequences, a personal gesture such as signing a name raises accountability even though it binds nothing.
- Keep the contrast: instant inside the core loop, slower at its edges. Friction everywhere is just a slow product.
- Friction must never be the only confirmation of success, and must have a keyboard and assistive-technology equivalent.

## 6. Sound and haptics

- Three tests for any sound or haptic. **Causality:** it is obvious what caused it, because it fires on the actual event (the toggle flipping, the item snapping home) and its character matches that event's physicality. **Harmony:** the visual, the sound and the haptic land on the same frame. **Utility:** it earns its place; feedback on everything trains people to ignore all of it.
- **Design the interaction first, then fit the sound to its timing.** A sound that lands 80ms after the visual reads as a glitch.
- Use them for moments that already have meaning: arrival and departure, completion, a destructive action finishing, a shared reaction. Not for hover, typing or navigation in a work tool.
- **Off by default on the web**, on by default only where the platform convention allows (native mobile, games, social). Always respect the system mute switch and provide a setting.
- On the mobile web, see `tools.md` (haptics) for the library and its presets.
- Haptics confirm a physical-feeling event: a snap point reached, a toggle thrown, a reaction received. One short tap, never a pattern, and never on every keypress.
- Sound and haptics accompany a visible change; they are never the only signal.

## 7. Presence in shared spaces

In collaborative or social products, show that the other person is there and what they are attending to.

- Arrival and departure are events: mark them briefly rather than silently updating a list.
- Show partial attention as its own state, distinct from present and absent.
- When two people act at once, let the layout reflect it (split space evenly) instead of queueing one behind the other.
- A flow that needs both people pauses when one leaves, and says so.

## 8. Choosing a product's character

Decide this once per product, then hold it. It bounds every choice above.

1. **Name three principles in plain words** that the product will be judged by, for example simplicity, fluidity and delight. Three is enough to settle arguments and few enough to remember.
2. **Place the product on the tool-to-toy line.** A daily work tool gets rows one and two of the table in section 2 and almost nothing else. A consumer or social product may use all of it. A product handling money or health stays restrained in the core flow and spends its budget on the rare moments around it.
3. **Find the one or two things only this product has**: a bespoke typeface, a signature transition, a way of presenting its main object. Spend effort there. Distinctive products are remembered for a small number of things done unusually well.
4. **Write the result where the next session will read it**: the project's design notes, or `taste.md` if it applies across projects.

## 9. Common mistakes

- [ ] A special moment added while rarely visited screens are still unpolished.
- [ ] Delight on something used many times a day that takes longer than about 200ms or pulls the eye off the task.
- [ ] The same flourish reused across the product until it stops being noticed.
- [ ] Rare, important flows (first setup, backup, deletion) left plain because few people see them often.
- [ ] More than one flourish in a single flow.
- [ ] A celebration that blocks input or cannot be skipped by carrying on.
- [ ] Decoration with no connection to what the user just did.
- [ ] A destructive action signalled only by a red button on an otherwise ordinary surface.
- [ ] A timed notification with no indication of how long it will stay.
- [ ] Friction on routine actions, or high-stakes actions with none.
- [ ] Sound or haptics on by default on the web, ignoring mute, or used as the only signal.
- [ ] An easter egg that can be triggered by accident or that interferes with the normal action.
- [ ] Playful behaviour in flows involving money, health or irreversible changes.
- [ ] No stated principles for the product, so each screen picks its own level of personality.
