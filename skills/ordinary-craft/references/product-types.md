# Product types

How the job changes with the kind of thing being built: web app, landing page, native mobile app, or desktop software.
Read this first, before any other reference, to name the type of the surface in front of you and set density, type, colour, motion and navigation accordingly.

## Contents

1. Identify the type
2. The dials, side by side
3. Web app / product UI
4. Landing page / marketing site
5. Native mobile app (short version)
6. Desktop software
7. Products that span several types
8. Common mistakes

---

## 1. Identify the type

Type is decided per surface, not per project. A tool's landing page is still a persuasion surface; a fashion brand's settings page is still a tool. Decide for the route or window you are touching, and decide again when you move to another.

| Signal in the request | Signal in the codebase | Type | Mode |
|---|---|---|---|
| "dashboard", "settings", "table", "admin", "editor", "inbox", anything behind a login | Auth middleware, `(app)` or `/dashboard` routes, a data-fetching layer, form and table libraries, a component kit | Web app | Operate |
| "landing page", "homepage", "pricing", "waitlist", "launch page" | `(marketing)` routes, hero and pricing components, static generation, analytics and OG tags, no auth on the route | Landing page | Persuade |
| "docs", "guide", "blog", "changelog", "help centre" | MDX or a content folder, a docs framework, a sidebar tree, a table-of-contents component | Content site | Read |
| "iOS app", "Android app", "screen", "tab bar", "sheet" | `.xcodeproj`, `Package.swift`, SwiftUI or UIKit, `build.gradle`, Compose, Expo `app.json`, `pubspec.yaml` | Native mobile | Operate, on platform terms |
| "Mac app", "Windows app", "desktop app", "menu bar app", "window" | `electron` dependency and a `BrowserWindow`, `src-tauri/`, AppKit or SwiftUI with `WindowGroup`, WinUI `.xaml` | Desktop software | Operate, on platform terms |

Hybrids and how to resolve them:

| Situation | Treat as |
|---|---|
| Marketing site and logged-in app in one repo | Two types sharing one identity. Split by route group; see section 7. |
| Docs, blog, changelog | Read mode: the frame (masthead, nav rail, section openers, the way code and tables are set) carries the brand; the reading column stays calm at 60 to 75 characters with body near 16px. Never apply landing-page expression inside the column, because it competes with the text the reader came for. |
| Docs index or blog index | Still read mode, not persuasion. The reader is finding, not being sold. |
| Onboarding, first-run, upgrade screens inside an app | Operate, with a one-off allowance for a bolder surface. The user sees it once, so a committed welcome screen costs no daily friction. |
| Checkout or signup reached from a landing page | Operate. Money and credentials need predictability more than expression; carry the brand through colour and type only. |
| Internal or admin tool | Web app at the dense end of every dial. Nobody is being persuaded. |
| Web app used mostly on phones | Web app, borrowing thumb reach and one-task-per-screen from section 5. |
| Web code in a native shell (Capacitor, a webview, Electron, Tauri) | The shell's type wins. Users judge it against other apps on that platform, not against websites. |
| Portfolio, campaign, experiential site | Persuade with the work leading from the first viewport; the motion and type latitude of section 4 at its widest. |

If you cannot tell, ask one question: "Will the same person use this screen every day, or will a stranger see it once?" That answer sets every dial below.

---

## 2. The dials, side by side

