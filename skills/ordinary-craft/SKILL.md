---
name: ordinary-craft
description: Finn's own design-engineering skill for building, polishing and reviewing interfaces across web apps, landing pages, native mobile apps (iOS, Android, React Native) and desktop software. One process plus topic references covering product type, hierarchy and layout, responsive and adaptive structure, typography, colour and surfaces, components, forms and interaction details, motion decisions and implementation, delight, native mobile, preferred tools, and review and pre-launch checks. Use it whenever building or restyling a screen, component, form, landing page, dashboard or app screen; when adding, tuning, debugging or removing animation or gestures; when something "feels off", looks generic or AI-made; when choosing a value (padding, radius, shadow, duration, easing, contrast, type size); when adapting a design to another device or platform; and when reviewing UI code or checking a product before launch. Prefer this over the individual source skills it was distilled from unless the user names one of them.
---

# Ordinary Craft

A single process for interface work, with the detail kept in topic files that load only when the work needs them. The process is the point: outputs differ from screen to screen, but the order of decisions and the bar stay the same.

## 0. Name what is being built

Before anything else, say which kind of product this is, because it changes the density, the motion budget, the navigation model and what "good" means. A landing page built with dashboard restraint is flat; a dashboard built with landing-page expressiveness is exhausting.

| Type | Tell | Read first |
| --- | --- | --- |
| Web app or product UI | logged-in, used repeatedly, tables, forms, settings | `references/product-types.md` |
| Landing page or marketing site | public, seen once or rarely, read and scrolled, sells something | `references/product-types.md` |
| Native mobile app | Swift or SwiftUI, Kotlin or Compose, React Native or Expo | `references/product-types.md`, then `references/native-mobile.md` |
| Desktop software | Electron, Tauri, AppKit, WinUI; windows, menus, shortcuts | `references/product-types.md` |

A product often spans several (a marketing site in front of an app). Name the one this task is in. The web-specific reference files (CSS snippets, `motion-implementation.md`, `layout-and-adaptation.md`) still supply the decisions on native and desktop; only their code is web-only.

## 1. Find the phase first

Every piece of interface work sits in one phase. Working in the wrong phase wastes the pass: polish applied to a layout that is still wrong gets thrown away with the layout, and a review of something still being explored reviews the wrong thing.

| Phase | The user is saying | Do | Read |
| --- | --- | --- | --- |
| Undecided | "try a few", "not sure which", "show me options" | Prototype: section 3 | the files the brief touches |
| Foundation | "build this screen", "lay this out", "the layout looks off" | Structure, hierarchy, spacing, copy | `references/foundations.md` |
| Structure | "make it responsive", "works on mobile", "breaks in German", "adapt this for desktop / print / email" | Layout that survives resize, translation and mirroring; adapting to another context | `references/layout-and-adaptation.md` |
| Material | "pick fonts", "fix the colours", "dark mode", "cards look flat" | Type, colour, surfaces | `references/typography.md`, `references/color-and-surfaces.md` |
| Pieces | "build this card / form / menu / component" | Component behaviour and states | `references/components-and-interaction.md` |
| Motion | "animate this", "it feels janky", "the transition is wrong" | Decide, then implement | `references/motion.md`, then `references/motion-implementation.md` |
| Character | "it works but feels lifeless", "give it personality", "make this moment special" | Place delight selectively | `references/delight.md` |
| Done | "review this", "does it look right", "we launch Thursday" | Review or pre-launch sweep | `references/review-and-ship.md` |

For motion in a native iOS app (a sheet that changes shape, an element that travels between screens, numbers, lists, charts), use the `ordinary-mobile-interaction` skill if it is installed: it has the patterns, measured values and compile-checked SwiftUI examples.

Before hand-writing a text morph, a command menu, haptics or a glass lens, read `references/tools.md`: it names the library or technique this skill prefers for each and how to call it.

State the product type and the phase in one line before starting. Load at most two reference files at a time. Each file holds its own craft bar, and four bars loaded at once get applied loosely; two get applied properly. If the work spans more, go in the table's order and finish one phase before loading the next.

