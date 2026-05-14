# Pre-Flight Audit — Escuela Brahmavidya

**Date:** 2026-05-06
**Design fusion:** kami (open-design) + web-prototype-taste-soft (skill)
**Result:** 17/17 PASSED

---

## Why These Rules Exist

Each rule below comes from the **web-prototype-taste-soft** skill ("Vanguard UI Architect"), distilled from Leonxlnx/taste-skill. They are not arbitrary preferences — they are constraints that produce a specific aesthetic: soft, weighty, premium, and obsessive about nested architecture. Think Apple marketing page meets Linear-tier polish.

The rules fall into four categories:
1. **Structural** — how the page is organized
2. **Visual** — colors, type, shadows, borders
3. **Motion** — how things move and respond
4. **Responsive** — how it collapses on small screens

---

## 1. Floating Pill Nav with `backdrop-blur` + Hairline Ring

**Rule:** No edge-to-edge sticky navbar glued to the top. Use a floating glass pill (`mt-6 mx-auto w-max rounded-full`).

**Why it matters:** Traditional full-width sticky navs feel heavy and app-like. A floating pill feels like a physical object resting on the page — it breathes, it doesn't clamp. The `backdrop-blur-2xl` creates a frosted-glass effect that lets content show through, reinforcing depth without adding chrome.

**What we check:**
- `backdrop-filter: blur()` or `backdrop-blur` present
- `width: max-content` or `w-max` (not `width: 100%`)
- `border-radius: 999px` or `rounded-full`
- Hairline ring via `box-shadow: 0 0 0 1px rgba(...)` — not a `border` property

**Evidence in file:** Lines 73-86 — `.nav-shell` uses `width: max-content`, `border-radius: 999px`, `backdrop-filter: saturate(160%) blur(22px)`, hairline via `box-shadow`.

---

## 2. Double-Bezel Cards (Outer Shell + Inner Core, Concentric Radii)

**Rule:** Every important card is a wrapper (`p-1.5`, hairline border, soft outer shadow) containing an inner core with its own background and a *concentric smaller radius* (e.g., outer `2rem`, inner `calc(2rem - 0.375rem)`).

**Why it matters:** The double-bezel creates a sense of physical depth — like a picture frame within a frame. The outer shell catches light (inner highlight shadow), the hairline borders define edges without heaviness, and the concentric radii create a satisfying nested geometry. This is the signature "obsessive architecture" of the soft premium style.

**What we check:**
- Outer wrapper has `padding` (the bezel gap), `border-radius`, `background`, `box-shadow`
- Inner `.core` has its own `background`, `border-radius` that is strictly smaller than outer
- Radius difference is typically `0.375rem` to `0.4rem`

**Evidence in file:** Lines 174-191 (hero preview), 242-266 (step cards), 296-320 (course cards). `--shell-radius: 2.25rem`, `--core-radius: calc(2.25rem - 0.4rem)`.

---

## 3. Primary CTA Uses Button-in-Button Trailing Icon

**Rule:** Primary CTAs are full pills (`rounded-full px-6 py-3`); the trailing arrow lives inside its own circular wrapper flush-right.

**Why it matters:** A flat arrow character feels cheap. A circular icon container inside the pill creates a "button within a button" — a micro-interaction zone that can animate independently. On hover, the icon circle translates and scales while the outer pill stays still. This is haptic micro-aesthetics: the user feels the button is alive.

**What we check:**
- CTA has `border-radius: 999px` or `rounded-full`
- Trailing icon wrapped in its own element with `border-radius: 999px` (circular)
- Icon wrapper has independent `transition` for transform

**Evidence in file:** Lines 108-125 (`.pill` and `.pill .icon-wrap`). Three instances: nav "Begin", hero "Start the path", closing "Create your account".

---

## 4. Section Padding ≥ 112px (`py-24`)

**Rule:** Section padding must be at least `py-24` (96px in Tailwind, we use 112px).

**Why it matters:** Premium design is defined by restraint — and restraint means whitespace. Tight sections feel crowded and cheap. Generous vertical padding lets each section breathe and gives the eye a place to rest. 112px is the minimum that creates a "gallery wall" feeling rather than a "scrolling feed" feeling.

**What we check:**
- `section.block` or equivalent has `padding-top` and `padding-bottom` ≥ 96px

**Evidence in file:** Line 228: `section.block { padding: 112px 0; }`

---

## 5. No Banned Fonts; Display Weight ≥ 700