| Dial | Web app | Landing page | Native mobile | Desktop software |
|---|---|---|---|---|
| Visit pattern | Daily, long sessions, in a task | Once or rarely, 10 to 60 seconds, scrolling | Many short sessions, one-handed | All day, alongside other windows |
| Density | Medium to high; 13 to 14px body, 32 to 36px controls | Low; one idea per viewport | Low to medium; 44pt / 48dp targets | High; 13px body, 22 to 28px rows |
| Motion budget | 150 to 250ms, state changes only, no load choreography | One authored moment plus input-driven motion | Platform transitions; gestures must be interruptible | Near zero; instant for anything keyboard-driven |
| Type latitude | One workhorse sans, fixed scale, ratio 1.125 to 1.2 | A face with a point of view, fluid scale, ratio 1.25 to 1.5 | System text styles that scale with user settings | System font at system sizes |
| Colour latitude | Restrained: tinted neutrals, one accent, a full state vocabulary | Wide: colour may own whole regions | Platform semantic colours plus a brand accent | System appearance and accent respected; brand kept small |
| Navigation | Persistent: side rail or top bar, tabs, breadcrumbs, command palette | Linear scroll, a short header, one repeated action | Tab bar or bottom navigation, stacks, sheets | Menu bar, sidebar, toolbar, panes, shortcuts |
| Delight | Rare, at earned moments (first success, a milestone) | Welcome, if it serves the offer | In touch feedback and transitions | In responsiveness and keyboard fluency |
| Primary risk | Strangeness without purpose; inconsistency | Looking like every other generated page; saying nothing specific | Looking like a web page; ignoring platform idioms | Feeling like a web page in a frame |

Read the table as defaults, not laws. A brief that pins a direction overrides a dial; an unpinned dial takes the value here.

---

## 3. Web app / product UI

Dashboards, tools, settings, admin, SaaS behind a login.

### What the user is doing, and how often
Working. They arrive with a task, repeat it daily, and build muscle memory for where things are. Every surprise costs them on each of several hundred visits, which is why predictability outranks expression here.

### What success looks like
A person who uses tools of this category can operate the screen without pausing at any control. The interface recedes into the task. Test: cover the logo and ask whether it reads as a working product of its category, at least as clean as the best one, and still recognisably this product.

### Structure and navigation
- Build the shell first: navigation, the work areas and what each is for, the data read first, then the detail. Brand contributes type, palette, density and at most one signature move; it never supplies the layout or the controls, because a themed layout has to be relearned.
- Use the standard patterns: side rail or top bar, breadcrumbs for depth, tabs for peer views, a command palette (`Cmd/Ctrl+K`) once there are more than about 20 destinations or actions.
- One primary action per page or dialog. Two strong buttons cancel each other.
- Put actions above the data they act on and paging below it; a section's action sits to the right of its title. People choose what to do before reading the result and move on after.
- Exhaust inline editing, popovers and side panels before reaching for a modal. A modal is for interruption or protected focus, not a default container.
- Responsive behaviour is structural: collapse the sidebar, switch the table to a stacked or horizontally scrolling form, drop columns at breakpoints. Do not shrink type fluidly.
- Details in `components-and-interaction.md` and `layout-and-adaptation.md`.

### Density
- Body 13 or 14px with a 20px line; pick 13px for data-heavy tools and 14px for general SaaS. Alternative: 16px where the audience is occasional or non-expert, since they scan less and read more.
- One control height across buttons, inputs and selects (32 to 36px) so mixed rows align without adjustment.
- Summary pages cap lists at 5 to 6 rows with "View all"; the page answers "is everything OK?", not "show me everything".
- One large figure with a small label beats six equal stat tiles, because the eye needs a single landing point. Remove duplicated numbers.
- Prose inside the app still wraps at 65 to 75 characters; tables may run far wider.

### Typography and colour latitude
- One sans family for headings, labels, body and data. Monospace only for machine strings the user copies exactly. Display faces in labels or buttons read as costume.
- Fixed rem scale, ratio 1.125 to 1.2. There are many more text roles than on a marketing page, so large jumps become noise. Rank with ink and fill before size or weight.
- Restrained colour: neutrals tinted toward the brand hue, a second neutral layer for rails and toolbars, one accent reserved for primary action, selection and focus. Hue means status or identity, never rank.
- Restrained does not mean a grey screen with one blue button. Give the shell a committed neutral, define the full state vocabulary (hover, focus, active, selected, disabled, loading, error, warning, success, info) and let those do real work.
- Pick light or dark from where the product is used, not from the category.
- Details in `typography.md` and `color-and-surfaces.md`.