For a new screen with no constraints given, the order is always: foundation, material, pieces, motion, character, review. Motion comes late because it cannot rescue a weak layout, and it is the easiest part to overdo. Character comes after that because a special moment only lands on a screen that is already evenly polished.

## 2. Rules that hold in every phase

These apply even when no reference file is loaded.

1. **Read the project before writing.** Find the styling system, tokens, fonts, existing components and motion library, and build with them. A component made from different materials answers a question about an interface nobody is building. If the `scan` skill from `ordinary-interfaces` is available, run it first: it reports the scales, notation and motion values the codebase already uses.
2. **Subtract before restyling.** Agents add: a caption that restates the heading, an icon on every label, a divider where spacing already separates, a border on a surface that has a shadow. Remove what should not exist first, since there is no point choosing a better colour for something about to be deleted.
3. **One primary thing per view.** One primary action, one focal element. When everything is emphasised, the eye has nowhere to land and the screen reads as flat.
4. **Respond at once, and design behaviour with the visuals.** Feedback starts on press, not on release, and continues through the interaction. How something moves and responds is decided together with how it looks, not added afterwards.
5. **Design with the worst content, not the prettiest.** The longest real name, a two-line title, forty rows, zero rows, a missing avatar, a failed request. Tidy placeholder content makes every design look fine and hides the decisions that matter.
6. **Every state is part of the component.** Default, hover, focus-visible, active, disabled, loading, empty, error. A component with only its default state is a drawing of a component.
7. **Motion needs a reason and must be interruptible.** If the reason cannot be said in a clause (shows where something came from, confirms an action, keeps context during a change), do not animate. Anything the user triggers many times a day or by keyboard gets no animation or a near-instant one, because repetition turns delight into delay.
8. **Use exact values and the project's tokens.** Never "a subtle shadow" or "a quick transition" in code review or in a plan: give the token or the number, so the next pass does not have to guess again.
9. **Transform, do not swap.** When the before and after are the same object, show it as the same object: rotate it, hold the shared part still, or move the one element. A crossfade is the fallback for things with nothing in common, not the default.
10. **Look at it, and know what looking cannot tell you.** Run the page and check the result at the size and in the theme it will be used, on a narrow viewport as well, with keyboard only once. Code that reads right is not evidence the interface is right. If it cannot be run, say so plainly. Layout, states and contrast can be verified this way. Feel cannot: whether motion is right, whether a screen has the intended character. Never report those as right. Say what was verified, name what needs the user's eye, and make it cheap for them to judge (section 5).

## 3. Prototype mode (undecided phase only)

Use when a decision has not been made. If the user already knows what they want, build that one thing; three answers to a settled question waste the run.

1. Narrow to one piece of UI and restate the brief in a sentence: what it is, where it lives, what it must do.
2. Name three directions (up to five if the space is wide), each differing on a stated axis such as layout, density, personality, motion or interaction model. Name them by direction ("Quiet", "Dense", "Editorial"), not "A/B/C". Two that differ only in accent colour or copy are one direction.
3. Build them in a throwaway route or single HTML file that production code never imports. If the piece already exists, the current version is variant one, unchanged, so the others are judged against something real.
4. Every variant fully works, uses the project's real tokens and the worst-case content, and gets the same craft from the reference files. A sloppy variant loses on execution and teaches nothing about its direction.
5. Show one variant at a time, full size, in realistic surroundings, with an instant switcher. Thumbnails side by side distort spacing and scale.
6. End with a decision: write down what was picked, the values, and what was rejected and why. Then integrate only the chosen variant and delete the rest.

## 4. Review format

When reviewing, give a one-line verdict first (**Blocked**, **Approve with changes** or **Ship it**), then one table ordered by how much each finding hurts the user, not by file order:

| Severity | Where | Before | After | Why |
| --- | --- | --- | --- | --- |
| Blocking | `Drawer.tsx:41` | `500ms ease-in-out` | `250ms cubic-bezier(0.32, 0.72, 0, 1)` | A slow start reads as lag after the tap |