**Rule:** Banned: Inter, Roboto, Helvetica, Open Sans. Display must be 700+.

**Why it matters:** These four fonts are the default of every bootstrapped SaaS. Using them immediately signals "generic." Plus Jakarta Sans, Geist, and Cabinet Grotesk have distinctive character — wider proportions, more personality, better at display sizes. Heavy weight (700+) on display text creates visual authority and anchors the page.

**What we check:**
- No `Inter`, `Roboto`, `Helvetica`, `Open Sans` in any `font-family` declaration
- Hero `<h1>` has `font-weight: 700` or higher

**Evidence in file:** Line 24: `--sans: 'Plus Jakarta Sans', 'Geist', 'Cabinet Grotesk', system-ui, sans-serif`. Line 147: `font-weight: 800` on hero.

---

## 6. Hero Uses `min-h-[100dvh]`, Never `100vh`

**Rule:** Use `min-h-[100dvh]` (dynamic viewport height), never `h-screen` or `100vh`.

**Why it matters:** `100vh` on mobile includes the browser chrome (address bar), causing content to be hidden behind it. `100dvh` (dynamic viewport height) adjusts for the mobile browser's UI, giving the correct visible height. `min-h` instead of `h` allows the hero to grow if content overflows — never clip.

**What we check:**
- Hero section uses `min-height: 100dvh` or `min-h-[100dvh]`
- No `height: 100vh` or `h-screen` anywhere

**Evidence in file:** Line 129: `min-height: 100dvh`

---

## 7. All Transitions Use Custom Cubic-Bezier; No `linear` / `ease-in-out`

**Rule:** Use `cubic-bezier(0.32, 0.72, 0, 1)` or spring physics. Never `linear` or `ease-in-out`.

**Why it matters:** `linear` feels robotic — constant speed, no acceleration. `ease-in-out` feels dated — the default of 2015 web design. The custom cubic-bezier `(0.32, 0.72, 0, 1)` creates a fast start with a soft landing — like a physical object with mass and friction. Spring physics `(0.16, 1.16, 0.3, 1)` adds slight overshoot for playful micro-interactions.

**Exception:** The marquee animation uses `linear` because it's a continuous infinite loop — easing would cause visible speed changes at the loop point. This is the only allowed exception.

**What we check:**
- No `transition: ... linear` or `transition: ... ease-in-out` (except marquee `animation`)
- All transitions reference `var(--ease)` or `var(--ease-spring)`

**Evidence in file:** Line 26: `--ease: cubic-bezier(0.32, 0.72, 0, 1)`. Line 27: `--ease-spring: cubic-bezier(0.16, 1.16, 0.3, 1)`.

---

## 8. Mobile: Single Column Under 980px, No Rotations/Overlaps

**Rule:** Layout collapses to single column under the breakpoint. All decorative rotations and overlapping elements are removed.

**Why it matters:** On mobile, horizontal space is precious. Multi-column grids become unreadable. Rotated or overlapping elements (common in desktop hero sections) cause horizontal scroll and layout bugs. The mobile experience should be clean, vertical, and fast — no visual tricks that break the flow.

**What we check:**
- `@media (max-width: ...)` exists and collapses grids to `1fr`
- `grid-column: span 1` overrides for all multi-span items
- `grid-row: auto` overrides for all row-span items
- No `transform: rotate()` or negative margins in mobile media query

**Evidence in file:** Lines 419-428: `@media (max-width: 980px)` — hero, section-head, path-steps, courses-grid all collapse to single column.

---

## 9. No Pure Black `#000` — Use Zinc-950 / Off-Black

**Rule:** Never use `#000` or `black` for text or backgrounds. Use `#0A0A0A`, `#18181B`, or zinc-950.

**Why it matters:** Pure black on any non-pure-white background creates harsh contrast that causes eye strain. Off-black (`#0A0A0A`) is 99.6% black — visually identical to the eye, but optically softer. It reduces the "vibrating edge" effect where high-contrast boundaries cause halation on LCD screens.

**What we check:**
- No `#000`, `#000000`, or `black` in any color value

**Evidence in file:** Line 14: `--ink: #0A0A0A`. Line 15: `--ink-2: #18181B`.

---

## 10. No `shadow-md` / `shadow-lg` — Only Diffuse Wide Shadows

**Rule:** Only use diffuse, wide-spread, low-opacity shadows like `0 20px 40px -15px rgba(0,0,0,0.05)`. Never `shadow-md` or `shadow-lg`.