### Motion and delight budget
- 150 to 250ms for most transitions. Anything on a keyboard shortcut, drag or resize is instant, because motion during direct manipulation reads as lag.
- Motion conveys state: feedback, a reveal, a loading change. Nothing decorative, and no orchestrated page-load sequence; the user came to work, not to watch the screen assemble.
- A single short, identical route fade is acceptable if it is the same on every page and under 200ms. Consistency makes it disappear.
- Delight is saved for moments, not pages: first success, a completed setup, a milestone. Never on routine saves or errors. See `motion.md` and `delight.md`.

### States and edge cases that matter most
- Every data view needs loading, empty, error, partial and permission-denied branches. `if (!data) return null` hides three different situations behind one blank area.
- Loading keeps the layout's shape (skeleton or the empty layout with a spinner) so nothing jumps when data lands.
- First-use empty states teach: what will appear, why it matters, one action to create the first item. Cleared and no-results states stay quiet: one line and a way out (clear filters).
- Onboarding gets the user to first value; it is not a tour of features. Keep it skippable, teach at the point of use, and store "seen" flags keyed by account and version so a shared browser does not hide it from the next user.
- Worst-case data: 60-character names, 7-digit figures, zero rows, one row, 10,000 rows.
- Disable an action until it can succeed; show progress inside the same button so the eye stays where it clicked.
- Destructive triggers are quiet (neutral button, red label); the solid red sits only on the final confirm, whose label names the action.
- Overlays must escape `overflow: hidden` ancestors: use `<dialog>`, the popover API, or a portal.

### Most common mistakes
- Landing-page habits in the app: hero-sized headings, fluid type, section fade-ins, centred columns.
- Card grids as page structure, and cards inside cards.
- The same action styled differently on two screens.
- Reinvented controls: custom scrollbars, novel selects, a bespoke modal.
- Six equal stat tiles with decorative sparklines.
- Saturated colour on inactive elements.
- Hover states with no `:active` or `:focus-visible` counterpart.

### What to verify
- Complete the main task with the keyboard only.
- Flip every data view through loading, empty, error and overlong content.
- Check at 1280px and at the narrowest supported width that the structure changes rather than squeezes.
- Compare two screens side by side: same button shapes, same control heights, same icon set.
- Run the review pass in `review-and-ship.md`.

---

## 4. Landing page / marketing site

Homepage, product page, pricing, waitlist, launch page.

### What the user is doing, and how often
Deciding. A stranger arrives once, often from a shared link on a phone, scrolls for under a minute and leaves or acts. The page gets a single visit to make its case, so the design itself is part of what is being judged.

### What success looks like
Within one viewport the visitor knows what this is, why it matters to them and what to do next. An hour later they can describe one specific thing about it. If the honest answer is a mood ("clean, dark, modern"), the page has not committed to anything.

### Structure and navigation: the narrative order
1. **Hero.** State the offer in one line a competitor could not paste unchanged. Show the product doing its job (a real screenshot, a live demo, the actual mechanism) instead of an abstraction. Expose the primary action in its working form where the category has one: a search box, an email field, an add-to-cart, not a link to another page that holds it.
2. **Proof it works.** The product in use, with specific detail.
3. **How it works or what is in it.** Let the content choose the form: one important feature gets a full-width treatment, six minor ones a compact list, unequal features unequal space.
4. **Proof others trust it.** Real names, real numbers, real logos, or omit the section. An absent testimonial block is a stronger signal than an invented one. Label demonstration data as synthetic; never invent claims.
5. **Pricing.** Tiers are the one legitimate equal-card grid, and even there the recommended tier should look recommended. Prices on the page must match prices in checkout.
6. **Objections.** A short FAQ that answers real hesitations.
7. **Close.** Repeat the primary action with a real ending, not a fade into the footer.

Navigation is a short header (logo, 3 to 5 links, one action) and the scroll itself. Repeat one primary action; a second competing action halves the first.