Severity is one of **Blocking** (breaks an interaction or accessibility), **Should fix** (a real defect that excludes no one) or **Nit** (optional polish). Before and After hold the exact current value and its replacement, not advice, so the fix can be applied without another round of guessing. Broken behaviour and accessibility failures go above anything aesthetic. End with what was run or viewed and what was only inferred from code. If nothing is wrong, say "Ship it" and stop; invented nits spend the reader's trust. The full standards are in `references/review-and-ship.md`.

## 5. The feedback loop

Most of the quality in interface work comes from the rounds after the first build, so make each round cheap and exact.

**Give the user something to point at.** After building, say where to look and list the two or three things most likely to be wrong. For anything with more than two states or any non-trivial motion, build a throwaway judging page: every state clickable in any order, with 0.5x and 0.1x speed toggles. With several states there are too many transitions to find the bad one through normal use. Delete the page when the values are settled.

**Turn vague feedback into an exact target before changing code.** Words lose precision that the user had when they saw the problem. Resolve two things first:

| The user says | Pin down |
| --- | --- |
| "feels sluggish / slow / heavy" | the delay before it starts, the duration, the easing, or the distance travelled |
| "looks off / weird" | which element, then which property: position, size, spacing, colour, weight, radius |
| "janky / glitchy" | which transition between which two states, and at what point in it |
| "too much / too busy" | what to remove, not what to shrink |

If the element is not obvious, ask the user to point: a selector or class name, a pasted annotation (tools such as Agentation capture selector, position and a note as markdown), or a screenshot of just that element. Then search for that exact selector instead of guessing which "blue button" was meant. One short question costs less than a round spent fixing the wrong thing. If the answer is clear from context, do not ask.

**Change one thing per round** when tuning feel, and state the old and new value, so the user can tell which change did what.

**Treat the fix as possibly structural.** When the user describes something that looks wrong and no value explains it, the model is usually wrong (lines interpolating where they should rotate, a copy fading in beside the original), not the timing.

## 6. Keep the user's taste

`references/taste.md` holds rules that came from the user's own corrections. Read it at the start of any build or restyle; where it disagrees with another reference file, it wins, because it is the only file written by the person the work is for.

Guidelines describe principles; feedback addresses instances. Each round of pointed feedback is the raw material for this file. When the user corrects a design choice (says it outright, edits a value by hand, nudges the same thing twice, reverts a change, or picks one variant over another), offer at the end of the task to record it. Follow the format in that file. Only record what the user expressed, never a rule that merely seems like good practice, and write only what they approve: a wrong rule repeats in every later session exactly as the original mistake would have.

## 7. Which source wins

Several sources can give a value for the same thing. Resolve them in this order, and say which one a value came from when it matters:

1. **`references/taste.md`**: what the user has corrected or confirmed.
2. **The project's own system.** A 7px radius in a product built on 7px is correct. A finding is "this breaks the project's own scale" before it is "this differs from a reference".
3. **`ordinary-interfaces`**, the user's evidence-graded rule set, for any checkable value: contrast, hit areas, spacing ratios, type sizes, durations, radius. Look a value up with its `rule` command, measure a colour pair with `contrast` and a padding and gap pair with `space` instead of estimating, and cite the rule id and its grade (`[spec]`, `[measured]`, `[convention]`) in reviews.
4. **This skill's reference files**, for process, feel, motion craft, character, and anything the levels above do not settle.

Two exceptions run against that order. Anything graded `[spec]` and the seven accessibility floors (contrast, never colour alone, hit areas, text alternatives, visible focus, motion safety, reflow) override both the project and taste, because a house convention does not repeal WCAG. Run the `a11y` command as the gate before calling anything ready to ship. And where this skill and `ordinary-interfaces` disagree on a number, `ordinary-interfaces` wins and the difference is worth telling the user about, since both are theirs and one of them should be corrected.

If `ordinary-interfaces` is not installed, say so once and use the values in the reference files.

## 8. What this skill does not cover

- **Faux product UI and animated product demos** for marketing pages: use the `stageshow` skill, which ships its own kit and filming scripts.
- **Brand direction and visual identity** for a specific brand: use the brand skill for that brand if one exists.