**Why it matters:** Standard shadows (`shadow-md` = `0 4px 6px rgba(0,0,0,0.1)`) look like Material Design 2018 — tight, dark, and obvious. Diffuse shadows with large blur radii and negative spread create a soft "lift" effect that feels like the card is floating on a cushion of air. The low opacity (0.05-0.18) keeps it subtle — you feel the depth before you see it.

**What we check:**
- No `shadow-md`, `shadow-lg`, or tight shadows with blur < 15px
- All shadows use spread values like `-28px`, `-40px` with opacity ≤ 0.22

**Evidence in file:** Lines 179-183: `0 30px 60px -28px rgba(10,10,10,0.22)`. Lines 247-249: `0 24px 48px -28px rgba(10,10,10,0.18)`.

---

## 11. No Edge-to-Edge Sticky Navbar — Floating Pill Only

**Rule:** Edge-to-edge sticky navbars glued to the top are banned. Use a floating glass pill.

**Why it matters:** A full-width sticky bar creates a horizontal line that chops the page in two. It feels like a toolbar, not a navigation element. A floating pill sits *on* the content rather than *above* it — it's part of the composition, not a separate system bar. The gap between the pill and the top edge creates visual breathing room.

**What we check:**
- Navbar is not `width: 100%` or full-width
- Has `margin-top` creating gap from top edge
- `border-radius` creates pill shape

**Evidence in file:** Lines 73-77: `margin: 24px auto 0`, `width: max-content`, `border-radius: 999px`.

---

## 12. Ambient Mesh Blob: `opacity ≤ 0.18`, `pointer-events: none`, Fixed

**Rule:** One slow-drifting radial mesh blob behind hero, `opacity ≤ 0.18`, `pointer-events: none`, `position: fixed`.

**Why it matters:** A flat canvas feels dead. A subtle ambient gradient blob adds depth and atmosphere — like light filtering through a room. The low opacity (≤ 0.18) ensures it never competes with content. `pointer-events: none` prevents it from blocking clicks. `position: fixed` means it stays in place while content scrolls over it, creating parallax-like depth.

**What we check:**
- Element has `position: fixed`
- `pointer-events: none`
- `opacity` ≤ 0.18
- Uses `filter: blur()` for soft edges
- Animation is transform-only (no animating `top`/`left`)

**Evidence in file:** Lines 46-65: `.mesh` with `position: fixed`, `pointer-events: none`, `opacity: 0.18`, `filter: blur(90px)`. Keyframes use `transform: translate3d()` only.

---

## 13. Eyebrow Tags: Pill, Uppercase Mono, `letter-spacing: 0.2em`, `10px`

**Rule:** Section headers must have an eyebrow tag above them: pill shape, uppercase, monospace font, wide letter-spacing, small size.

**Why it matters:** Eyebrow tags create a clear visual hierarchy: meta-label → headline → body. The monospace font signals "this is a label, not a heading." Wide letter-spacing (0.2em) makes small uppercase text readable. The pill shape creates a contained visual unit that doesn't compete with the headline.

**What we check:**
- Each section has an eyebrow element before the `<h2>`
- Uses `font-family: var(--mono)`
- `text-transform: uppercase`
- `letter-spacing` ≥ 0.18em
- `font-size` around 10px

**Evidence in file:** Lines 136-142: `.eyebrow` class. Used 5 times: hero, path section, courses section, and in the preview card.

---

## 14. No Generic 1px Solid Gray Borders

**Rule:** Never use `border: 1px solid gray` or `border: 1px solid #ccc`. Use `border-black/5` or `ring-1 ring-black/5` (or our `var(--hairline)`).

**Why it matters:** Generic gray borders look like default browser styles — they signal "I didn't think about this." A hairline border at 8% opacity (`rgba(10,10,10,0.08)`) is barely visible, which is the point: it defines edges without drawing attention to itself. It's a whisper, not a shout.

**What we check:**
- No `1px solid gray`, `1px solid #ccc`, `1px solid #eee`, `1px solid #ddd`
- Borders use CSS custom properties like `var(--hairline)`

**Evidence in file:** Line 17: `--hairline: rgba(10,10,10,0.08)`. All borders reference this variable.

---

## 15. `prefers-reduced-motion` Respected

**Rule:** All animations and transitions must be disabled when the user has `prefers-reduced-motion: reduce` set.