- The primary action reflects who is looking: logged-out visitors see "Get started", logged-in users "Go to dashboard". Resolve this on the client so the page can stay statically rendered.
- Header submenus live in the DOM and open on click and focus as well as hover, so crawlers, keyboards and touch can reach them.

### Density
Low. One idea per viewport, body 16 to 20px, measure 60 to 75 characters. Vary the pace: a dense passage earns a quiet one. Keep one spacing rhythm throughout, with more space above a heading than below it.

### Typography and colour latitude
- This is where a typeface with a point of view belongs. One distinctive type decision is enough; a display face plus a clearly different text face, or one family used with unusual contrast.
- Fluid scale with `clamp()`, ratio 1.25 to 1.5, display capped near 6rem, tracking no tighter than -0.04em, headings with `text-wrap: balance`.
- Colour may commit at page scale: a field that owns a whole region, not accents scattered on a neutral ground. Derive the palette from the product's domain, brand artefacts or content.
- Centring is acceptable for short display lines; left-align anything over two lines so the eye has an edge to return to.
- Details in `typography.md` and `color-and-surfaces.md`.

### Motion and delight budget: where expression belongs
- Spend boldness in one place. One authored moment (a hero sequence, one interactive demonstration, one scroll-linked piece) lands harder than effects scattered down the page.
- Motion maps to user input. Scroll-linked motion tracks scroll 1:1; hover and press respond to the pointer. Motion that plays at the visitor without being asked (every section fading up, auto-advancing carousels, scroll hijacking) reads as performance.
- Content is visible by default. An entrance starts from the visible end state, so a visitor without JavaScript, with reduced motion, printing, or scrolling fast still sees everything.
- Play a hero intro once per session. Read the flag before first paint, not in an effect, or returning visitors see it start and snap:

```html
<script>
  try {
    sessionStorage.getItem("intro") ?
      document.documentElement.setAttribute("data-intro-seen", "") :
      sessionStorage.setItem("intro", "1");
  } catch (e) {}
</script>
<style>
  html:not([data-intro-seen]) .hero { animation: hero-in 300ms cubic-bezier(0.16, 1, 0.3, 1) both; }
</style>
```

- Cards that are not clickable do not react to hover.
- Details in `motion.md` and `delight.md`.

### Avoiding the generic generated look
Each default is defensible alone; together they are a watermark. `foundations.md` owns the full removal pass. For this type, check three families:

- **The original defaults:** indigo-to-purple gradient, gradient headline text, frosted cards over a flat background, blurred orbs behind the hero, emoji or sparkle icons, pill badge above a centred headline with two buttons, three icon-title-text cards, a bento grid sized before its content existed.
- **The "tasteful" replacement defaults:** cream ground with a high-contrast serif and one italic or coloured accent word; near-black with one neon accent and glows; newspaper hairlines with tracked uppercase mono labels; numbered `01 / 02 / 03` section markers on content that is not a sequence; an eyebrow label over every heading; arrows appended to every link.
- **Empty copy and proof:** headlines any competitor could run, "Trusted by 10,000+" with nothing behind it, stock-avatar testimonials.

Then put a point of view back, because a page scrubbed of tells with no opinionated choice is still generic:

- Subtract first. For each element ask what breaks if it is gone; delete what answers "nothing". Run it twice, since deletions expose each other.
- Show the actual product.
- Let content break symmetry: an odd count, one oversized item, a section that is one sentence.
- Repeat one signature (a corner treatment, a rule weight, a motif) consistently, instead of ten borrowed effects once each.
- Final question: name one choice on the page a competitor could not copy. If nothing answers, it is not finished.

