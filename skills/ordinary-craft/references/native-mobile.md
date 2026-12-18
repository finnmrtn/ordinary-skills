# Native mobile apps

Covers designing and building interfaces with native toolkits: SwiftUI on iOS, Jetpack Compose on Android, and React Native with Expo, Reanimated and Gesture Handler. It sets out what the platform owns, what the brand may change, how motion and gestures are built, and how to audit and verify on real hardware.
Read it before building, porting or reviewing any screen that ships inside an app binary. For a web app that should feel installed on a phone, read `components-and-interaction.md` instead.

## Contents

1. [What changes versus the web](#1-what-changes-versus-the-web)
2. [Navigation models](#2-navigation-models)
3. [iOS specifics](#3-ios-specifics)
4. [Android specifics](#4-android-specifics)
5. [Identical versus different across platforms](#5-identical-versus-different-across-platforms)
6. [Adapting a design to another context](#6-adapting-a-design-to-another-context)
7. [Native motion](#7-native-motion)
8. [Gestures: build order and the two helpers](#8-gestures-build-order-and-the-two-helpers)
9. [Press, haptics and reduced motion](#9-press-haptics-and-reduced-motion)
10. [Performance on real devices](#10-performance-on-real-devices)
11. [Accessibility](#11-accessibility)
12. [Audit checklist](#12-audit-checklist)
13. [Verifying](#13-verifying)
14. [Common mistakes](#14-common-mistakes)

---

## 1. What changes versus the web

On the web you own the whole surface. In an app the operating system owns structure, navigation and input, and people bring years of muscle memory from every other app on the device. The acceptance test for each platform: would a fluent user of that phone trust this screen, or pause at controls that look ported from a website?

- **Use the system component first.** The platform's tab bar, navigation stack, sheet, switch, picker, menu, alert and list already handle insets, text scaling, screen readers, right-to-left, dark appearance and the back gesture. A custom replacement has to re-earn every one of those, and usually misses two.
- **Convention beats invention for structure; the brand lives in the open layer.** Tint or colour roles, a display typeface, illustration, content, copy and motion personality are yours. Navigation shape, control behaviour and system gestures are not.
- **There is no hover.** Every affordance the web puts in hover moves to press, to a visible position, or goes away. Tooltips become labels or tap targets; a reason a control is disabled is written under it.
- **The finger is on the element.** Gestures are the main input, so tracking 1:1, carrying velocity and being interruptible are the baseline, not polish.
- **Layout units are density-independent** (pt on iOS, dp on Android, unitless in React Native), and text size belongs to the user. Never design to a pixel grid or a fixed text size.
- **Depart from a convention only for a reason the user would thank you for**, and only after testing it on a device. "It matches the website" is not that reason.

| Need | SwiftUI | Compose | React Native / Expo |
|---|---|---|---|
| Top-level sections | `TabView` | `NavigationBar` (rail or drawer on wide windows) | `NativeTabs` (Expo Router), not a JS tab bar |
| Hierarchy | `NavigationStack` | Navigation Compose `NavHost` | Expo Router `Stack` (native stack) |
| Focused sub-task | `.sheet` with detents | `ModalBottomSheet` | `presentation: 'formSheet'` or `'modal'` |
| Settings-shaped content | `List` / `Form` (inset grouped) | `ListItem` rows in a `LazyColumn` | platform-styled rows |
| Choice from few | `Picker(.segmented)`, `Menu` | segmented buttons, chips, `DropdownMenu` | platform control per OS |
| Transient feedback | inline state, system banner | `Snackbar` | toast or snackbar placed above the safe area |
| Interrupting decision | `.alert`, `.confirmationDialog` | `AlertDialog` | `Alert.alert` |

## 2. Navigation models

Three structures cover nearly every app. Pick by the relationship between screens, and never mix metaphors (a tab bar that pushes, a drawer plus a tab bar for the same destinations).

| Relationship | Structure | Rules |
|---|---|---|
| Peers the user switches between | Tab bar (iOS, 2 to 5) or navigation bar (Android, 3 to 5) | Destinations only, never actions. Each tab keeps its own stack and scroll position. Switching does not slide: tabs are peers, and a slide implies depth and taxes a move made dozens of times a session. |
| Parent to child | Stack push | Platform transition, unmodified. Back returns to exactly the prior state. |
| Self-contained task or short interruption | Sheet or modal | Clear Cancel and Done (iOS) or close and confirm (Android). Dismisses the way it arrived. |

**Back behaviour differs and both must work.**

| | iOS | Android |
|---|---|---|
| Gesture | Swipe from the left edge, interactive and cancellable | System back from either edge or the button, with a predictive preview |
| Visible control | Back chevron with the parent's title, top left | Up arrow in the top app bar; the system gesture is the primary path |
| Modal | Swipe down, or Cancel | Back dismisses it |
| Root of a tab | Nothing happens | Back leaves the app (or returns to the start destination first) |

- **Never disable, overlay or reimplement the back gesture.** A full-width horizontal pan, a carousel at the screen edge, or a custom header that replaces the system back button will swallow it. In SwiftUI, `.navigationBarBackButtonHidden(true)` also removes the edge swipe; restyle through `.toolbar` instead of hiding.
- **Guard dismissal only against data loss.** Block swipe-to-dismiss while there are unsaved edits and offer a discard confirmation; otherwise let it go.

```swift
.sheet(isPresented: $showFilters) {
  FilterView()
    .presentationDetents([.medium, .large])
    .presentationDragIndicator(.visible)
    .interactiveDismissDisabled(hasUnsavedChanges)
}
```

```kotlin
// Intercept back only while there is something to protect; otherwise the system handles it.
BackHandler(enabled = hasUnsavedChanges) { showDiscardDialog = true }
```

```jsx
<Stack>
  <Stack.Screen name="compose" options={{ presentation: 'modal' }} />
  <Stack.Screen name="filter" options={{
    presentation: 'formSheet',
    sheetAllowedDetents: [0.5, 1],
    sheetGrabberVisible: true,
  }} />
</Stack>
```

`formSheet` is the real system sheet on both platforms but not identical: Android honours at most three detents, shows no grabber, and cannot host a native header or nested stack inside the sheet. Keep the sheet to one screen, and never rely on the grabber as the only sign it drags.

## 3. iOS specifics

**Safe areas.** Lay out inside the safe area; let backgrounds and scroll content run under it. Nothing tappable sits under the Dynamic Island, the home indicator or the rounded corners. Attach bottom bars with `.safeAreaInset(edge: .bottom)` so scroll content is inset by the bar's real height instead of a guessed padding.

**Dynamic Type.** Use text styles (`.largeTitle` to `.caption2`), never fixed point sizes: Body is 17pt at the default setting and the floor is 11pt. A custom face must scale with a style, and any size that sits next to text (icon, avatar, row height) scales with it.

```swift
Text(title).font(.custom("BrandSans", size: 17, relativeTo: .body))
@ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 20
```

At accessibility sizes, switch horizontal rows to vertical (`ViewThatFits`, or branch on `dynamicTypeSize.isAccessibilitySize`) instead of truncating. The system typeface carries body, labels and controls; a brand face belongs in display moments, because San Francisco already ships optical sizes and tracking tables tuned for small text.

**SF Symbols.** Use them for iconography: they align to the text baseline, follow the font's weight and scale with Dynamic Type. Size them with `.font` or `.imageScale`, not `.frame`. Do not mix in a web icon set; if a custom glyph is unavoidable, export it as a custom symbol so it inherits the same behaviour.

**Titles and bars.** Large titles on top-level screens, collapsing to inline on scroll; deep detail screens stay inline (`.navigationBarTitleDisplayMode(.inline)`). Let the system collapse it rather than driving a header from scroll offset.

**Sheets and detents.** A sheet for a focused, dismissible sub-task; a full-screen cover only for immersion (camera, media, a multi-step flow that must finish). Offer `.medium` when the user benefits from seeing the screen behind.

**Colour and materials.** Use semantic colours (`Color.primary`, `.secondary`, `Color(.systemBackground)`, `Color(.separator)`) and one tint for interactive elements. They resolve for dark appearance and Increase Contrast; raw hex does neither. Use system materials (`.background(.regularMaterial)`) behind floating chrome instead of a hand-rolled blur, since materials also respond to Reduce Transparency. Never stack one light translucent layer on another: legibility collapses. Dark appearance is a first-class design, checked on every screen, not an inversion.

**Touch targets.** 44 by 44pt minimum, with space between neighbours. Extend the hit area, not the visual: `.frame(minWidth: 44, minHeight: 44).contentShape(.rect)`.

**Lists.** Grouped inset lists for settings-shaped content, with swipe actions and context menus from the system (`.swipeActions`, `.contextMenu`), not bespoke card stacks.

## 4. Android specifics

**Material 3 is the rulebook.** Brand goes in through its theme: colour roles, the type scale, shape and motion. Do not port iOS controls (Cupertino switches, action sheets, a chevron back button) or invent equivalents.

**Edge-to-edge and insets.** Draw behind the status and navigation bars, then pad content by the insets. Edge-to-edge is enforced on current Android versions, so opting out is no longer the easy path.

```kotlin
enableEdgeToEdge()   // Activity.onCreate, before setContent
Scaffold(topBar = { TopAppBar(title = { Text("Inbox") }) }) { innerPadding ->
  LazyColumn(contentPadding = innerPadding) { /* rows scroll under the bars */ }
}
```

Pass `innerPadding` as `contentPadding`, not as `Modifier.padding`, so the list scrolls under translucent bars but rests clear of them. Outside a `Scaffold` use `Modifier.windowInsetsPadding(WindowInsets.safeDrawing)`; for anything that must stay above the keyboard add `Modifier.imePadding()`. Account for display cutouts in landscape.

**System bars.** Keep them transparent with correctly contrasting icons; gesture navigation shows a thin handle, three-button navigation a taller scrim, so never hard-code a bottom offset.

**Predictive back.** The system previews the destination while the user is still swiping. Let the navigation library handle it; add `BackHandler` only with `enabled` tied to real state, because an always-on handler removes the preview and traps the user. For a custom surface that should track the swipe, use `PredictiveBackHandler` and drive progress from its flow.

**Navigation by window size.** Navigation bar on compact width; rail or drawer on medium and expanded. Drive this from window size classes, never from device model, because a tablet in split screen can be phone-width.

**Dynamic colour.** On Android 12 and later, derive the scheme from the wallpaper where it suits the product, with a static branded scheme as fallback. A brand that depends on one exact colour may opt out; the fallback is required either way.

```kotlin
val scheme = when {
  Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
    if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
  dark -> BrandDarkScheme
  else -> BrandLightScheme
}
MaterialTheme(colorScheme = scheme, typography = BrandTypography) { content() }
```

Reference roles (`colorScheme.primary`, `onSurfaceVariant`, `surfaceContainerHigh`), never hex, and pair each container with its `on` role so contrast survives a wallpaper change. Express elevation with tonal surface levels, plus shadow where the component spec has one, rather than arbitrary drop shadows.

**Type scale.** Map every text to a role (display, headline, title, body, label, each in large, medium, small) and set sizes in `sp` so they follow the system font scale. Body large is 16sp, label large 14sp. Theme a brand face in through `Typography`, not per screen.

**Touch targets.** 48 by 48dp minimum, at least 8dp apart. Material components enforce this already; for a custom control use `Modifier.minimumInteractiveComponentSize()`.

**Components.** One floating action button for one primary action per screen, never stacked. Snackbars for transient feedback (with an action when undo is possible); dialogs only for decisions that must interrupt. Icons from Material Symbols, one style throughout.

## 5. Identical versus different across platforms

Keep the product the same and the idiom native. A cross-platform codebase that renders Material everywhere still owes iOS its guarantees on that hardware (safe areas, edge-swipe back, Reduce Motion), and the reverse holds on Android.

| Keep identical | Must differ |
|---|---|
| Information architecture: the same sections and depth | Navigation chrome: tab bar versus navigation bar, rail or drawer |
| Feature set, content, copy, terminology | Back: edge swipe and chevron versus system back with preview |
| Brand colour intent, illustration, display typeface | Body typeface and scaling: SF with Dynamic Type versus Roboto in sp |
| Spacing rhythm and hierarchy | Icons: SF Symbols versus Material Symbols |
| Motion personality (how lively, how quick) | Controls: switches, pickers, menus, dialogs in each platform's shape |
| Touch feedback timing | Press feedback: highlight or scale versus ripple |
| Accessibility coverage | Transitions: push and sheet versus container transform, shared axis, fade through |
| | Elevation: materials and blur versus tonal surfaces |
| | Action placement: trailing bar button versus FAB or app bar action |

In React Native, branch on platform at the component boundary rather than averaging the two into something native to neither: `Platform.select`, `.ios.tsx` and `.android.tsx` files, `PlatformColor('label')` for system colours, `expo-symbols` on iOS with a vector fallback on Android.

**The custom-design exception.** A product with a strongly owned visual language may share custom controls across platforms. Then drop the ripple and use the same press scale on both, since one platform's signature effect on a non-Material control looks inconsistent. Navigation, back, insets, text scaling and screen-reader semantics still follow each platform.

## 6. Adapting a design to another context

Adaptation is rethinking for the target, not scaling. List what the source assumed (phone only, portrait only, one platform's idioms, a mouse), then what breaks. For responsive web technique see `layout-and-adaptation.md`.

**Web to native: reconform, do not reflow.**

| Web | Native |
|---|---|
| Top nav, hamburger, footer links | Tab bar or navigation bar; settings in a stack |
| Hover states and tooltips | Press states; labels or tap-to-reveal |
| Modal dialog centred on screen | Sheet (task) or alert (decision) |
| `<select>`, custom dropdown | Menu, picker, or a sheet of rows |
| Pagination | Continuous list with pull to refresh |
| px type scale | Text styles or sp roles |
| Hex palette | Semantic colours or colour roles, both appearances |
| Links that open new pages | Pushes inside the stack; external links in an in-app browser |
| Custom scrollbars, sticky headers by offset | System scroll behaviour, large-title collapse |

**iOS to Android or back: translate idioms, never transplant them.**

| iOS | Android |
|---|---|
| Tab bar | Navigation bar, rail or drawer |
| Edge-swipe back, chevron | Predictive back, up arrow |
| Segmented control, wheel or menu pickers | Segmented buttons, chips, Material pickers |
| Action sheet | Bottom sheet or dialog |
| Trailing "Add" bar button | FAB |
| SF Symbols, Dynamic Type | Material Symbols, sp |
| Semantic colours, materials | Colour roles, tonal elevation |
| Push, sheet rise | Container transform, shared axis, fade through |

**Phone to tablet, foldable or landscape.**

- Restructure, do not stretch: list and detail side by side (`NavigationSplitView`, a list-detail scaffold), multi-column grids, popovers where the phone used sheets.
- Drive structure from size classes (iOS) or window size classes (Android). Multitasking can hand a tablet a phone-width window, and size-class layout handles both without device checks.
- Landscape restructures; it never clips or letterboxes. Lock orientation only when the task demands it, never to dodge a layout bug.
- On foldables, test folded, unfolded and half-open, and keep controls off the hinge.
- Do not hide core functionality on the smaller form. If it matters, make it work there.

## 7. Native motion

For building a specific iOS transition in SwiftUI, the `ordinary-mobile-interaction` skill holds seven patterns with measured spring values and compile-checked examples. Use it when installed; this section covers the principles and the cross-platform APIs.

`motion.md` decides whether something animates, the curve, the duration and how it behaves when interrupted. This section is how to build those decisions natively.

**Pick the cheapest tool that fits.**

| Need | SwiftUI | Compose | Reanimated / Expo |
|---|---|---|---|
| Two-state change | `.animation(_, value:)` or `withAnimation` | `animate*AsState` | CSS-style `transitionProperty` in the style |
| Mount and unmount | `.transition` | `AnimatedVisibility`, `AnimatedContent` | `entering` / `exiting` |
| List reflow | `List` or `ForEach` with stable ids inside `withAnimation` | `Modifier.animateItem()` | `itemLayoutAnimation` |
| Finger-driven | gesture plus state, spring on release | `Animatable` in a draggable, or `AnchoredDraggable` | shared value plus `Gesture` plus `useAnimatedStyle` |
| Screen to screen | `NavigationStack`, `.navigationTransition(.zoom(...))` | navigation transitions, shared elements | native stack `animation` option |
| Number or icon change | `.contentTransition(.numericText())`, `.symbolEffect` | `AnimatedContent` | layout animation or transition |

Never rebuild a screen transition by hand: the native one keeps the interactive back gesture and matches every other app. Leave its duration alone. Everything you own stays under about 300ms.

**Springs are the default** for anything a finger touches or that moves across the screen, because a spring starts from the current value and velocity, so it can be grabbed, reversed or retargeted without a jump. A fixed curve restarts from zero velocity. Think in two parameters: damping ratio (1 is no overshoot) and response in seconds.

| Use | Damping | Response | SwiftUI | Reanimated | Compose |
|---|---|---|---|---|---|
| Default settle | 1.0 | 0.4 | `.spring(response: 0.4, dampingFraction: 1)` | `withSpring(v, { duration: 400, dampingRatio: 1 })` | `spring(dampingRatio = 1f, stiffness = 250f)` |
| Snap back after a drag | 0.8 | 0.4 | `.spring(response: 0.4, dampingFraction: 0.8)` | `{ duration: 400, dampingRatio: 0.8, velocity }` | `spring(0.8f, 250f)` plus `initialVelocity` |
| Sheet, drawer | 0.8 | 0.3 | `.spring(response: 0.3, dampingFraction: 0.8)` | `{ duration: 300, dampingRatio: 0.8, velocity }` | `spring(0.8f, 400f)` |
| Must not cross an edge | 1.0 | 0.3 | damping 1 | add `overshootClamping: true` | damping 1 |

Compose takes stiffness instead of response; convert with stiffness = (2π / response)², which is where 250 and 400 come from. Add overshoot only when the gesture carried momentum: bounce on a flicked card reads as physical, bounce on a menu that faded in reads as a mistake.

Alternative: in Reanimated, a discrete two-state change with no finger on it (press scale, toggle, colour) may use a timing transition of 100 to 200ms with a strong ease-out such as `cubic-bezier(0.23, 1, 0.32, 1)`. It is cheaper than a shared value and nothing can interrupt it meaningfully. Never ease-in on UI.

**Animate transform and opacity.** In React Native, `width`, `height`, margins, padding, `top` and `flex` re-run layout for the node and its siblings every frame. The one exception is an absolutely positioned element with no children (a tab pill, a progress fill), where animating `width` keeps the corner radius that `scaleX` would distort. In Compose, read animated values inside lambda modifiers so only the draw or layout phase reruns, not composition:

```kotlin
Modifier.graphicsLayer { translationY = offsetY.value; alpha = fade.value }   // good
Modifier.offset(y = offsetY.value.dp)                                          // recomposes every frame
```

Other property rules: enter from `scale(0.9 to 0.97)` plus opacity 0, never from scale 0. Do not animate Android `elevation` or a blur radius; crossfade a pre-rendered layer. Never animate to a hard-coded height, because text scaling makes it wrong; measure, or use a transform.

**Keep the work on the UI thread (React Native).** Worklets run on the UI runtime every frame; React runs on a separate runtime that stalls whenever the app does anything else.

- No `setState` in a gesture or scroll handler. One React render per frame is the largest single cause of jank. Shared value into `useAnimatedStyle`, and React never re-renders.
- Call back to the React runtime only at the end of a gesture or when a value crosses a threshold (`useAnimatedReaction`), never per frame. In Reanimated 4 that call is `scheduleOnRN(fn, ...args)` from `react-native-worklets`; `runOnJS` is the older form.
- Do not read or write a shared value during render: a read is a stale snapshot, a write can replay. Use `.get()` and `.set()` in worklets, handlers and effects; this form also stays compatible with the React Compiler.
- A function called from a worklet needs `'worklet'` as its first line.
- Use Reanimated, not core `Animated` or `PanResponder`: only worklets can run thresholds and release logic on the UI thread.
- Follow the keyboard with `react-native-keyboard-controller` (`useReanimatedKeyboardAnimation`), never a keyboard event plus a guessed duration: the event arrives after the keyboard has started on a private curve.
- Do not put `entering` on rows of a virtualised list. Rows recycle, so the entrance replays while scrolling. Animate the container once, or use `itemLayoutAnimation` for reflow.
- Build layout-animation objects at module scope or in `useMemo`, and memoise gesture objects, so a re-render does not rebuild them and drop a drag in flight.

Setup that fails silently: `GestureHandlerRootView` must wrap the app or gestures do nothing; Reanimated 4 needs the New Architecture; install with `npx expo install` so versions match the SDK.

**SwiftUI specifics.** Start the animation in the synchronous action callback so it lands on the same frame as the touch; open a `Task` only for the slow work that follows. SwiftUI animations retarget from the on-screen value by default, so do not gate input on completion. Closures such as `visualEffect` and `onGeometryChange` may run off the main thread: capture the one value needed (`[isActive]`), not `self`.

**120Hz.** ProMotion iPhones cap app-driven animation at 60fps unless `CADisableMinimumFrameDurationOnPhone` is `true` in Info.plist (in Expo, under `ios.infoPlist`; confirm it is present). The frame budget is then about 8ms, which is why per-frame work on the wrong thread shows up on device and not on a desk.

## 8. Gestures: build order and the two helpers

Use the system surface first: a real sheet, `ReanimatedSwipeable`, `.swipeActions`, `SwipeToDismissBox`, `RefreshControl` or `.refreshable`. Hand-build only when the gesture is a signature interaction. Then, in order:

1. **Declare the axis and a threshold** (about 10pt) so a vertical scroll and a horizontal swipe do not fight: `activeOffsetX([-10, 10])`, `DragGesture(minimumDistance: 10)`.
2. **On start, stop any running animation and capture the current on-screen value.** Starting from the resting value teleports an element grabbed mid-flight.
3. **Track 1:1**, keeping the offset from where it was grabbed. Past a boundary, rubber-band instead of stopping dead.
4. **On release, decide from the projected end point**, not the release point, so a short fast flick commits and a long slow drag does not.
5. **Hand the release velocity to the spring** so there is no seam between finger and animation. Clamp overshoot on dismissal so the element does not flash back into view.
6. **Fire the haptic and any state change once**, at the commit.

```js
function project(velocity, rate = 0.998) {        // px/s in, distance still to travel out
  'worklet';
  return ((velocity / 1000) * rate) / (1 - rate);
}
function rubberband(over, dimension, c = 0.55) {  // follows less the further past the edge
  'worklet';
  return (over * dimension * c) / (dimension + c * Math.abs(over));
}
```

```jsx
const y = useSharedValue(0);
const start = useSharedValue(0);
const pan = useMemo(() => Gesture.Pan()
  .activeOffsetY([-10, 10])
  .onStart(() => { cancelAnimation(y); start.set(y.get()); })
  .onUpdate((e) => {
    const next = start.get() + e.translationY;
    y.set(next >= 0 ? next : rubberband(next, HEIGHT));
  })
  .onEnd((e) => {
    const close = y.get() + project(e.velocityY) > HEIGHT * 0.4;
    y.set(withSpring(close ? HEIGHT : 0, {
      duration: 300, dampingRatio: close ? 1 : 0.8,
      velocity: e.velocityY, overshootClamping: close,
    }, (done) => { if (done && close) scheduleOnRN(onClose); }));
  }), [onClose]);
const style = useAnimatedStyle(() => ({ transform: [{ translateY: y.get() }] }));
```

Derive the backdrop opacity from the same shared value with `interpolate(..., Extrapolation.CLAMP)` so it can never drift out of sync. Gesture Handler 3 replaces the builder with hooks (`usePanGesture`, with `onActivate` and `onDeactivate`); check which version the project has.

```swift
// SwiftUI: predictedEndTranslation is the system's own projection.
// `start` is the sheet's resting offset, updated whenever it settles.
DragGesture(minimumDistance: 10)
  .onChanged { offset = max(0, start + $0.translation.height) }
  .onEnded { value in
    let close = start + value.predictedEndTranslation.height > height * 0.4
    withAnimation(.spring(response: 0.3, dampingFraction: close ? 1 : 0.8)) {
      offset = close ? height : 0
    }
    start = close ? height : 0
  }
```

```kotlin
// Compose: snapTo cancels a running animation, so a grab mid-flight continues from where it is.
val offsetY = remember { Animatable(0f) }
val scope = rememberCoroutineScope()
val decay = remember { exponentialDecay<Float>() }

Modifier
  .graphicsLayer { translationY = offsetY.value }
  .draggable(
    orientation = Orientation.Vertical,
    state = rememberDraggableState { delta ->
      scope.launch { offsetY.snapTo((offsetY.value + delta).coerceAtLeast(0f)) }
    },
    onDragStopped = { velocity ->
      val close = decay.calculateTargetValue(offsetY.value, velocity) > height * 0.4f
      offsetY.animateTo(
        if (close) height else 0f,
        spring(dampingRatio = if (close) 1f else 0.8f, stiffness = 400f),
        initialVelocity = velocity,
      )
    },
  )
```

For snap points in Compose prefer `AnchoredDraggable`, which does projection and settling for you. In a list, close the gap a removed row leaves with the list's own reflow animation, not from inside the row.

## 9. Press, haptics and reduced motion

**Press.** Show feedback on touch down and commit on touch up; waiting for the tap to complete reads as lag. In a custom-styled app, scale to 0.97 over 100 to 150ms so label and icon move together. On Android in a Material app, keep the ripple. Let a press survive a few points of finger drift (`pressRetentionOffset` in React Native) and cancel when the finger leaves and does not return. If the visual is under the minimum target, extend the hit area (`hitSlop`, `contentShape`), not the visual.

**Haptics.** `delight.md` decides where haptics belong. The mechanics:

| Moment | SwiftUI | Expo | Compose |
|---|---|---|---|
| Value ticks past a step | `.sensoryFeedback(.selection, trigger: value)` | `Haptics.selectionAsync()` | `HapticFeedbackType.TextHandleMove` |
| Snap, detent, drag commit | `.sensoryFeedback(.impact(weight: .light), trigger: snapped)` | `impactAsync(ImpactFeedbackStyle.Light)` | `HapticFeedbackType.LongPress` |
| Success or failure | `.sensoryFeedback(.success, trigger: saved)` | `notificationAsync(NotificationFeedbackType.Success)` | pair with a visible state change |

In Compose, call `LocalHapticFeedback.current.performHapticFeedback(type)`. Fire on the same frame as the visual, at the causal moment (the detent catching, not the animation finishing). One per semantic event, never per frame or on scroll. Never the only feedback: haptics are off for many users and weak or absent on much Android hardware. From a worklet, schedule the call back to the React runtime.

**Reduced motion** means fewer and gentler, not none. Keep opacity and colour changes that explain a state change; drop translation, scale, parallax and overshoot; turn screen transitions into fades. Build it with the animation, not after.

```swift
@Environment(\.accessibilityReduceMotion) private var reduceMotion
.transition(reduceMotion ? .opacity : .move(edge: .bottom))
```

```jsx
const reduced = useReducedMotion();                       // react-native-reanimated
<Stack screenOptions={{ animation: reduced ? 'fade' : 'default' }} />
withSpring(0, { duration: 300, dampingRatio: 0.8, reduceMotion: ReduceMotion.System });
```

On Android the setting is "Remove animations" (animator duration scale 0). Answer it with a crossfade or an instant cut, and check that nothing waits on an animation callback that now fires immediately. Also honour Reduce Transparency and Increase Contrast on iOS by using system materials and semantic colours, which adapt on their own.

## 10. Performance on real devices

Judge on a release build on the slowest device you support. Debug builds, Expo Go and simulators all hide the problems that matter.

**Lists.**

- Virtualise anything long: `List` or `LazyVStack`, `LazyColumn`, `FlatList` or FlashList. A `ScrollView` over a mapped array mounts every row.
- Give rows stable identity: `Identifiable` ids, `items(list, key = { it.id })` with `contentType`, `keyExtractor`. Index keys make every insert re-render the tail and break reflow animation.
- Keep rows cheap: no layout measurement, date formatting or image decoding in the row body. Memoise row components in React Native and pass stable callbacks.
- In Compose, pass stable or immutable types to rows and wrap scroll-derived booleans in `derivedStateOf` so a threshold flips once instead of recomposing every pixel.

**Images.**

- Decode at display size, not source size; a full-resolution photo in a 44pt avatar costs memory and scroll frames. Request sized variants from the server where possible.
- Cache on disk and in memory, and show a placeholder of the final size so nothing shifts: `AsyncImage` with a sized frame, Coil's `AsyncImage`, `expo-image` with a blurhash `placeholder` and `recyclingKey` in recycled rows.
- Fade in over about 150ms once, on first load only; a cached image appears instantly.

**Startup.**

- Do nothing before first frame that the first frame does not need. Defer analytics, remote config and non-visible tabs.
- Hold the splash screen only until the first real screen can draw, then hand over without a blank frame (`SplashScreen.preventAutoHideAsync()` then `hide`, `installSplashScreen()` on Android).
- Render cached content immediately and refresh in place; a spinner on every cold start teaches users the app is slow.
- Android: ship a Baseline Profile and enable R8. React Native: Hermes, lazy tabs, and a lean bundle.
- Swift: stay on the main actor until Instruments shows a hang, then move only that work off it (`@concurrent`). Speculative background work adds hops, and each hop back to the main actor is a real context switch; batch results instead of hopping per item.

**Rendering.** Avoid synchronous work in scroll and gesture paths. Flatten deep view trees under animated nodes. Measure with Instruments (Time Profiler, hangs, Animation Hitches), Android Studio's profiler and Layout Inspector recomposition counts, or the React Native performance monitor, before changing anything.

## 11. Accessibility

| Need | SwiftUI | Compose | React Native |
|---|---|---|---|
| Name an icon-only control | `.accessibilityLabel("Delete")` | `Icon(..., contentDescription = "Delete")` | `accessibilityLabel="Delete"` |
| Role | implied by `Button`, `Toggle`; else `.accessibilityAddTraits(.isButton)` | `Modifier.clickable(role = Role.Button)` | `accessibilityRole="button"` |
| State | `.accessibilityValue`, `.isSelected` trait | `semantics { selected = true; stateDescription = "On" }` | `accessibilityState={{ selected: true }}` |
| Group a row into one stop | `.accessibilityElement(children: .combine)` | `Modifier.semantics(mergeDescendants = true) {}` | `accessible` on the row container |
| Hide decoration | `.accessibilityHidden(true)` | `contentDescription = null` | `accessibilityElementsHidden`, `importantForAccessibility="no"` |

- Labels say what the control does, without the role ("Delete", not "Delete button"); the screen reader adds the role.
- A custom gesture needs a non-gesture equivalent: swipe actions exposed as accessibility actions, a drag-to-dismiss sheet with a close control.
- Focus order follows reading order, and moves to new content when a screen or sheet opens.
- Text scaling to the largest setting must not clip, overlap or hide actions. In React Native prefer `maxFontSizeMultiplier` on genuinely constrained chrome over `allowFontScaling={false}`.
- Contrast holds in both appearances, including on materials and tinted surfaces.
- Test by using VoiceOver and TalkBack on a device with the screen off or curtained, not by reading the code.

## 12. Audit checklist

Audit from source and from a running build. Score each dimension 0 to 4 and tag findings P0 (blocks a task) to P3 (polish). Start with the verdict on platform conformance: does this read as a native app or a ported website? Report systemic patterns ("raw colours in 15 screens") above one-off findings, keep the P3 list short, and note what already works so it is kept.

| Dimension | Check |
|---|---|
| Platform conformance (weight most) | System back works on every screen (edge swipe alive, predictive back unhijacked, nothing traps). Nothing interactive under the notch, Dynamic Island, home indicator, system bars, cutout or keyboard. Platform navigation model, destinations only in tab bars, no mixed metaphors. Platform controls, no web-shaped buttons or hover affordances. One icon family and one tint or primary role per platform. |
| Accessibility | Label, role and state on every interactive element; grouped rows read as one stop. Text in styles or sp, intact at the largest size. Targets 44pt or 48dp with spacing. A gentler path under Reduce Motion and Remove animations. Contrast in light and dark. |
| Appearance | No raw hex in views; both appearances designed. Static fallback beside dynamic colour; tonal elevation. System materials, never stacked translucency. |
| Motion | Native, unmodified screen transitions; tabs do not slide. Finger-driven motion tracks 1:1, is interruptible, projects momentum and hands velocity to a spring. Only transform and opacity animate; no per-frame calls into React; no hard-coded animated heights. |
| Performance | Long content virtualised with stable keys. Images sized, cached, with placeholders. No avoidable work before first frame, no blank frame after the splash. Smooth at 60 and 120Hz on the slowest supported device in a release build. |
| Adaptivity | Wide windows restructure instead of stretching; split screen and multi-window hold. Landscape works or is locked for a stated reason. Keyboard never covers the focused field. Foldable postures tested where shipped. |

## 13. Verifying

Evidence comes from a simulator, an emulator or a device, never from a browser. Say which one produced each finding. For the wider toolset see `tools.md`.

```bash
# iOS Simulator (replace `booted` with a UDID when several are running)
xcrun simctl io booted screenshot shot.png
xcrun simctl ui booted appearance dark
xcrun simctl ui booted content_size accessibility-extra-large

# Android emulator or device (add -s <serial> when several are attached)
adb exec-out screencap -p > shot.png
adb shell cmd uimode night yes
adb shell settings put system font_scale 1.3     # read the old value first and restore it
```

Every pass covers: light and dark, default and a large text size, at least one phone per platform, a tablet when tablets are a target, both orientations where supported, and the keyboard open on every form.

| Question | Simulator or emulator | Real device |
|---|---|---|
| Layout, insets, appearance, text scaling, device classes | Yes, and faster | Confirm once |
| Screen-reader labels and order | Partly (Accessibility Inspector, layout bounds) | Required: use VoiceOver and TalkBack |
| Gesture feel, velocity handoff, interruption | No: a mouse is not a thumb | Required |
| Frame rate, 120Hz, scroll smoothness | No: runs on desktop hardware | Required, release build, slowest device |
| Haptics and their timing | No | Required |
| Cold start time, memory pressure, thermal slowdown | No | Required |
| One-handed reach, glare, real network | No | Required |
| Foldable posture and hinge | Emulated only | Required where shipped |

On device, try the things code cannot show: flick it, grab it mid-flight, reverse direction, swipe back from the edge on every screen, rotate mid-task, background and return, and repeat on the oldest Android you support. Use slow animations in the simulator to inspect a transition frame by frame, then judge feel at full speed on hardware.

## 14. Common mistakes

- Custom navigation bar or JS tab bar where the system one would do.
- Edge-swipe back disabled by a hidden back button, a full-width pan or a custom header.
- An always-enabled back handler on Android that removes the predictive preview.
- iOS controls on Android or Material controls on iOS in an app that is not deliberately custom-designed.
- Fixed point or px text sizes; layouts that clip at large text; `allowFontScaling={false}` as a fix.
- Raw hex colours; a dark appearance made by inverting; no static fallback beside dynamic colour.
- Content or actions under the home indicator, status bar, cutout or keyboard; a hard-coded bottom offset.
- A phone layout stretched across a tablet; structure chosen by device model instead of size class.
- Sliding between tabs; a hand-built screen transition; overriding the platform push duration.
- `setState`, or a call back into React, on every frame of a gesture or scroll.
- Animating height, width, margins, elevation or blur instead of transform and opacity.
- A drag that restarts from rest when grabbed mid-flight, or decides dismissal by distance alone.
- Bounce on an element that no gesture set in motion; ease-in on any UI.
- Entrance animations on recycled list rows; index keys in lists.
- Haptics per frame, late, or as the only feedback; hover-only information carried over from the web.
- No reduced-motion path, or reduced motion implemented as no feedback at all.
- Icon-only buttons without labels; targets under 44pt or 48dp; custom gestures with no accessible alternative.
- Full-size images in thumbnails; work before first frame that the first screen does not need.
- Feel or performance signed off in a simulator, Expo Go or a debug build.