**Why it matters:** This is an accessibility requirement. Users with vestibular disorders can experience nausea, dizziness, or migraines from motion on screen. Respecting this preference is not optional — it's a WCAG 2.1 AA requirement. The implementation should set all animated properties to their final state with no transition.

**What we check:**
- `@media (prefers-reduced-motion: reduce)` block exists
- Animations set to `animation: none`
- Transitions set to `transition: none`
- Elements set to final state (`opacity: 1`, `transform: none`, `filter: none`)

**Evidence in file:** Line 68: mesh blobs disabled. Line 433: `.reveal` elements set to final state with no transition.

---

## 16. Scroll Entry via IntersectionObserver Only

**Rule:** Scroll-triggered animations must use `IntersectionObserver`, not scroll event listeners.

**Why it matters:** Scroll event listeners fire on every pixel of scroll — hundreds of times per second — causing jank and battery drain. `IntersectionObserver` is a browser API that fires only when an element enters or exits the viewport. It's performant, doesn't block the main thread, and is the modern standard for scroll-triggered animations.

**What we check:**
- `new IntersectionObserver` is used
- No `window.addEventListener('scroll', ...)` for animation triggers
- Elements start with `opacity: 0` and get `.is-in` class when observed

**Evidence in file:** Lines 674-679: `IntersectionObserver` with `threshold: 0.1`, `rootMargin: '0px 0px -10% 0px'`.

---

## 17. Marquee: `translateX(-50%)`, Duplicated Track, Pause on Hover

**Rule:** Marquee uses `transform: translateX(-50%)` over a duplicated track. Must pause on hover.

**Why it matters:** A seamless infinite marquee requires duplicating the content — the first copy scrolls off-screen while the second copy takes its place. At exactly 50% translation, the second copy is in the same position the first started, creating an invisible loop. `translateX` is GPU-accelerated (unlike `left` or `margin-left`). Pause on hover gives users control to read the content.

**What we check:**
- Track has `animation` with `translateX(-50%)`
- Content is duplicated (two identical children)
- `:hover` sets `animation-play-state: paused`
- `will-change: transform` for GPU acceleration

**Evidence in file:** Lines 371-377: `.marquee-track` with `animation: track 32s linear infinite`, duplicated `.marquee-item`, hover pauses.

---

## Additional Rules (Implicit in the Skill)

These are enforced by the skill but not part of the 17-point checklist:

### Canvas Color
- **Rule:** Silver-grey or warm cream (`#F2F2F0` or `#FDFBF7`). Not pure white.
- **Why:** Pure white is harsh and clinical. Warm off-white creates a "paper" feeling — the page feels like a physical object.
- **Evidence:** Line 12: `--canvas: #F2F2F0`

### Display Typography
- **Rule:** `clamp(48px, 7vw, 96px)`, `letter-spacing: -0.035em`, `line-height: 0.96`, weight 700+.
- **Why:** Tight letter-spacing on large text creates a compact, authoritative headline. Tight line-height (0.96) lets multi-line headlines feel like a single visual block.
- **Evidence:** Lines 146-149: `clamp(48px, 7vw, 92px)`, `font-weight: 800`, `line-height: 0.96`, `letter-spacing: -0.038em`

### Squircle Radii
- **Rule:** `border-radius: 28px–40px` on major surfaces.
- **Why:** Large radii create soft, approachable surfaces. They signal "consumer product" not "enterprise dashboard."
- **Evidence:** Line 28: `--shell-radius: 2.25rem` (36px)

### Animating Only `transform` and `opacity`
- **Rule:** Never animate `width`, `height`, `top`, `left`. Only `transform` and `opacity`.
- **Why:** Animating layout properties triggers expensive browser reflow. `transform` and `opacity` are GPU-composited — they run on the compositor thread without blocking the main thread.
- **Evidence:** All animations use `translate3d()`, `scale()`, `opacity` — never layout properties.

---

## Audit Summary

| Category | Rules | Passed | Failed |
|---|---|---|---|
| Structural | 4 (nav, padding, mobile, marquee) | 4 | 0 |
| Visual | 6 (fonts, black, shadows, borders, canvas, radii) | 6 | 0 |
| Motion | 4 (cubic-bezier, mesh, scroll entry, transform-only) | 4 | 0 |
| Accessibility | 2 (reduced-motion, IntersectionObserver) | 2 | 0 |
| CTA/Components | 1 (button-in-button) | 1 | 0 |
| **Total** | **17** | **17** | **0** |