### Performance and SEO basics
- Every public route has its own `<title>` and description; dynamic routes generate theirs. Set an absolute base URL for metadata, or relative image paths resolve to localhost in production.
- Open Graph image at 1200x630 with `twitter:card` set to `summary_large_image`. Launch traffic is mostly pasted links.
- `robots.txt` and a sitemap that list real pages only. A leftover `Disallow: /` or site-wide `noindex` from staging de-indexes everything.
- A favicon and `apple-touch-icon` that belong to the product; check the icon on a dark tab bar.
- The hero is the largest contentful paint. Preload its font and image, give the image dimensions, and use `min-height: 100svh` (not `100vh` or `100dvh`, which jump as mobile browser chrome moves).
- Headline and body copy are in the served HTML; statically generate content routes.
- Third-party scripts load `async` or deferred, once, from the root layout. A consent banner must not push content down or cover the mobile action.
- Blogs and changelogs expose RSS and mark dates with `<time datetime>`; docs code blocks get a copy button that confirms.

### States and edge cases that matter most
- 375px width: a long word at display size overflows the viewport.
- The conversion path end to end: landing, action, signup or checkout, first screen. Every link resolves, the plan named on the button is the plan opened, no test-mode payment links, forms post somewhere.
- Form states on the one form that matters: submitting, success, already subscribed, invalid, failed.
- Returning and logged-in visitors.
- Slow connections: what shows before fonts and images arrive.

### Most common mistakes
- A hero that could belong to any product.
- A layout chosen before the content.
- Fabricated proof.
- Scroll-triggered fades on every section, including content already on screen at load.
- A decorative link standing in for the real action.
- Product-UI timidity: a neutral template with the brand reduced to an accent colour.
- No link preview, or the framework's default title and favicon.

### What to verify
- Private window, phone, cellular: is what, why and the action clear in five seconds?
- Paste the production URL into two chat apps and look at the preview.
- View source: headline and body are in the HTML.
- Mobile Lighthouse on the production build; read LCP and CLS.
- Click the primary action and finish the whole flow.
- Reduced motion on, JavaScript off: nothing is stuck at `opacity: 0`.
- Report device and live-payment checks as "to run", never as verified, unless you ran them.

---

## 5. Native mobile app (short version)

iOS and Android. Read `native-mobile.md` for everything beyond this page.

- **Who and how often:** many short sessions, often one-handed, interrupted. Each screen must make sense on re-entry.
- **Success:** it feels like it belongs on the phone. A user fluent in the platform can navigate without learning anything.
- **Follow platform conventions for structure and controls; express the brand through colour, type accent and motion character.** Navigation, back behaviour, pickers, switches, sheets and system gestures are learned at the OS level, so replacing them makes users relearn the phone. Translate between platforms, never transplant: iOS tab bar and edge-swipe back versus Android navigation bar and predictive back; action sheet versus bottom sheet.
- **Break convention only** for the one interaction that is the product (a camera, a canvas, a player), and keep system gestures working around it.
- **Thumb reach:** primary actions in the bottom third; destructive or rare actions at the top. Targets at least 44pt on iOS, 48dp on Android.
- **One task per screen.** Push detail onto a new screen or sheet instead of fitting it beside the list.
- **Type:** use the platform's text styles so the user's size setting applies. Text fields at 16px or larger in web views, or iOS zooms the page on focus.
- **Layout:** drive structure from size classes, not device models; respect safe areas and the keyboard. A tablet gets a restructured layout (sidebar, split view), never a stretched phone.
- **Motion:** platform transitions by default; gesture-driven motion must be interruptible and follow the finger.
- **Porting from web:** reconform, do not reflow. Replace web navigation, HTML-shaped controls and hover affordances with platform equivalents.
- **Primary risk:** a web page in an app icon.
- **Verify:** on a real device, one-handed, at the largest text size, in both orientations if supported.

---

## 6. Desktop software

Electron, Tauri, native macOS (AppKit, SwiftUI) and Windows (WinUI) apps.

### What the user is doing, and how often
Working for hours with the app open beside others, with a keyboard and a precise pointer, on their own files. They resize it, tile it, leave it running for days, and expect it to behave like everything else on the machine.

### What success looks like
Nobody can tell what it was built with. It launches into the last state, responds within a frame, honours every system shortcut and survives being offline.

