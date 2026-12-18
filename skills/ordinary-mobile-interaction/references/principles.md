# Principles of mobile motion

Read this first, every time. The patterns in `patterns.md` are these principles applied to situations that came up in the study. When a request matches no pattern, do not pick the nearest one and bend it. Derive the motion from here, using the method in section 6.

Each principle has a test: a question you can answer by looking at the build at slow speed.

## Contents

1. [Morph: one thing becoming another](#1-morph)
2. [Transition: moving between places](#2-transition)
3. [Interaction: answering the hand](#3-interaction)
4. [Time: springs, order and length](#4-time)
5. [Atmosphere: backgrounds and idle motion](#5-atmosphere)
6. [Deriving a motion that has no pattern](#6-deriving-a-motion-that-has-no-pattern), with a Reduce Motion section before it

---

## 1. Morph

A morph says "this is the same thing, in a new form". Everything below serves that one claim.

| Principle | Why | Test |
|---|---|---|
| **Something must persist.** Name the element that exists before and after: a surface, an icon, a number, a colour. If nothing does, it is not a morph. | The eye follows one object. With nothing to follow, a morph is a swap with extra movement. | Can you point at one thing on every frame? |
| **The surface is the subject, the content is the passenger.** Animate the container's frame and radius. Content is keyed and crossfaded inside it. | Text and icons cannot be stretched between two layouts without looking broken. A surface can. | Is any text or image distorted on any frame? |
| **Old leaves before new arrives.** The outgoing content is gone before the incoming is fully in. | Two layouts at full strength at once read as a glitch. | At the midpoint, is one clearly dominant or are both faint? |
| **One progress, one transaction.** Size, position, radius, colour and both fades are computed from a single animated value. | Separate animations drift apart and cannot be interrupted together. | Tap again halfway. Does everything reverse as one? |
| **Hold an anchor.** One edge or one control does not move: the bottom edge of a sheet, the button under the finger, the leading edge of a label. | A change with a fixed point reads as growth. A change with none reads as replacement. | Is there a point on screen that is still on every frame? |
| **Properties are added, not sequenced.** Rotation, colour or scale ride on the same element in the same transaction. | "Grow, then turn, then recolour" is three animations and feels mechanical. | Do all properties start and end together? |
| **Content re-crops, it does not stretch.** An image keeps its aspect ratio while its frame changes. | Stretching is the clearest sign of a faked morph. | Freeze mid-way: is the image's proportion intact? |
| **One entrance per container.** If the surface animates in, its content is already there. Do not also stagger the children. | Two layers of entrance make the user wait twice for one event. | Is anything still arriving after the surface has settled? |
| **The reverse is the same motion.** It returns to where the source is now, and falls back to a plain dismissal when the source is gone. | A morph that only works forwards breaks the claim on the way back. | Scroll the list, then close. Does it land correctly or fall back cleanly? |

## 2. Transition

A transition tells the user where they went and how to get back.

| Principle | Why | Test |
|---|---|---|
| **Motion describes the route.** Deeper content comes from the thing that was tapped; a peer slides sideways; a temporary layer rises and falls. Pick one meaning per direction and keep it across the app. | The direction is the map. Inconsistent directions make the app feel like separate screens. | Does going back look like the reverse of going in? |
| **What stays, stays.** Chrome shared by both screens (tab bar, title, a persistent action) does not animate out and in again. | Re-animating an unchanged element invents a change that did not happen. | Does anything that is identical on both screens flicker or move? |
| **The background acknowledges the foreground.** When a layer comes forward, what is behind it dims, blurs or scales back slightly, in the same transaction. | It says the old place is still there underneath, which is what makes dismissal feel safe. | Does the layer behind react on the first frame? |
| **Status travels to where the result lives.** A loading indicator moves to the place the outcome will appear, and resolves there. | The user's eye is already in the right place when the result lands. | Is the user looking at the right spot when loading ends? |
| **Unrelated things do not morph.** With nothing shared, use the plain change: outgoing to 0.95 and fade, incoming from 0.95. | A forced connection is worse than an honest cut. | Can you say what the two states share in one sentence? |
| **Exits are quieter than entrances.** Leaving is faster, has less travel, and everything goes at once; never stagger things out. | The user has already decided to go. Nothing should hold them. | Is the exit shorter than the entrance, and simultaneous? |
| **It leaves the way it came.** A layer that rose from the bottom is dismissed downward, by button or by drag. | A dismissal along the entrance axis is found without being taught. | Does the dismiss gesture reverse the entrance? |
| **A leaving element gives up its space at once.** Its neighbours start closing the gap while it fades, not after. | Two smooth moves with a pause between them feel slow. | Is there a moment where a hole sits open? |

## 3. Interaction

An interaction is a conversation with a hand. The hand must never wait and never be overruled.

| Principle | Why | Test |
|---|---|---|
| **Answer on touch down.** Press feedback starts when the finger lands, not when it lifts. | The wait between touching and seeing a response is what "laggy" means. | Does anything change before the finger lifts? |
| **Track 1:1 while held.** Under a drag, the object stays exactly under the finger. Springs start at release. | Any smoothing during the drag reads as the app resisting. | Drag slowly: does it ever trail the finger? |
| **Carry the velocity out.** On release, the spring starts at the finger's speed, and the target is chosen from speed as well as distance. | A flick is an intention. Ignoring it makes gestures feel like buttons. | Does a short fast flick commit? |
| **Always interruptible.** Any animation can be grabbed, reversed or retargeted from its current position. No timers, no locked sequences. | The user will tap during the animation. They always do. | Tap twice quickly. Tap mid-way. Does it follow? |
| **Linked values come from the gesture, not from their own animations.** The dim, the blur and the scale behind a dragged surface are computed from the drag distance. | One source means they agree at every point, including when the user reverses. | Drag halfway and hold: is the background exactly halfway too? |
| **Bounce only after force.** A surface the user threw may land with a little overshoot. The same surface closed by a button settles flat. | A button press applies no force, so a bounce there has no cause. | Does the bounce appear only after a drag or a flick? |
| **Resist at limits, do not stop.** Past a boundary the object keeps following at a fraction of the finger's distance, then returns. | A hard stop feels broken. Resistance explains the limit. | Pull past the end: does it give a little? |
| **Preview the outcome during the gesture.** The in-between frames show what will happen on release: the card shrinks toward its slot, the row reveals its action. | The user decides mid-gesture and can change their mind. | At the halfway point, is the result obvious? |
| **A hold is honest about time.** Press-and-hold progress fills at a constant rate; letting go early snaps back fast. | The fill is a clock. Any curve lies about how long is left. | Is the fill linear and the cancel quick? |
| **Haptics mark events, once.** One tap per state change, on the same frame, with a weight that matches (light for a step, selection for a toggle, success for a completion). | Touch and sight arriving together feels like one object. Extra buzzes become noise. | Does every haptic line up with a visible change? |
| **Frequency sets the budget.** The more often an interaction happens, the less motion it gets. Typing, scrubbing and repeated taps get almost none. | A delight on the first use is a tax on the hundredth. | Would this still be fine fifty times a day? |

## 4. Time

| Principle | Why | Test |
|---|---|---|
| **Springs, lightly damped.** Use a spring for anything that moves or resizes; damping around 0.8 to 0.9. Plain ease-out is for pure opacity. | Springs keep velocity through interruption and settle without a visible end. | Is there any moment the motion stops dead? |
| **Bounce needs a physical cause.** Overshoot only for something thrown, dropped or landing. | Bounce on a sheet or a menu makes a tool feel like a toy. | Can you name what was thrown? |
| **Nothing is slow.** A change the user asked for settles within about half a second. Longer times belong only to atmosphere. | The user is waiting to act. | Could you act again within half a second? |
| **One timing family per object.** A surface's resize, its content fade and its radius change share a speed. | A fast open followed by a slow inner change reads as two objects. | Do all parts of the object finish together? |
| **Size sets duration.** The further something travels or grows, the longer the response; small things are quick. | One duration for everything makes big moves rushed and small ones sluggish. | Do the small changes finish first? |
| **Stagger only for arrival.** Things that appear once may arrive in sequence. Anything typed, scrubbed, repeated or opened many times a day has none. | Stagger introduces a composition. It delays a response. | Is this an arrival, or an answer to input? |
| **A stagger has a budget and a shape.** In product screens the whole group lands within about 300ms, with gaps that shrink; only the first handful are delayed. A first-run hero may take longer steps. The lead travels furthest, support less, decoration only fades. | Equal gaps and equal travel tick like a metronome, and item twenty must not wait twenty steps. | Does it read as one wave or as a queue? |
| **Nothing visible is locked.** Every control can be tapped the moment it can be seen, even while the group is still arriving. | Choreography that blocks input is a loading screen. | Can you tap the button before the sequence ends? |
| **Order follows importance.** On an arrival: setting first, subject second, words third, action last. | The action appears when the user knows what it is for. | Is the button the last thing to settle? |

## 5. Atmosphere

Backgrounds, glows and idle motion. They set a mood and must never compete with the task.

| Principle | Why | Test |
|---|---|---|
| **The background is part of the event.** It changes as the first beat of the entrance, on the same screen, and what was already there stays. It is not a layer added afterwards. | The room changing tells the user this moment is different before anything else moves. | Does the screen read as transformed, not replaced? |
| **Slower than the foreground.** Atmosphere runs on long ease-in-out curves (several hundred milliseconds to arrive, seconds to drift). | Different speed puts it on a different plane, so it never looks like another object. | Does it ever draw the eye away from the subject? |
| **It carries meaning or it goes.** The colour belongs to the selection, the state or the character. | Colour that follows meaning informs. Colour that does not is decoration that ages fast. | Can you say what the colour stands for? |
| **Text sits on calm ground.** The field fades out, or a solid surface is placed, behind anything that must be read. | Contrast must hold at every point of the animation, not just at rest. | Is every word readable at the worst moment? |
| **At rest, almost nothing moves.** One or two slow loops with small amplitude and periods that are out of step. A loop that invites a tap waits a few seconds before its first run and repeats rarely. All of them stop off screen, while the user is interacting, and under Reduce Motion. | Idle motion signals life. More than a little signals a video. | After five seconds, is it restful or busy? |
| **It is cheap to draw.** Gradients and shapes, not live blurs over moving content. | A background that drains the battery is not a background. | Does it hold frame rate on an older device? |

## Reduce Motion

Reduce Motion is a different design, not a shorter one.

- **Tracking stays.** A drag that follows the finger is the user's own motion. Keep it 1:1.
- **Travel, scale, bounce and flings go.** States change with a short fade (about 120ms) in place.
- **Choreography collapses.** Drop the delays; the group appears together.
- **Loops and drifting backgrounds become still.**
- **Meaning stays.** If the motion carried information (where something went, that a value rose), keep that in another form: a highlight, a label, a haptic.

## 6. Deriving a motion that has no pattern

Answer these in order. The answers are the design.

1. **What did the user do, and how often will they do it?** This sets the budget (section 3, frequency).
2. **Who is the lead?** Give every element a role: lead (moves first and furthest), support (follows with less), decoration (fades only), or static. If two things want to lead, that is a hierarchy problem motion cannot fix. Most groups get smaller at this step.
3. **What persists?** One element, named. If nothing, use the plain change and stop.
4. **What is the anchor?** The edge or control that does not move.
5. **What does the direction mean?** Where it comes from and where it returns to.
6. **What is the passenger?** Content that crossfades inside the persisting surface, old out before new in.
7. **What does the rest of the screen do?** Siblings give way, the background acknowledges, shared chrome stays.
8. **Can the hand interrupt it?** If the trigger is a drag: 1:1 tracking, velocity on release, resistance at limits.
9. **Which spring, from size?** Take the nearest job in the values table of `patterns.md`. State that it is a starting point.
10. **What is the one haptic, and what happens under Reduce Motion?**

Write the answers into the spec format before writing code. If any answer is "I don't know", that is the part to prototype first.
