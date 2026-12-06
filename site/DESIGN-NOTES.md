# dreamtop — design notes

## The idea

**Altitude at night.** "dreamtop" reads as a summit reached in a dream, so the
page is a single continuous environment: a deep indigo sky, one warm light
sitting on the cloud line, a sea of cloud below, and a dark ridge in the
foreground that you are standing on. The environment is the page; the type is
floating in it. There is no chrome, no nav, no cards, no panels — the only
furniture is the wordmark, six short lines, and the address.

Every layer is CSS/SVG, generated at build time — no photography, no stock
imagery, nothing that would date or cheapen the page.

## Typography

* **Space Grotesk 300** — the wordmark. Lowercase, wide tracking (0.28em),
  89.6 px on desktop / 38.4 px on mobile, measuring 624 px / 268 px of the
  frame. A grotesque with real character (distinct `g`, `a`, `e`) and
  enough technical precision to sit next to the philosophy of the brand. The
  tracking is the point: the mark is a label, not a headline.
* **Instrument Serif, italic** — the voice. The five lines that hint at the
  work are set in a high-contrast display serif: literary, slightly
  irrational, and the opposite of the mark's engineered voice. Italic only.
* One more voice for the closing line, **Instrument Serif roman** — the
  philosophy shifts from lyric to statement.
* Space Grotesk 400 at 12.5 px for the status line and the address — small,
  tracked, functional, and never louder than the display type.

Deliberately avoided: a second accent colour for type, uppercase eyebrows
above every heading, middle-dot meta strings, and a monospace face for
"technical" labels. The type hierarchy is carried by size, weight, family and
tracking alone.

## Palette

| token | hex | role |
|---|---|---|
| abyss | `#05060f` | page base, deepest sky |
| night | `#0a0e26` | mid sky |
| haze | `#2b3a73` | aurora, cloud body |
| ember | `#e8b27a` | the single warm light and the ridge rim |
| bone | `#edeef6` | primary type |
| slate | `#7c85ad` → `#b2bbdf` | secondary type (brightened for contrast) |

One warm accent in a cold field. The warm hue appears in exactly two places —
the light on the horizon and the rim on the summit — so it reads as *light*,
not as *decoration*. Everything else is a blue-black range; the scene's mean
luminance is ~40/255, so the type is never in competition with the background.

## Composition

* The content column is bounded and centred: `min(1120px, 100% - 2 * frame-gap)`,
  with two 1 px hairlines marking its edges. The environment frames it on all
  sides — never a wall to wall of UI.
* Content sits in the upper-middle of the open sky, clear of the horizon band;
  the horizon is at roughly 55 % of the viewport.
* On mobile (405 px) the column is 369 px wide with 24 px inner padding; the
  wordmark sits at 66 % of the screen width. On desktop the column is 1120 px
  with 976 px of content inside it.
* The ridge silhouette peaks slightly right of centre so the composition is not
  symmetrical-dead; the light sits dead centre so the eye has one anchor.

## Motion

Three things, and nothing else:

1. **One load sequence.** On first paint the wordmark, the status line and the
   scroll thread resolve in order — opacity, a 18 px rise, a 7 px blur easing
   out over 1.15 s with 140 ms staggers. One orchestrated moment.
2. **Scroll reveal.** Each line resolves as it enters the viewport, once, then
   never again.
3. **Parallax.** The star field, aurora, glow, cloud sea and ridge travel at
   different rates against the scroll. The travel is **capped at 1200 px**, so
   after the first two screens the world holds still and keeps framing the
   content instead of sliding out of shot.

Motion answers the page, not the visitor: nothing moves until you scroll.
`prefers-reduced-motion: reduce` disables the reveals (content renders
immediately), the twinkle, the scroll thread and all parallax.

## The copy

Five lines hint at five bodies of work without naming, describing or listing
anything: power returned to the asker; levers instead of fences; a deck that
keeps its own score; five names before the light; a world that answers. The
closing line carries the philosophy — *Bigger. Better. Under control.* — once,
quietly, at the end, and nowhere else.

## What I rejected

* A cream/serif/terracotta editorial look — the obvious "designed" reflex.
* A near-black page with one acid-green accent — the other reflex.
* A SaaS-card kit of five boxes: five teasers, five identical rounded cards.
* A navbar, a footer with columns, a scroll progress bar, section rules.
* Photographic hero imagery: a stock mountain photo would have made this a
  template, and a rendered one would have fought the type.

## Texture

A single SVG fractal-noise layer at 5.5 % opacity in soft-light over the whole
scene, so the gradients and the blurred cloud edges keep a little grain
instead of banding on an OLED panel. The favicon repeats the idea in miniature:
a hairline summit triangle over a warm horizon line.