### Structure and navigation
- **Windows, not pages.** Decide the window model first: single main window, document windows (one per file), or a main window plus utility panels. Settings is its own window on macOS (`Cmd+,`), not a route.
- **Persist window size, position, pane widths and sidebar state** across launches, and restore open documents. Reopening to a default layout throws away the user's arrangement.
- **Set a minimum window size** at which the layout still works (often about 720x480), and make everything above it fluid. There are no breakpoints here, only continuous resize.
- **Panes:** sidebar, content, inspector. Each is resizable by dragging a divider with a 1px visible line and a hit area of at least 8px, cursor `col-resize`. Give each pane a min and max width; collapse it past the minimum instead of crushing its content; double-click the divider to reset. Resize is instant, never animated.
- **The menu bar is the complete index of commands.** Every action in the app appears in a menu with its shortcut shown. Keep the standard menus and items (File, Edit, View, Window, Help; on macOS the app menu with About, Settings, Quit). An Edit menu with real Undo, Cut, Copy, Paste and Select All roles is required in Electron and Tauri, or those shortcuts stop working in text fields on macOS.
- **Keyboard shortcuts are first-class.** Honour platform standards (`Cmd` on macOS, `Ctrl` on Windows): new, open, save, close window, find, undo and redo, settings, zoom. Never override a system shortcut. Show shortcuts in menus and tooltips. Arrow keys move selection in lists and trees, `Enter` or `Space` activates, `Esc` cancels, type-ahead jumps to a match.
- **Context menus** on right-click and `Ctrl`-click for every selectable object, listing the actions for the current selection, using the native menu API so they look and behave like the system's. They duplicate menu-bar commands; they are never the only route to one.
- **Toolbar:** a small set of frequent actions as icon buttons with tooltips, not a navigation bar.
- Disable the web context menu, link-drag ghosts and `Cmd+R` reload in production builds.

### Density
High. Body 13px on macOS and 14px on Windows, list rows 22 to 28px, sidebar rows 24 to 32px, toolbar controls 24 to 28px. A precise pointer needs no 44px targets, and desktop users keep many items in view at once. Size the hit area, not the padding, when something is hard to click.

### Typography and colour latitude
- Use the system font (`font-family: system-ui`) at system sizes. A brand typeface in chrome is the fastest way to read as a website; reserve it for content or a single title if at all.
- Follow system appearance (light, dark, increased contrast) and switch live when it changes. Respect the user's accent colour for selection and focus where the platform exposes it (CSS `AccentColor`, or the shell's API).
- Brand colour is small: the app icon, one accent, perhaps the empty state. The chrome uses platform-like neutrals and, on macOS, a translucent sidebar if the shell supports it.
- Dim the window when it loses focus: selection goes from accent to grey, title-bar controls fade. Toggle a class on window `blur` and `focus`; an always-vivid background window is an immediate tell.

### Motion and delight budget
Close to zero. Selection, focus, pane resize, tab switches and anything keyboard-driven are instant. Allow short transitions (100 to 200ms) for sheets, popovers and sidebar collapse. Delight comes from speed, from state being remembered and from details such as a proxy icon or a well-placed shortcut.

