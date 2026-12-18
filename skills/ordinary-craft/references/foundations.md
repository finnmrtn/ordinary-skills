# Foundations: hierarchy, layout, density, actions, copy, icons, point of view

Covers what goes on a screen, in what order of importance, how much of it, where it sits, what it says, and how to stop the result looking like every other generated page.
Read it before building or reviewing any screen's structure, and whenever a UI "looks off" or "looks AI-made" and you cannot name why.

## Contents

1. [Decision order](#1-decision-order)
2. [Visual hierarchy](#2-visual-hierarchy)
3. [Action hierarchy](#3-action-hierarchy)
4. [Density: how much to show](#4-density-how-much-to-show)
5. [Layout and placement](#5-layout-and-placement)
6. [Spacing and proportion](#6-spacing-and-proportion)
7. [Grouping and structure](#7-grouping-and-structure)
8. [Worst-case content](#8-worst-case-content)
9. [Interface copy](#9-interface-copy)
10. [Icons](#10-icons)
11. [Illustration](#11-illustration)
12. [Removing the generated look](#12-removing-the-generated-look)
13. [Giving the screen a point of view](#13-giving-the-screen-a-point-of-view)
14. [Principles to reason with](#14-principles-to-reason-with)
15. [Review method](#15-review-method)
16. [Common mistakes](#16-common-mistakes)

---

## 1. Decision order

Work top to bottom. Each step constrains the next; most weak screens come from starting at step 4 (picking components) before steps 1 to 3 are answered.

1. **Next step.** Name the single thing the user should do first on this surface. That is the one primary action. If there is no next step most of the time (a status page, a read-only report), there is no primary.
2. **Amount.** Decide the least content that answers the question the surface exists for. Cut before arranging.
3. **Placement.** Pick the column width by page type, then put each control next to what it affects.
4. **Component.** Plain rows for lists and navigation, a card for one unit of related data, a table for many records. Inline first; a modal only for a focused task or a confirmation; a toast only for a result the user cannot otherwise see.
5. **Surface, type, colour, motion.** Only now. These express the ranking decided above; they cannot create one.
6. **Review** at zoom, with worst-case data, in every state (section 15).

Standing habits that apply at every step:

- **Remove before adding.** When a screen feels busy, delete a border, container, icon, caption or repeated word before restyling anything. Deletion cannot introduce a new problem and gives every survivor more weight for free.
- **Reuse before inventing.** Find the product's existing recipe (button classes, card, table helper) and match it exactly, because a near-match reads as a bug. A new component needs a stated reason.
- **Match the neighbour.** Siblings share height, padding, radius, text size and text colour. Check the neighbours before choosing any value.
- **A rule is global.** When you change a pattern, change every instance in the same pass; a half-applied rule is worse than the old one.
- **Smallest change that fixes it.** Adjust in 2px, one neutral step, or 5% of opacity. Do not redesign when a nudge will do, and do not bundle unrequested changes.

## 2. Visual hierarchy

Hierarchy is made by quieting everything except the important thing. Making the important thing louder while its neighbours stay loud produces a screen where nothing leads.

**The emphasis ladder**, strongest first. Assign each element one rung; if two unrelated things share the top rung, demote one.

| Rung | Treatment | Use for |
|---|---|---|
| 1 | Strongest-contrast solid fill | the one primary action |
| 2 | Raised surface (surface colour + edge/shadow) | secondary actions, cards, the chosen option |
| 3 | Quiet fill only | selected rows, input wells, chips |
| 4 | Text only | links, tertiary actions, labels |

**Rank text with a size step plus a contrast step, before weight.** Three text contrast levels cover almost everything: strong (titles, values, the variable part of a line), secondary (descriptions, body), faint (meta, placeholders, units, "(optional)"). Weight jumps read as loud in dense UI and bold on hover reflows the line, so keep to one or two weights and let size and contrast do the ranking.
- Alternative: a single-weight system (everything at Medium) is calmer still and suits dense product UI. Editorial and marketing pages can use weight contrast as a deliberate type decision.
- Any text the user must read to act still passes 4.5:1. If the faint level fails, use the secondary level for that text.

**Mixed-contrast lines** point the eye at what changes: label faint + value strong (`Status` **Failed**), or lead words secondary + key noun strong in a display title. Keep emphasis inside a sentence monochrome, because a coloured word in running text looks like a link.

**Colour carries meaning, never rank.** Reserve hue for status (success, danger, warning, info) and identity (a category or tier). If colour is also used to say "this is important", it can no longer say "this failed". If the brand colour is green, pick a different success colour, or users cannot tell "primary action" from "it worked".

**One landing point per region.** One large figure with a small label directly under it beats a grid of six equal stat tiles, because the eye needs a single place to start. Put the number above its label, consistently.

**Do not restate.** A card under a heading does not repeat the heading. View switches say "Live / All" when the page title already says "Projects". A description that rephrases its title gets deleted.

**No eyebrows by default.** A small label above a title, "Step 1 of 4" above a progress bar, or a warning icon before an alert title each add a rung to the hierarchy without adding information. Add a kicker only when it encodes something the title does not.

## 3. Action hierarchy

**One primary action per surface** (page, modal, card with its own actions). Two strong buttons cancel each other and the user has to read both to find the next step.

| Tier | Look | When |
|---|---|---|
| Primary | strongest solid fill | the real next step; at most one; may be absent |
| Secondary | surface colour with an edge or small shadow | Cancel, Export, alternatives |
| Utility | small round pill or icon button | actions that belong to content: copy, filter, back, row actions |
| Tertiary | plain text, link word underlined | available without competing |

Rules:

- **Default the primary to the neutral extreme** (near-black fill in light, near-white in dark) in product UI. It wins on contrast alone and leaves hue free for status. Alternative: a brand-accent primary is fine on marketing pages or when the brand requires it; then that hue is retired from status use.
- **No mid-grey filled buttons in light mode.** A grey fill reads as disabled and muddies the ladder. Secondary buttons separate from a same-colour surface with an edge, not a fill change.
- **Destructive is never the primary.** The trigger on the page is a secondary button with danger-coloured text. The solid danger fill appears only on the final confirm inside its dialog, where it must feel unmistakable and never like the safe default.
- **In a "give something up" dialog, the keep option gets the primary weight.** The safe choice should be the easiest to hit.
- **Separate destructive from constructive actions** with space or a divider. Adjacency implies equivalence, and it invites mis-clicks.
- **Order of a pair:** on desktop, secondary first and primary at the far right, so the eye ends on the next step. On a phone, stack full width with the primary (or the confirm) on top, nearest the content it concludes.
- **Shape signals ownership.** Round pills for in-content and in-row actions, control-radius rectangles for page and dialog actions. The user learns whether a button acts on the item or on the surface.
- **Emphasis extras only on the primary.** Keyboard-shortcut chips, trailing arrows and leading icons spread across every button stop meaning anything. Use an external-link arrow only where a link truly leaves the app.
- **Disable until the action can work,** and show loading inside the same button (label swaps to spinner + "Saving…" at a fixed width). A button that errors on press is worse than one that waits, and feedback belongs where the eye already is.
- **Keep the primary reachable.** On a long page, anchor it in a persistent bar; on mobile, pad a fixed bottom bar with `env(safe-area-inset-bottom)` so it does not cover the last field.

```css
.actions { display: flex; justify-content: flex-end; gap: 8px; }
@media (max-width: 767px) {
  .actions { flex-direction: column-reverse; }      /* primary last in DOM, first on screen */
  .actions > * { width: 100%; }
}
```
Use `column-reverse` only if focus order still makes sense; otherwise reorder in markup per breakpoint, because DOM order must match visual order for keyboard and screen-reader users.

## 4. Density: how much to show

Show the least that answers the question the page exists for. A summary page answers "is everything OK?", not "show me everything".

| Where | Rule |
|---|---|
| Summary list on an overview | 5 to 6 rows, then "View all" after it or a pager under it |
| Full list page | roughly one viewport of rows, rounded to 10, 20, 25 or 50 |
| Time breakdown | one natural period of the unit: 24 hours, 7 days, 30 days, 12 months |
| Card grid | a whole multiple of the column count, 2 to 3 rows |
| Skeleton rows | the page size, at most 10 |
| Stats on a phone | label-left, value-right rows with hairlines, so six stay a glance |

- **Gate by state.** Ask "who is looking, and what can they do now?" A new account can see only the steps to get started; once done, those steps shrink to one section and then leave. Returning users get the data.
- **Hide sections that are empty, finished or not yet relevant.** Hide rather than delete; they return when they have content.
- **Progressive disclosure.** Reveal the next choice only after the current one is made. Forty settings on one flat page bury everything equally; group them under navigation with sections. Avoid more than two levels of nested menus; flatten and use breadcrumbs.
- **Remove duplicate widgets.** The same number in two places makes the user wonder which is right. Fold secondary numbers into the card they belong to.
- **Never show fake data to users.** No invented metrics, placeholder testimonials or sample rows in a live product. An honest empty state builds more trust than plausible filler.
- **Tight is fine once the hierarchy is clear.** Product UI rewards density (compact rows, 13 to 14px text) when ranking is unambiguous. Sparse and unranked is worse than dense and ranked.

**Empty, loading and failed states share one layout** so the page does not change shape when data lands.
- Empty: a quiet centred panel without table chrome, a small icon (not in a box), two single-line sentences: what is missing, then what to do. "No projects yet." / "Create a project and it will appear here." Add a button only if the creating action is not already visible on the page. Empty is a state, not an event; it should not shout.
- Failed load: same layout, what failed plus what to try, and one secondary "Try again".
- Loading: the same panel with a spinner, or skeletons that keep labels and column widths and replace only values. Hold min-heights so buttons do not move. Never show a wrong or optimistic label while loading.

## 5. Layout and placement

**Pick the column by page type.** Width follows the job, not the monitor.

| Page type | Max width | Reason |
|---|---|---|
| Read top to bottom (home, overview, guide) | ~800px, centred | one scan path, comfortable line |
| Data (tables, charts, usage, plans) | ~1200px | tables and charts need width |
| Form, flow, sign-in | ~440px | one field per line, eyes do not travel |

- Cap prose at about 65ch (hard limit 75ch) whatever the column. If type sizes scale, scale the column widths by the same factor.
- When a narrow column sits inside a padded card, add the card's padding to the card's width (800 + 2 × 12) so its text aligns with an unboxed 800px column elsewhere.
- Hang markers (step numbers, list icons) in the margin when there is room, so every line of text starts on one left edge and the column stays centred on the text, not on the markers.
- Set breakpoints where the content breaks, not at device names. A simple page does not need a 12-column grid.
- An asymmetric split (wide column plus narrow one) has more direction than two equal halves. Use equal halves only when the two sides are truly peers.
- Default to text beside or below an image. Text on a full-bleed image needs a scrim and contrast checks on every crop.

**Placement table**

| Element | Goes | Why |
|---|---|---|
| Section actions | right of the section title, vertically centred on title + description | found where the eye finishes the heading |
| Actions vs the data they act on | above it, never under it | you choose what to do before reading the result |
| Paging | below the data, outside its card: count left, Previous / Next right | moving on happens after reading |
| "View all" | after the section's content | same |
| A control that sets something | beside or directly above the thing it sets | proximity is the label |
| Filters | one row, search at the far end; scroll sideways on narrow screens | a wrapped second row pushes data down and looks broken |
| Breadcrumbs | top-left, replacing back buttons | one way back, location always visible |
| Page-level actions | top-right of the page chrome | consistent across pages |
| On a phone | section actions drop under the title, full width | no room beside it |

**Navigation vs tabs.** Tabs or a segmented control switch views of the same thing (This week / This month). Separate destinations (Account / Billing) are navigation and get their own URLs. Name items by the user's mental model, and if people search for a word the nav does not use, rename the nav.

## 6. Spacing and proportion

**Use a short ladder and stay on it:** 2, 4, 6, 8, 12, 16, 20, 24, 32, 48, 64. Nudge in 1, 2 or 4px; move blocks in 8, 16 or 32px. Off-ladder values are how a screen ends up with eleven slightly different gaps.

**Spacing encodes relatedness.** Three bands, clearly separated:

| Relationship | Gap |
|---|---|
| Inside a control, icon to label, title to its description | 2 to 8px |
| Between sibling items, fields, cards | 12 to 20px |
| Between sections | 24 to 32px padding each side (48 to 64px content to next title) |

Default section recipe: title, 6px, description, 24px, content, with 32px of room above and below. Title-to-description gaps tighten as the title shrinks (about 8px under a display title, 6px under a section title, 4px under a page title, 2px under a card title) because the pair must read as one unit.

**Proportion rules**

- **Equal padding.** Top/bottom padding matches the sides on bars, strips and cards. Unequal padding reads as misalignment. An icon button in a bar is as wide as the bar is tall.
- **Space above equals space below** for anything sitting between two things (dividers, separators, a notice).
- **One control height per context:** inputs, buttons, selects and dropdown rows share it (36px desktop and 44px touch are good defaults), so mixed rows align without effort.
- **Derive heights from the text:** height = line-height + 2 × padding (36 = 20 + 2 × 8). Recompute when the line height changes instead of hard-coding.
- **One left edge** for all text in a column. When centring a row with a marker, centre the text.
- **Icons** align to the first line of text, or centre on the title-plus-description block as a whole.
- **Hug or fill, decided per element.** Table columns, toggles and desktop dialog buttons hug content so labels never wrap; inputs in a modal and phone action stacks fill.
- **Nested radius = outer radius − the gap between them** (padding or border). Reusing the parent radius on an inner element leaves a visibly uneven corner.
- **Fixed ratios:** media 16:9, action cells 1:1, thumbnails share their card's ratio. Logos in a row get equal optical weight (scale each by a few percent), not equal bounding boxes.
- **Numbers:** `font-variant-numeric: tabular-nums` wherever digits line up. In tables, right-align numeric columns that users compare so magnitudes stack, and left-align text. Alternative: left-align every cell in narrow record tables where one shared edge under each header matters more than comparing magnitudes; never mix both conventions in one product.

```css
.stack   { display: flex; flex-direction: column; gap: 16px; }   /* gap, not child margins: no trailing space, nothing leaks out */
.row > * { min-width: 0; }                                       /* lets flex children truncate */
.card    { --r: 12px; --p: 8px; border-radius: var(--r); padding: var(--p); }
.card > .inner { border-radius: calc(var(--r) - var(--p)); }
```

Skip baseline grids in product UI; mixed control heights fight them. They belong to long-form reading layouts.

## 7. Grouping and structure

- **Group with space first, fill second, a line last.** Lines and boxes are the loudest grouping tools and the first thing to remove. If spacing already separates two sections, the divider is noise.
- **One depth cue per surface.** Border plus shadow plus ring plus gradient on one card is hedging. Choose the product's elevation method and use it everywhere.
- **No double borders.** A bordered element inside a bordered container drops its own edge on the shared sides.
- **Cards are for one unit of related data.** Do not chop a page into identical cards because cards exist. A list is plain rows; a card inside a card usually means the outer one should go.
- **Structure is information.** Numbering, rules, outlines and labels must encode something true about the content. Number items only if they are a sequence. Draw a box only if the contents act as a unit.
- **Separators run edge to edge** with equal space above and below. A sticky header's border appears only once content scrolls under it; a line with nothing beneath it is noise.
- **Choice lists:** separate rows with small gaps, selected shown by a stronger fill. Lines between options and an outline on the selected one add two signals where one does.
- **Status in a table is a coloured dot plus text,** not a pill in every row; a column of badges competes with the data.
- **Buttons do not go inside information cards** on small screens; group the information in one surface and put the actions below it, where they are found.
- **Badge vs tag vs marker.** A badge is attached to something and informational (often a count). A tag is standalone and may be selectable or removable. A "New" marker is neither; give it its own treatment and keep it rare.
- **Tooltips hold no interactive content.** If it needs a link or button, it is a popover opened by click.

## 8. Worst-case content

Design for the shortest and longest real values, not the sample. Preview both before calling a component done.

| Case | Rule |
|---|---|
| Free text in rows and cells (names, emails, URLs) | one line; hug up to ~32ch, then end-truncate with `text-overflow: ellipsis`; full value in a tooltip and still selectable |
| Descriptions in cards | `line-clamp: 2` |
| Badges | cap at ~24ch |
| Figures over 6 digits | `Intl.NumberFormat(locale, { notation: "compact" })`, full value on hover |
| Missing value | a faint en dash, never blank or "null" |
| Counts | `Intl.PluralRules`, never "1 items" |
| Money | drop ".00" on whole amounts; locale currency formatting |
| Long IDs | ~8 characters + tooltip + copy |
| Cycling or swapping labels | one grid cell sized to the longest option, so nothing shifts |

Layout must not jump when data, a longer label or a loading state arrives. Reserve the space.

## 9. Interface copy

Words are part of the design. A generic line makes an honest layout read as templated.

**Labels and actions**

- **Buttons are verb + object and say what happens:** "Create project", "Save changes", "Copy command". Not "Submit", "OK", "Continue" when something specific occurs.
- **One name per action through the whole flow.** The "Publish" button produces "Published", not "Your post is live". Vocabulary is signposting; synonyms make users wonder if it is a different thing.
- **Confirm buttons name the action** ("Delete project"), so the user need not reread the question. The dialog body states the consequence in numbers: "This will remove access for 3 members."
- **Sentence case everywhere.** Capitals only for product names and acronyms. Title Case on long labels reads as shouting.
- **Front-load the key word.** "Export ready. Download it." beats a sentence with "export" in the middle.
- **Name things from the user's side.** "Send messages in the background", not the internal feature name. "Your balance", not "free credits" for value the user already holds.
- **Drop "please", "successfully", "simply", "just".** They add length without information.
- **Shorter on a phone:** drop qualifiers the section title already supplies and prefer a shorter word over truncation, because truncation hides meaning.

**Descriptions and helper text**

- A description earns its place by explaining the mechanism or the consequence in one sentence: "Each key is pinned to one project." If it only restates the title, delete it.
- A placeholder is not a label; it vanishes when typing starts. Use a persistent label; reserve placeholders for format examples.
- Mark the minority case: if most fields are required, write "(optional)" in faint text on the rest.

**Errors, empty and loading**

- An error says what happened and how to fix it, next to the field or control that caused it: "Email needs an @ symbol." Never "Invalid input" or "Something went wrong" alone. No apology, no blame, no mood.
- Empty states say what is missing and the next step.
- Loading labels are honest present-tense and end in a real ellipsis character: "Adding funds…". Do not claim completion before it has landed.

**Typography of copy**

- Use `…`, not three dots. No em dashes in UI copy; end the sentence or use a comma. Swapping in an en dash or spaced hyphen keeps the same generated rhythm.
- No emoji as icons or bullets. No trailing "→" on every link.
- Underline only links. Bold for emphasis; italic is not a UI hierarchy tool.

**Vocabulary precision in specs and reviews.** Say kerning (one letter pair) vs tracking (a whole run); leading (line gap) vs gap (between flex or grid children); modal (interrupting overlay) vs drawer (slides from a side edge) vs sheet (rises from the bottom); voice (constant) vs tone (shifts with the moment). The wrong word gets the wrong thing built.

## 10. Icons

- **One icon set per product, one stroke weight.** Two similar sets differ in corner radius and weight, and the difference compounds across a row of cards.
- **Icons support the label; they do not outweigh it.** 16px in a 36px button, sitting 2px tighter to the edge than the text side, with a 6 to 8px gap to the label. When in doubt go 2px smaller.
- **Target a rendered stroke near the text's stem weight, about 1.5px.** Stroke scales with the icon, so a 24px-grid icon with `stroke-width: 2` drawn at 14px renders ~1.2px and looks thin (raise it to ~2.5), while the same icon scaled to 48px looks clumsy (lower it or use the set's large variant). Do not reuse one `stroke-width` value across sizes.
- **Below ~12px, use filled glyphs.** 1px outlines disappear.
- **Snap to the pixel grid.** A 1px stroke centres on a half pixel, a 2px stroke on a whole pixel; anything else blurs on 1× screens.
- **Centre optically, not mathematically.** A play triangle in a circle needs ~1px shift toward its point. Centre an inline icon on the text's x-height, not the baseline.
- **Selected state:** follow the product's convention; with none, outlined at rest and filled when active. Never both conventions in one product.
- **One icon, one meaning.** A chevron cannot mean both "expand" and "go to next page"; a star cannot be both favourite and rating (heart for favourite). Pairs that differ only by rotation (upload/download) need a second cue.
- **Label ambiguous metaphors.** A bare icon is acceptable only for universally known actions (close, search, more); everything else gets text, and every icon-only button gets an `aria-label` naming the action.
- **Do not put an icon in front of every label.** Icons on every menu item, heading and stat are decoration and flatten the hierarchy; use them where they speed recognition.
- **Round caps and joins by default;** square caps read unfinished at UI sizes. Ship icons as a single path using `currentColor` so they theme with text.
- **Alerts:** circle-exclamation for neutral info, triangle for warnings, unless the system already maps them otherwise.
- **Favicon:** a simplified mark hinted for 16px, not the full logo.

## 11. Illustration

- **No illustration beats a generic one.** Blob-and-character scenes and abstract gradient shapes signal that nobody had the product in front of them. Prefer the real product (screenshot, live component, real data) or a typographic treatment.
- **Match the icon system:** same stroke weight, same cap style, same light direction as the UI's shadows. A 2px illustration beside 1px icons reads as two products.
- **About three colours, taken from the UI tokens.** Recolour any stock pack; six brand colours in one drawing looks undecided.
- **Scale complexity to the slot.** A tooltip or empty state gets a spot mark, not a scene. Draw for the final size; scaling up 3× coarsens strokes.
- **Consistent perspective within a scene,** and negative space designed into the drawing instead of padding added around it afterwards.

## 12. Removing the generated look

No single element marks a screen as machine-made; the accumulation of most-common choices does. Run this pass on any screen you generated before showing it.

**Step 1: subtract.** Walk every icon, line, badge, caption, container and word and ask "what breaks if this is gone?" If nothing, delete it. "Adds visual interest" and "fills the space" are not answers. Repeat once, because deletions expose each other. Typical casualties: the caption restating its heading, an icon before every label, a divider where spacing already separates, a second CTA, helper text under every input, a border on a surface that also has a shadow.

**Step 2: sweep the tells,** in this order (colour first because it is the loudest).

| Area | Tell | Do instead |
|---|---|---|
| Colour | indigo/violet/blue-purple that nobody chose | derive the palette from the product's domain, brand or content |
| Colour | gradient hero + gradient border + gradient text | at most one gradient with a job, built from the chosen palette; none in product UI |
| Colour | dark with neon glow as "premium tech" | choose the default theme from where and when the product is used |
| Colour | cream background, serif display, terracotta accent; or near-black with one acid accent | treat as defaults, not taste; use only if the brief asks |
| Type | gradient-clipped headline | solid colour with real contrast |
| Type | heavy, tight, centred default sans on everything | one deliberate type decision per project |
| Type | one italic or coloured accent word in the headline | set the whole headline with conviction |
| Type | tracked ALL-CAPS eyebrow above every heading; monospace for small labels | remove; mono only for machine strings (IDs, code, keys) |
| Layout | pill badge, centred headline, subhead, two buttons, orb behind | lead with the actual product; left-align long copy; cut the badge unless there is an announcement |
| Layout | three icon-title-blurb cards for any feature list | let content set the form: one big feature full width, six small ones a compact list, unequal features unequal space |
| Layout | bento grid sized before content existed | same rule; cells follow content |
| Layout | "01 / 02 / 03" markers on non-sequences; middle-dot meta strings; hairline-ruled broadsheet look | structure must encode something true |
| Decoration | frosted glass over a flat background | `backdrop-filter` only when something meaningful is behind the surface |
| Decoration | blurred orbs and blobs behind content | delete; if the page then feels empty, the content is too weak |
| Decoration | same large radius and same soft grey shadow on everything | radii from a scale, nested radii derived, one elevation method |
| Icons | emoji as feature icons; sparkle for anything AI | one real icon set or none; say what the feature does |
| Proof | invented user counts, stock-avatar testimonials, unearned logo walls | real numbers and names, or cut the section |
| Copy | a headline a competitor could paste unchanged ("Build faster. Ship smarter.") | say what this product does, concretely |
| Motion | fade-up on every section, hover-scale on every card | one orchestrated moment at most; nothing non-clickable reacts to hover |

If you use uppercase labels at all (short axis labels, table meta), add +0.02 to 0.06em tracking and keep them rare. Default tracking on capitals looks cramped, and capitals on every label are a tell.

**Step 3: de-slop the words.** Interface and marketing copy carries its own watermark.

| Pattern | Fix |
|---|---|
| leverage, utilize, facilitate, enhance, showcase, delve, crucial, seamless, robust, powerful, stunning | the plain word (use, help, improve, show), or the number |
| "serves as", "boasts", "offers", "features" | "is", "has" |
| "It's not just X, it's Y" | state Y; if Y cannot stand alone, Y is the problem |
| reflexive triples ("fast, reliable, and secure") | count the real items; write two if there are two |
| "from startups to enterprises" | name the actual audience |
| synonym cycling (component, element, widget for one thing) | pick the word and repeat it |
| "in order to", "it's important to note that" | "to"; delete |
| stacked hedges ("could potentially") | one hedge or none |
| passive with no actor ("queries are validated") | name the actor |
| trailing "-ing" clause (", ensuring reliability") | delete, or give it its own sentence with evidence |
| feeling-claims ("data at your fingertips") | the mechanism or the number |
| bold label + colon restating its own line | prose, or a label followed by new information |
| "Experts agree", "trusted by teams everywhere" | a named source or nothing |
| chat residue ("Great question", "Hope this helps") | delete |

Two tests for any sentence: can it be restated as a concrete fact, instruction or number, and could it appear unchanged in another product? Fail either and it goes.

## 13. Giving the screen a point of view

A screen scrubbed of tells and containing no decision is still generic, only more quietly. After subtracting, add evidence that someone chose things only this product would choose.

1. **Ground it in the subject.** Before designing, write one line each for subject, audience and the page's single job. The subject's materials, vernacular and real content are where distinct choices come from. If the brief does not say, propose and confirm.
2. **Plan before code, then challenge the plan.** Jot 4 to 6 named palette values, the typefaces and their roles, a one-sentence layout concept with alignment, and one line on what makes this page itself. Ask: would I have produced this for any similar brief? Revise any part where the answer is yes.
3. **Derive the palette from something real** (domain, an existing brand artefact, the content's own colours). A palette with a reason survives scrutiny; a tasteful arbitrary one does not.
4. **Make one distinctive type decision:** a face with character, an unusual size contrast, a deliberate pairing. One is enough.
5. **Show the actual product.** Real screenshots, real data, a working embed. Open with the most characteristic thing in the subject's world, in whatever form fits (headline, image, demo); the big-number-plus-stats hero is a default, so use it only when it is truly the best option.
6. **Let content break symmetry.** An odd number of features, one oversized item, a section that is a single sentence. Asymmetry the content earned is cheap authenticity; symmetry the content did not ask for is the giveaway.
7. **Repeat one signature.** A corner treatment, a rule weight, a motif, used consistently. One odd choice repeated reads as intent; ten borrowed ones used once read as a collage.
8. **Spend boldness in one place.** One memorable element, everything around it quiet. Before finishing, remove one more thing.
9. **Give copy a voice.** Specific over evocative, varied sentence length, a stated opinion where the product has one. Clean but voiceless text is its own tell.

Where the brief pins a direction, follow it exactly, including when it asks for one of the looks in section 12. The rule is against unchosen defaults, not against any style. In product UI (dashboards, settings, tools), point of view comes mostly from restraint, consistent recipes and exact copy, not from display type or colour; keep the expressive moves for marketing and onboarding surfaces.

## 14. Principles to reason with

Eight names for what a decision is serving. Use them to settle arguments between two reasonable options, and to explain a choice in a review. They are ordered so that each depends on the ones before it.

| Principle | The test | What it rules out |
|---|---|---|
| Purpose | Can the reason this exists be stated, and is it worth the user's time, attention and trust? | Features and elements added because they were possible |
| Agency | Is the user choosing, and can a slip be undone? | A single forced path; confirmation dialogs on reversible actions (offer undo instead, and keep confirmation for what is destructive and irreversible, or people learn to click through) |
| Responsibility | Does it act in the user's interest when they are not watching? | Permission requests before they are needed or for more than is needed; no preview or warning where harm is possible |
| Familiarity | Does it build on what people already know, and does the same-looking thing behave the same everywhere? | New patterns with no proof they are better; a close control that moves between screens |
| Flexibility | Does it hold across devices, contexts and abilities? | One layout scaled to every screen; no route for keyboard or assistive technology |
| Simplicity | Is the core purpose the most obvious thing, with the common path first and the advanced one a level deeper? | Minimalism that hides everything in one menu. Sometimes adding context simplifies (a scrubber that shows time remaining) |
| Craft | Can every spacing, timing and alignment value be defended? | Arbitrary values, jitter, layouts that break on rotation: each reads as carelessness and costs trust |
| Delight | Was the intended feeling (calm, confident, excited) decided, and do the other seven support it? | Celebration added on top of a product that has not earned it |

Four working rules that follow from them:

- **Feedback comes in four kinds: status, completion, warning, error.** For each meaningful action, check that all four have somewhere to appear: what is happening now, that it finished, that a problem is coming, and that one occurred. Most screens ship with completion and error only.
- **Every screen answers four questions.** Where am I? Where can I go? What is here? How do I get out? A screen that cannot answer the last one has trapped the user.
- **Place a control next to what it affects, arranged the way the things it changes are arranged.** If a control needs a label to explain what it acts on, the placement is wrong.
- **Name navigation by its contents.** "Progress" and "Library" tell the user what they will find; "Home" and "More" do not. A specific label is a prediction the user can check.

## 15. Review method

- **Squint test.** Blur your eyes or zoom out: is there exactly one thing that leads, and could this screen belong to any other product?
- **Zoom 4 to 8×** in light and dark. Look for 1px seams, double borders, mismatched radii, misaligned strokes, clipped or wrapped labels.
- **Every state with worst-case data:** empty, loading, error, shortest and longest values.
- **Two closing questions:** "What here would make a designer suspect a model built this?" and "Name one choice a competitor could not paste." If the second has no answer, return to section 13.
- **Report findings as one table,** `| Before | After | Why |`, one row per issue. State what changed, where, and anything that conflicts with an existing rule.
- Review with fresh eyes when you can; flaws invisible at the end of a build session are obvious later. Screenshot the result and look at the image, not the code.

## 16. Common mistakes

- [ ] More than one primary-weight button on a surface, or a primary that is not the real next step
- [ ] A destructive action styled as the primary, or sitting directly beside the confirm
- [ ] Grey filled buttons that read as disabled; hue used to rank importance
- [ ] Hierarchy made by bolding more things instead of quieting the rest
- [ ] Six equal stat tiles where one figure should lead; the same number shown twice
- [ ] Eyebrow labels, captions and descriptions that restate their heading
- [ ] Actions placed below the data they act on; pager or buttons inside a table's card
- [ ] Every block wrapped in an identical card; border plus shadow plus ring on one surface; double borders
- [ ] Dividers where spacing already separates; an icon in front of every label
- [ ] Off-ladder spacing, unequal padding in bars and cards, siblings with different heights or radii
- [ ] Inner radius equal to outer radius on nested surfaces
- [ ] Child margins instead of parent `gap`; flex children without `min-width: 0`
- [ ] Prose wider than ~75ch; one column width used for reading, data and forms alike
- [ ] Layout that jumps when data, a long label or a loading state arrives; fake data in a live UI
- [ ] "Submit", "Invalid input", "Something went wrong", "No items found"; Title Case; `...`; em dashes; placeholder as the only label
- [ ] An action whose name changes between button, dialog and confirmation
- [ ] Two icon sets, emoji as icons, one stroke-width value reused across sizes, unlabelled ambiguous icons
- [ ] Unchosen indigo, gradient text, glass over flat colour, orbs, three-card feature grid, numbered markers on non-sequences
- [ ] Invented social proof; a headline a competitor could run unchanged
- [ ] No answer to "what on this screen could only belong to this product?"
