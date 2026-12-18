---
name: ordinary-mobile-interaction
description: Builds, applies or specifies interactions and motion for native iOS app screens in SwiftUI, reasoned from principles of morph, transition, interaction, timing and atmosphere. Covers sheet morphs, shared-element transitions between screens, travelling loading states, number and label transitions, list and grid reordering, chart morphs, animated gradient backings and idle loops. Part of Finn's ordinary-craft skill. Use whenever the user asks to animate or morph something in an iOS or SwiftUI app, wants a transition "like Family" or another polished wallet or finance app, pastes a 60fps shot prompt or slug, asks for a motion spec for a mobile interaction, or says a native transition feels abrupt, janky or disconnected. SwiftUI first. For web motion use ordinary-craft.
---

# Ordinary: mobile interaction

Builds one piece of native motion properly: reasoned from principles, built so it holds together when interrupted, then run on a simulator and handed to the user to judge.

Good mobile motion is mostly continuity. In the reference study behind this command, 20 of 29 interactions were one object becoming another, nearly all on fast, lightly damped springs. So the work is rarely choosing a curve. It is deciding what persists, what the anchor is, and building it from one state change.

## 1. Reason from principles, then name the pattern

Read `references/principles.md` first, every time. It holds the principles for morphs, transitions, interactions, timing and atmosphere, each with a test you can check at slow speed. The patterns and example files are those principles applied to situations that have come up; they are not a catalogue to copy from. A reference recording shows one answer. Take the reasoning from it, never the scene.

Before choosing anything, say in one line each: what persists, what the anchor is, and what the direction means. Then see whether a known pattern already answers it.

| Pattern | It is this when | Example file |
|---|---|---|
| Container morph | a sheet or card changes size and content in place; a pill grows into its card; a composer resizes with the keyboard | `examples/MorphingSheet.swift`, `examples/PillExpand.swift` |
| Shared element | one thing appears on both screens; a card grows into the full screen; a preview turns into the real view | `examples/SharedElement.swift`, `examples/CardToScreen.swift` (with drag to dismiss) |
| Travelling status | a loading state should end up where the result lives | `examples/TravellingStatus.swift` |
| Text and numbers | a count, amount or label changes | `examples/TextAndNumbers.swift` |
| Collections | items reorder, regroup or gather; a carousel pages between items | `examples/Collections.swift` |
| Data | a chart changes range or is scrubbed | `examples/ChartScrub.swift` |
| Character | one special moment on a finished screen; a gradient backing; ambient colour; an idle loop | `examples/GradientBacking.swift`, section 10 of the reference |

If it matches none of these but something does persist, derive it with the nine questions in section 6 of the principles file and say that you did. If the before and after share nothing, it is not a morph at all. Say so and use the plain screen change: outgoing scales to 0.95 and fades, incoming rises from 0.95. A forced morph between unrelated things is worse than that.

Then read the matching section of `references/patterns.md`, plus its sections 2 and 3 (values and construction rules).

## 2. Gather what exists

- **The project.** Find its existing springs, durations, haptics and button styles and use them. `examples/Motion.swift` applies only where the project has none. Note the deployment target: the examples need iOS 17.
- **A reference, if the 60fps tools are connected.** When the user gives a shot slug or prompt, call the breakdown for that shot. Otherwise search for the closest shot to the request and read its breakdown. Its timing labels are coarse (fast, medium; subtle, bouncy); prefer the measured values in the reference file, and use the shot for the states and the order of events. Then name which principles the shot is applying, and build from those, so the result fits this screen and is not a copy of that one. These calls share a daily limit, so fetch only shots that will be used. If the tools are not connected, carry on from the reference file and say so once.
- **The user's taste.** If `ordinary-craft` is installed, its `references/taste.md` overrides the values here.

## 3. Ask what they want

Unless the request already says, ask once:

1. A standalone SwiftUI view with a `#Preview`
2. Apply this motion to the screen being worked on
3. A motion spec

If asking is not possible, write the spec briefly, then build the standalone view.

## 4. Build

Start from the example file for the pattern and keep its structure. The rules that decide whether it holds together:

- One state change inside one `withAnimation` drives everything. For a two-state morph, one animated progress value computes size and both fades.
- Fix an anchor. In a sheet, the bottom edge and the action button stay put.
- The container persists and its content is keyed and crossfaded. Old content leaves before new content is fully in.
- Press feedback starts on touch down, through a `ButtonStyle`.
- One haptic per step, on the same frame as the state change.
- Every animation goes through a Reduce Motion resolver.
- No `asyncAfter` chains. The user will tap mid-animation.
- Write original content. Recreate the motion, never another app's copy, brand or artwork.

When applying to an existing screen, change the fewest lines that achieve it, and do not restyle the screen.

## 5. Spec format

```md
## <Interaction name>
**Pattern:** <one of the seven, or "derived">
**Persists:** <the one element that exists before and after>
**Trigger:** <gesture and target>
**States:** <start> → <end>, and what persists between them
**Anchor:** <what does not move>
**Sequence:**
1. 0ms: <what starts>, with its spring or curve in numbers
2. <offset>: <what follows>
**Stagger:** <step and total, or none and why>
**Haptic:** <type, on which frame>
**Reduce Motion:** <what it becomes>
**Principles applied:** <the three or four that carry it>
**Why it works:** <one or two sentences>
```

## 6. Verify, then hand over

1. Type-check or build. A view that was not compiled is a draft; say so if it could not be built.
2. Run it on the iOS Simulator where one is available, and exercise each state, the reverse path, and a tap in the middle of the animation.
3. Check it with Reduce Motion and the largest Dynamic Type size turned on.
4. Report what was verified and what was not. Screenshots prove the end states and the layout. They do not prove the motion.
5. Run the tests from the principles that apply (is there a still point on every frame, does a mid-way tap reverse everything as one, is any content stretched) and report each as pass, fail or not checked.
6. Tell the user how to judge it: in the Simulator, Debug then Slow Animations, and which two or three moments to watch (the content crossover, the anchor, the reverse path). Feel is their call. Change one value per round and state old and new.

When the user corrects a value twice or reverts a choice, offer to record it in the `ordinary-craft` taste file.

## What this does not cover

- React Native, Compose and web. The patterns and construction rules still apply; the code does not. See `ordinary-craft` and its `native-mobile.md`.
- Whether something should animate at all on a screen used constantly. That decision is in `ordinary-craft`, `references/motion.md`.