### Platform conventions
- **Title bar, macOS:** traffic lights top-left. With a custom or unified title bar, keep them at the system position and leave about 80px clear to their right before any content. Electron: `titleBarStyle: "hiddenInset"` and `trafficLightPosition`; Tauri: `titleBarStyle: "Overlay"`.
- **Title bar, Windows:** minimise, maximise and close at top-right, each about 46x32px, close turning red on hover. Use the shell's overlay (`titleBarOverlay` in Electron) so snap layouts on the maximise button keep working; hand-drawn caption buttons lose them.
- **Drag region:** the title bar and empty toolbar space drag the window (`-webkit-app-region: drag`, or `data-tauri-drag-region`). Mark every interactive control inside it `no-drag`, or it cannot be clicked. Double-clicking the title bar zooms or maximises.
- **Cursor:** the default arrow on buttons, tabs and list rows. `cursor: pointer` is for hyperlinks; a hand over every control is a web habit.
- **Text selection:** off for chrome (`user-select: none` on labels, buttons, sidebars), on for content and anything the user might copy.
- **Scrolling:** native scrollbars, overlay style where the system uses it. Stop the whole window from rubber-banding with `overscroll-behavior: none` on the root, and scroll individual panes instead.
- **Focus:** one focused pane at a time; `Tab` moves between controls and panes; the focus ring follows the platform style and shows for keyboard focus. Selection in an unfocused pane turns grey.
- **Hover:** quieter than on the web. macOS buttons barely react to hover; list rows do not highlight on hover, only on selection. Windows uses a subtle hover fill.
- **Dialogs:** native file open and save panels, always. Button order follows the platform: confirm on the right on macOS, on the left of Cancel on Windows.
- **Platform differences are settings, not forks.** Detect the OS and switch shortcut labels, title-bar layout, button order and font size.

### Drag and drop, multi-select
- Accept files dropped onto the window and onto specific targets; highlight the valid target while dragging and ignore the rest. Prevent the default of navigating the webview to a dropped file.
- Support dragging items out (to the desktop, to another app) where the object has a file representation.
- Reorder lists by drag with an insertion line, not by swapping.
- Multi-select everywhere there is a list: click selects one, `Cmd/Ctrl`-click toggles, `Shift`-click and `Shift`-arrow extend a range, `Cmd/Ctrl+A` selects all, a drag on empty space draws a marquee in grid views. Actions, context menus and drags apply to the whole selection, and the count is shown.

### States and edge cases that matter most
- **Offline is the normal case, not an error.** The app opens, shows local data and works. Network-dependent features degrade in place with a quiet status, and queued changes sync later with a visible indicator.
- **Unsaved changes:** show the edited state where the platform does (a dot in the macOS close button, a marker in the title), autosave where possible, and confirm on close only when work would be lost.
- **Local files:** missing or moved file, no permission, file changed on disk by another app, read-only volume, very large file, unsupported format, disk full on save. Each needs a specific message and a way forward (locate, reload, save a copy).
- **Sync conflicts:** keep both versions and let the user choose; never overwrite silently.
- **First launch:** an empty window with a clear way to create or open, plus recent files afterwards.
- **Long operations:** progress with cancel, and the window stays responsive.
- **Updates:** offered without interrupting work; applied on restart.
- **Multiple windows and displays:** state is per window; a window restored onto a disconnected display moves back on screen.
- **System text size and display scaling** at 100%, 150% and 200%.

### Most common mistakes
- A web layout in a frame: centred max-width column, big page headings, generous padding, pointer cursors, hover lifts, route transitions.
- A hamburger menu instead of a menu bar.
- Commands reachable only by mouse.
- Custom title-bar buttons in the wrong place or wrong style for the OS.
- An undraggable window, or a drag region swallowing clicks on toolbar controls.
- Selectable button labels and a browser context menu with "Inspect" or "Reload".
- Spinners where a local read should be instant.
- A "No connection" full-screen error for an app with local data.
- Window size and pane widths forgotten on relaunch.
- The same layout and shortcut labels on macOS and Windows.

### What to verify
- Unplug the mouse: reach every command by keyboard.
- Open every menu: all commands present, shortcuts shown, items disabled when they do not apply.
- Resize from minimum to full screen; drag every divider to both extremes.
- Switch to another app: the window visibly goes inactive.
- Turn the network off, relaunch, and work.
- Quit with unsaved changes; relaunch and confirm the layout and documents return.
- Drop a file on the window; right-click every kind of object; select a range and act on it.
- Run it on each target OS, in light and dark, at two display scales.

---

## 7. Products that span several types

Most products are at least two: a marketing site and an app, often with docs and a mobile or desktop client. Keep one identity and change register per surface.

**What stays constant (identity):**
- The logo and its treatment.
- The brand hue. On the marketing site it may own whole regions; in the app it is the single accent.
- The neutral family: the same tinted greys, so a move between surfaces never shifts temperature.
- One typeface that appears everywhere, even if only as the app's UI face and the site's text face.
- Radius character and icon set.
- Product vocabulary: the feature named "Projects" in the hero is "Projects" in the sidebar.
- One signature detail, repeated.

**What changes (register):**

| Token | Marketing | App | Docs |
|---|---|---|---|
| Type scale | Fluid, ratio 1.25 to 1.5, display face allowed | Fixed, ratio 1.125 to 1.2, one sans | Fixed, reading sizes, 60 to 75ch |
| Base size | 16 to 20px | 13 to 14px | 16px |
| Colour | Brand hue at page scale | Brand hue as accent only | Brand in the frame, calm column |
| Spacing | Large section rhythm | Tight, 4 and 8px steps | Generous line height, modest margins |
| Motion | One authored moment | State changes, 150 to 250ms | Almost none |
| Layout | Composed per section | Shell plus work areas | Nav tree, column, contents |

**How to build it:**
- Share primitive tokens (colour ramps, font families, radius, shadows) and define separate semantic sets per register. A scoped override is enough:

```css
:root { --text-base: 0.875rem; --space-section: 2rem; --scale: 1.2; }
[data-surface="marketing"] { --text-base: 1.125rem; --space-section: clamp(4rem, 10vw, 8rem); --scale: 1.333; }
[data-surface="docs"] { --text-base: 1rem; --measure: 68ch; }
```

- Do not share page-level components across registers. A marketing button and an app button may share colour and radius yet differ in size, weight and motion; forcing one component to serve both makes the app loud or the site timid.
- Make the handoff continuous: signup and login pages sit between the two and should already use the app's density with the site's warmth. The first app screen after signup must not look like a different company.
- Product screenshots on the marketing site are the real app. If the real app would embarrass the site, fix the app, not the screenshot.
- Native and desktop clients take the platform's structure and controls and receive the brand through colour, icon, type accent and motion character only.
- Check by placing one screenshot from each surface side by side: they should read as one company at four volumes.

---

## 8. Common mistakes

Use as a review pass after identifying the type.

- [ ] The type was never named, so the surface mixes registers (a hero inside a dashboard, a data table on a landing page).
- [ ] Type was decided per project instead of per surface; the pricing page inherited app density or the settings page inherited marketing scale.
- [ ] Docs or blog treated as persuasion: expression has reached the reading column.
- [ ] Web app: fluid `clamp()` headings, section fade-ins or a page-load sequence.
- [ ] Web app: more than one primary action on a screen, or a modal used where inline would do.
- [ ] Web app: loading, empty, error or permission states missing from a data view.
- [ ] Web app: colour ranks importance instead of carrying status.
- [ ] Landing page: the headline could be pasted onto a competitor's site unchanged.
- [ ] Landing page: no real product shown above the fold; the action is a link to where the action lives.
- [ ] Landing page: invented testimonials, logos or usage numbers.
- [ ] Landing page: content hidden at `opacity: 0` until a scroll observer fires.
- [ ] Landing page: it landed in one of the default looks (indigo gradient kit, cream and serif, dark and neon, hairline editorial) without the brief asking for it.
- [ ] Landing page: missing title, description, OG image, favicon, or a staging `noindex` left on.
- [ ] Landing page: checkout price or plan differs from the page.
- [ ] Native mobile: web navigation and HTML-shaped controls inside an app; primary action out of thumb reach.
- [ ] Desktop: pointer cursors, selectable chrome, hover lifts, a centred max-width column.
- [ ] Desktop: commands missing from the menu bar or lacking shortcuts; no context menus; single-select only.
- [ ] Desktop: window and pane state not restored; no inactive-window appearance.
- [ ] Desktop: a blocking offline error in an app that holds local data; no handling for moved, locked or externally changed files.
- [ ] Multi-surface product: one component set forced across marketing and app, or two surfaces that look like different companies.
