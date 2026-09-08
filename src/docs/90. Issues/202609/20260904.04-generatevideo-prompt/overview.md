---
title: "Learning Hub — two-minute video: storytelling and Wan prompt kit"
author: "Dario Airoldi"
date: "2026-09-08"
categories: [learning-hub, video, storytelling, wan, comfyui, davinci-resolve, hackathon]
description: "A production-ready 2-minute Learning Hub film with an emotional arc, timed voiceover, free local Wan 2.2 shot kit, and DaVinci Resolve assembly."
---

# Learning Hub — two-minute video: storytelling and Wan prompt kit

This page is the **production kit** for a two-minute film that sells the *value* of the Learning Hub, not its
feature list. It contains the story, the timed script, the Wan prompts, the real-asset plan, and the
DaVinci Resolve assembly notes.

The story is a compression of the canonical walkthrough
[The thing you didn't know to look for](../../../../../06.00-idea/00.00-learning-hub/00-learning-hub/01-what-it-feels-like.md),
and every claim it makes is already carried by the
[hackathon submission description](../20260805.01-learn-deck/overview.md).

## 📋 Table of contents

- [🎯 What the film has to do](#-what-the-film-has-to-do)
- [🧭 The storytelling](#-the-storytelling)
- [🎬 The two-minute script](#-the-two-minute-script)
- [🎨 The visual system](#-the-visual-system)
- [🆓 Engine recommendation](#-engine-recommendation)
- [🤖 The Wan prompt kit](#-the-wan-prompt-kit)
- [🖥️ What the model must never generate](#️-what-the-model-must-never-generate)
- [🎞️ DaVinci Resolve assembly](#️-davinci-resolve-assembly)
- [🔊 Voice and sound](#-voice-and-sound)
- [🧪 The no-generated-video fallback cut](#-the-no-generated-video-fallback-cut)
- [✅ Production checklist](#-production-checklist)
- [📚 References](#-references)

---

## 🎯 What the film has to do

| Question | Answer |
|---|---|
| **Audience** | Hackathon judges, engineers, and anyone who has ever saved a recording and never opened it again |
| **Running time** | 2:00 exactly |
| **The one thing to land** | **The pause.** The system detects, assesses and proposes — then *stops and waits for you* |
| **The closing line** | *Own the loop, and the knowledge compounds* |
| **What we must not do** | Narrate an architecture. Nobody feels a block diagram |

The emotional bet is simple: **lead with loss, not with capability**. Everyone watching has already lost
something they paid attention for. Name that loss in the first fifteen seconds and the rest of the film is
received as relief rather than as a pitch.

---

## 🧭 The storytelling

### Why this arc

The submission lists seven problems. A film can carry **three**, and only if they are felt rather than
explained. The three that survive compression are the three that are personal:

1. **You consumed it once and lost it** — the ninety-minute session watched exactly once.
2. **It went wrong while you weren't looking** — nothing broke, nothing alerted, the page still renders.
3. **You cannot search for what you don't know** — the most expensive gap has no name yet.

Everything else — the autonomy gradient, the four streams, the cost tiers, the MCP server — is *how* it is
solved. The film shows one consequence of the solution and trusts the deck to carry the rest.

### The metaphor: light in a dark archive

One controlling image, used from first frame to last, so ten separately generated clips read as one film.

| Element | Means |
|---|---|
| **A page of light** | One piece of knowledge |
| **The light draining out of it** | A claim quietly stopping being true |
| **A vast dark archive** | Everything you saved and never developed |
| **A lantern in the dark** | Search — it only lights what you already point it at |
| **Filaments connecting pages** | Knowledge developed, not stored |
| **A void in the lattice** | The surfaced gap — the question you didn't know to ask |
| **A hand that hovers, holds, then touches** | Governance. The pause between *propose* and *execute* |

The metaphor is deliberately abstract. It keeps the generated footage free of the two things video models render
worst — **readable text** and **human faces** — and it leaves the literal product demonstration to real
screen capture, where it is credible.

### The six acts

| # | Act | Time | Emotion | Footage |
|---|---|---|---|---|
| 1 | **You were there** | 0:00–0:22 | Loss | Wan |
| 2 | **Nothing tells you** | 0:22–0:42 | Unease | Wan |
| 3 | **The thing you didn't know to look for** | 0:42–0:58 | Recognition | Wan |
| 4 | **So we built a loop** | 0:58–1:26 | Relief, then wonder | **Real product** + Wan |
| 5 | **The pause** | 1:26–1:48 | Trust | **Real product** + Wan |
| 6 | **Own the loop** | 1:48–2:00 | Aspiration | Wan + end card |

Act 4 is where the film earns the right to be believed, so it is the only act built on real footage: the live
site, a real article analysis, and the two workflow diagrams. Acts 1–3 and 6 are pure atmosphere. Act 5 is
the payload, and it is deliberately the quietest twenty seconds in the film.

---

## 🎬 The two-minute script

`VO` = voiceover. `TEXT` = kinetic typography added in Resolve, never generated by the video model. `SRC` = footage source.

| Time | VO | TEXT | SRC |
|---|---|---|---|
| 0:00–0:07 | *(silence — room tone only)* | — | `S01` empty auditorium |
| 0:07–0:12 | "You were there." | — | `S01` |
| 0:12–0:17 | "You took the notes. You saved the recording." | — | `S02` falling page |
| 0:17–0:22 | "Ninety minutes of someone's best thinking — watched once. And then nothing." | — | `S02` |
| 0:22–0:29 | "In May you wrote it down, and you were right." | — | `S03` archive rows |
| 0:29–0:34 | "By August you were not." | — | `S03` |
| 0:34–0:42 | "Nothing broke. The page still loads. Nobody files a bug against a sentence that quietly stopped being true." | **it ages silently** | `S04` draining page |
| 0:42–0:50 | "And the most expensive thing you don't know…" | — | `S05` lantern |
| 0:50–0:58 | "…is the thing you never thought to search for." | **you can't search for what you don't know** | `S05` |
| 0:58–1:03 | "So we stopped filing information." | — | `S06` igniting filament |
| 1:03–1:07 | "And built a loop." | **Learning Hub** | `S07` → first product frame |
| 1:07–1:14 | "It gathers from anywhere you decide — feeds, papers, conferences, a recording that never left your own drive." | — | **Real:** live site nav + events pipeline |
| 1:14–1:20 | "It verifies. It connects. It argues back." | **gather · keep · enrich** | **Real:** article analysis page |
| 1:20–1:26 | "And it reads what you already know, to hand you back the hole in the shape." | — | `S08` lattice forms |
| 1:26–1:31 | "The question you didn't know to ask." | — | `S09` the void |
| 1:31–1:37 | "Three months later, a claim stops being true." | — | `S10` node cools |
| 1:37–1:43 | "The Hub notices. Checks the sources. Writes the correction." | — | **Real:** freshness-proposal diagram |
| 1:43–1:48 | "And then it stops." *(2-second hold, no music)* | **awaiting your approval** | `S11` the hand, hovering |
| 1:48–1:52 | "Because the judgement was never the machine's to make." | — | `S11` the touch, light floods |
| 1:52–1:57 | "Your sources. Your rules. Your knowledge." | — | `S12` rise |
| 1:57–2:00 | "Own the loop — and it compounds." | **Learning Hub** + URL | End card |

**Word count:** ~215 words over 2:00 — roughly 108 wpm, which is the slow, confident cadence this story needs.
Resist the urge to add a sentence; the silences are doing work.

### The three moments that must not be rushed

1. **0:00–0:07** — seven seconds of an empty auditorium before a single word. This buys the audience's attention.
2. **1:43–1:45** — the two-second hold on the hovering hand with the music dropped out entirely. This is the thesis.
3. **1:57–2:00** — the end card sits in silence. No music sting.

---

## 🎨 The visual system

Lock these values before generating anything. Consistency across separately generated clips comes from
repeating the same style suffix and exclusion sentence *verbatim*, not from hoping.

### Palette

Taken from the [architecture diagram](../../../../../06.00-idea/00.00-learning-hub/00-learning-hub/images/001.01-learning-hub-architecture.png)
so the film and the deck are visibly the same product.

| Role | Colour | Hex | Where |
|---|---|---|---|
| Ground / shadow | Midnight navy | `#0F1B33` | Every frame |
| Primary accent | Teal | `#2DD4BF` | Connections, the turn, the lattice |
| Loop — prompt engineering | Magenta | `#E8447F` | Rim light, source ribbons |
| Loop — context | Green | `#3FA45B` | Source ribbons |
| Loop — articles | Amber | `#F5A524` | Live pages, the surfaced gap, the lantern |
| Dead knowledge | Cold grey | `#8A93A3` | Only ever used for staleness |

**Rule:** amber is *alive*, grey is *stale*, teal is *connected*. Never break that grammar — the audience
learns it in Act 2 and reads Act 5 with it.

### Camera and lens

- Anamorphic feel, shallow depth of field, 24fps cadence.
- Movement is **slow and deliberate** — dolly, crane, orbit. No handheld, no whip pans, no drone-swoop.
- Every shot has exactly **one** move. Two moves in a generated clip reads as chaos.

### Motion motifs

| Motif | Read |
|---|---|
| Light **draining** outward from a centre | Decay |
| Light **racing** along a line | Discovery |
| Filaments **snapping** into place | Connection |
| Everything **freezing** | Governance |

---

## 🆓 Engine recommendation

### Recommended Wan web settings

For the Wan web interface shown in the captures, use this as the **default production preset**:

| Control | Setting | Why |
|---|---|---|
| Model | **Wan 3.0** | Use the current model exposed by the web application |
| Function | **Omni** | Best default for independent text-directed atmospheric shots |
| Resolution | **720p** | Enough for abstract imagery, dissolves and a 1080p Resolve timeline; 1080p is unnecessary |
| Aspect ratio | **16:9** | Matches the final film and avoids unpredictable Smart Ratio framing |
| Duration | **Custom Duration — 5s** | Short enough for reliable motion and matches the shot design |
| Audio | **Off** | Voiceover, music and sound design are controlled and mixed in Resolve |

Use **480p** only for prompt and composition tests. Render the selected seed once at **720p** for the edit.
This film depends on colour, silhouette and motion rather than fine texture, so 1080p would spend extra credits
without materially improving the story. If a 720p render is already clean, upscale it on the Resolve timeline
instead of regenerating it.

Do not use **Smart Ratio** or **Smart Duration** for this project. Fixed 16:9 framing makes shots easier to
intercut, and fixed five-second clips keep the generated action aligned with the timed voiceover.

### Function selection by shot

| Function | Use it for | Shots | Guidance |
|---|---|---|---|
| **Omni** | Creating an independent shot from the prompt | `S01`–`S07`, `S12` | This is the default; keep one action and one camera move per clip |
| **Reference** | Preserving the established lattice, palette and page shapes | `S08`, `S09`, `S10`, `S11A` | Upload the best clean lattice frame from `S08` and reuse it as the visual reference |
| **First&Last Frame** | Controlling an exact visual transition | `S11B` | First frame: hovering finger; last frame: illuminated lattice after approval |
| **Edit** | Repairing one otherwise successful clip | Optional | Use only for a narrow correction such as removing an unwanted object; do not redesign the shot here |
| **Transfer** | Borrowing motion from another video | None | Unnecessary for this abstract story and likely to add inconsistency |

The **First&Last Frame** function is especially valuable for `S11B`. It guarantees that the approval action
starts at the held hover frame and ends with the lattice illuminated. The two-second governance pause itself
still comes from a freeze-frame in Resolve between `S11A` and `S11B`; do not ask the model to time that silence.

### Genuinely free local fallback

Use **Wan 2.2 TI2V-5B locally through ComfyUI**. The model and inference code are Apache 2.0, commercial use
is allowed, and the same model supports both text-to-video and image-to-video. ComfyUI's official guide says
the 5B workflow fits about **8 GB VRAM with native offloading**. Local generation has no per-clip fee, account
quota, service dependency, or expiring download link; the actual costs are the model download, storage,
electricity, and render time.

| Available hardware | Recommended path |
|---|---|
| NVIDIA GPU with 8–12 GB VRAM | Wan 2.2 TI2V-5B in ComfyUI; draft at 832×480, final at 1280×704 |
| NVIDIA GPU with 24 GB VRAM | The same 5B workflow at 1280×704 with less offloading; optionally test the 14B FP8 workflows |
| Less than 8 GB VRAM or no supported GPU | Build the Fusion fallback first, or use a hosted ComfyUI/Wan provider with a free trial; "free" hosted quotas are temporary and should not be the production plan |

**Why Wan rather than LTX-Video:** LTX is a good fast-preview alternative and supports longer generations,
but its model weights use a separate Open Weights licence. Wan 2.2 has the simpler Apache 2.0 position, a
current native ComfyUI template, strong cinematic controls, and an official 5B path aimed at consumer GPUs.

### One-time ComfyUI setup

1. Install or update [ComfyUI](https://www.comfy.org/download).
2. In **Workflow templates**, open **Wan 2.2 5B Video Generation**.
3. Let ComfyUI download the packaged model files, or place them manually as documented:
  `wan2.2_ti2v_5B_fp16.safetensors`, `wan2.2_vae.safetensors`, and
  `umt5_xxl_fp8_e4m3fn_scaled.safetensors`.
4. Set `width: 832`, `height: 480`, `length: 121`, and `fps: 24` for drafts.
5. Set `width: 1280`, `height: 704`, `length: 121`, and `fps: 24` for selected finals.
6. Keep the seed fixed while changing wording. Change the seed only after the composition is right.

At 24 fps, 121 frames yield about **five seconds**. Generate short, controlled clips and edit them into the
two-minute film; do not ask one local diffusion generation to carry a complete act.

---

## 🤖 The Wan prompt kit

### How Wan shapes the plan

| Constraint | Consequence for this film |
|---|---|
| TI2V-5B is strongest as a short 720-class generation | Every generated shot is 121 frames, about five seconds at 24 fps |
| Native output is 1280×704 rather than 1920×1080 | Upscale in Resolve, then crop the small horizontal excess to 16:9 |
| Image-to-video and text-to-video use the same model | Generate with text first; turn the best first frame into an image reference for related shots |
| Local inference is slower than playback | Draft at 832×480; render only approved seeds at 1280×704 |
| Separate clips can drift in style | Reuse the exact style suffix, exclusion sentence, palette, and reference image |
| Typography and UI remain unreliable | Generate no text or interfaces; add typography and real product captures in Resolve |

### What to paste into Wan web

Wan web gives you one **main prompt box**. Build the content of that box in this order:

1. Copy the shot prompt from `S01`, `S02`, and so on.
2. Replace `[POSITIVE STYLE SUFFIX]` with the complete positive style suffix below.
3. Add the web exclusion sentence below as the final sentence.

Do **not** paste the words `[POSITIVE STYLE SUFFIX]`; they are a placeholder for the reusable text. Do not
paste the comma-separated ComfyUI negative prompt into Wan's main prompt box.

For example, the final text entered for `S01` is:

```text
Wide static shot with a very slow dolly push down the centre aisle of an enormous empty conference
auditorium, moments after everyone has left. A thousand empty seats fall away into shadow. The stage is
bare and washed by a single hard teal top light. One forgotten projector beam still cuts across the room
and lands on nothing; dust drifts slowly through it. The room is completely still.

Cinematic photoreal CGI, anamorphic lens character, shallow depth of field, one slow deliberate camera
move, heavy volumetric haze, deep midnight-navy darkness illuminated by practical emissive teal, magenta,
warm amber and cold-grey light. Fine dust motes, restrained bloom, gentle film grain, high dynamic range,
stable composition, quiet patient pacing, premium technology documentary.

The frame contains no readable text, letters, numbers, captions, signage, logos, watermarks, screens,
interfaces or visible human faces. Keep the geometry stable and the movement smooth, slow and continuous.
```

### The positive style suffix

Paste this **verbatim** at the end of every positive prompt.

```text
Cinematic photoreal CGI, anamorphic lens character, shallow depth of field, one slow deliberate
camera move, heavy volumetric haze, deep midnight-navy darkness illuminated by practical emissive
teal, magenta, warm amber and cold-grey light. Fine dust motes, restrained bloom, gentle film grain,
high dynamic range, stable composition, quiet patient pacing, premium technology documentary.
```

### The Wan web exclusion sentence

Wan web does not expose the ComfyUI node named `CLIP Text Encoder`. Add this natural-language sentence at
the end of the **same main prompt box**, after the positive style suffix:

```text
The frame contains no readable text, letters, numbers, captions, signage, logos, watermarks, screens,
interfaces or visible human faces. Keep the geometry stable and the movement smooth, slow and continuous.
```

This sentence reduces common failures, but generation remains probabilistic. Reject any take that contains
readable pseudo-text, malformed hands, flicker or unstable geometry instead of trying to repair every defect.

### The ComfyUI-only negative prompt

`CLIP Text Encoder` is a **node inside ComfyUI's local Wan workflow**. The template contains two text-encoding
nodes: one feeds the positive conditioning and one feeds the negative conditioning. Only when using that
local workflow, paste the following list into the text field of the node connected to **negative** conditioning:

```text
text, letters, words, numbers, captions, subtitles, signage, logo, watermark, screen, monitor,
user interface, dashboard, diagram, human face, visible eyes, portrait, extra fingers, malformed
hand, duplicated objects, warped geometry, low resolution, blur, compression artifacts, flicker,
jitter, camera shake, sudden camera movement, fast motion, jump cut, oversaturated neon, cartoon,
anime, cheerful advertising, stock footage
```

If you are using Wan's website, **skip this ComfyUI list entirely**. The web exclusion sentence above is its
replacement.

### The shots

Twelve prompts produce five-second source clips. The timeline obtains longer contemplative beats by using
two takes, slowing simple motion to 80%, and holding a clean first or last frame. Never slow a clip containing
complex object motion; optical-flow artifacts are more distracting than a deliberate still-frame hold.

#### S01 — you were there · 5s source, 12s timeline

```text
Wide static shot with a very slow dolly push down the centre aisle of an enormous empty conference
auditorium, moments after everyone has left. A thousand empty seats fall away into shadow. The stage is
bare and washed by a single hard teal top light. One forgotten projector beam still cuts across the room
and lands on nothing; dust drifts slowly through it. The room is completely still.
[POSITIVE STYLE SUFFIX]
```

#### S02 — watched once · 5s source, 10s timeline

```text
Medium low-angle shot in total darkness. A single sheet of pure warm white light, the size and proportion
of a page, hovers at waist height and is the only light source in frame. It tips, and falls slowly through
the air like paper sinking through water, turning once. The instant it settles on the black floor of a vast
unseen hall, its glow drains away to a dead cold grey and the frame goes almost entirely dark.
[POSITIVE STYLE SUFFIX]
```

#### S03 — the archive · two 5s takes, 12s timeline

```text
Slow lateral tracking shot gliding right past endless rows of glowing pages of light suspended in mid-air
in a vast dark hall, receding into haze until they are just points. Most glow a living warm amber. As the
camera passes, a few of them — one near, one far, one at the very edge of frame — quietly cool to dead grey.
Nothing reacts. The pages beside them keep glowing exactly as before.
[POSITIVE STYLE SUFFIX]
```

#### S04 — it still loads · 5s source, 8s timeline

```text
Static macro close-up of one suspended page of light seen at a slight angle, its surface rippling faintly
like a sheet of liquid. From its centre, the light drains outward in one slow expanding ring until only a
thin luminous border remains, still perfectly intact, completely hollow and cold inside. Dust hangs
motionless in the surrounding blackness.
[POSITIVE STYLE SUFFIX]
```

#### S05 — the lantern · two 5s takes, 16s timeline

```text
Wide shot from high behind a lone figure seen only in silhouette from the back, standing at the centre of an
immense pitch-black space and holding a small warm amber lantern at their side. The lantern lights a small
circle of floor around them and nothing else. The camera cranes slowly upward and backward to reveal that
the darkness beyond that circle is filled with enormous unlit structures the figure cannot see.
[POSITIVE STYLE SUFFIX]
```

#### S06 — the turn · 5s source, 5s timeline

```text
Low fast lateral tracking shot skimming just above a wet black mirror-like floor in darkness. A single
thread of brilliant teal light ignites along a seam in the floor and races away from camera into the dark,
branching once, then again, then again, spreading into a root system of light with strong bloom and clean
reflections beneath it.
[POSITIVE STYLE SUFFIX]
```

#### S07 — the sources arrive · 5s source, 4s timeline

```text
Wide shot with a slow crane upward in a dark hazy void. Five distinct ribbons of light — teal, magenta, warm
amber, deep green and pale blue — enter from far outside the frame at different speeds and angles, curve
toward a single point at the centre, braid around one another, and resolve into one steady vertical column
of light. The haze catches every beam.
[POSITIVE STYLE SUFFIX]
```

#### S08 — the lattice forms · 5s source, 6s timeline

```text
Slow orbiting camera arc around a vast dark hall. Hundreds of suspended warm white pages of light lift out
of their rows and arrange themselves in mid-air into an enormous three-dimensional lattice. Fine teal
filaments snap into place between them as each page finds its neighbours, until the whole structure is one
connected constellation breathing gently. Soft magenta rim light from below.
[POSITIVE STYLE SUFFIX]
```

#### S09 — the gap · 5s source, 5s timeline

```text
Slow centred push-in toward a vast luminous lattice of connected pages of light floating in darkness. At its
heart is a hollow void in the exact negative shape of a single missing piece. The edges of the void begin to
glow hot amber, and the surrounding teal filaments lean and stretch toward it, as though the structure is
pointing at what it is missing.
[POSITIVE STYLE SUFFIX]
```

#### S10 — the claim goes stale · 5s source, 6s timeline

```text
Static macro shot with very shallow focus on one warm amber node deep inside a luminous lattice, filaments
running softly out of focus in every direction. The node flickers twice and cools to grey. Immediately
beside it a new node crystallises out of light and drifting dust, cool white and sharp, joined to the grey
one by a single bright filament. The old node is not removed.
[POSITIVE STYLE SUFFIX]
```

#### S11 — the pause · two 5s clips, 9s timeline

**The most important render in the film.** Generate this one many times and choose ruthlessly; the hold has
to feel like restraint, not like a stalled clip.

**S11A — hover:**

```text
Medium static shot of an enormous luminous lattice frozen completely mid-motion, every filament held in
tension, nothing moving at all. A single human hand and forearm enter very slowly from the bottom of frame,
then stop with one fingertip hovering just short of one bright new node. Only the hand and forearm are
visible. The camera and lattice remain perfectly still.
[POSITIVE STYLE SUFFIX]
```

Export the clean final frame from `S11A` and use it as the image input for `S11B`.

**S11B — touch:**

```text
The shot begins from the supplied still frame: a fingertip hovers just short of one bright node in a frozen
luminous lattice. The fingertip makes one small deliberate forward movement and touches the node. At contact,
a single smooth wave of teal and warm amber light travels outward through every filament of the structure.
The camera remains completely static. Only the fingertip and the wave of light move.
[POSITIVE STYLE SUFFIX]
```

#### S12 — it compounds · 5s source, 5s timeline

```text
Continuous vertical crane shot rising through an immense lattice of connected lights that extends in every
direction into haze. As the camera climbs, thousands of new filaments ignite below and behind it. The camera
breaks out through the top of the dark hall into open air and settles, slowing, on a clean empty horizon at
the first light of dawn, the structure still faintly glowing far below.
[POSITIVE STYLE SUFFIX]
```

### Rendering procedure

For each shot, save the prompt, function and generation identifier in the filename or Resolve clip metadata.

| Pass | Settings | Decision |
|---|---|---|
| Composition draft | Omni, 480p, 16:9, 5s, audio off | Does the frame communicate the metaphor? |
| Motion draft | Same settings, revised motion sentence only | Is there exactly one clean camera or subject move? |
| Final | Same prompt and function at 720p | Is it stable enough to upscale and cut? |
| Related shot | Reference at 720p using the chosen lattice still | Does it preserve the palette and geometry? |
| Approval transition | First&Last Frame at 720p | Does the touch travel cleanly from hover to illuminated lattice? |

Generate up to three drafts per prompt, then render only the selected composition at 720p. Choose by
**composition first, motion second, detail third**. A beautiful frame with confused motion will not survive
the edit.

For the local ComfyUI fallback, the equivalent draft and final settings remain 832×480 and 1280×704,
respectively, with 121 frames at 24 fps.

### Timeline extension map

| Shot | How to fill the longer timeline beat |
|---|---|
| `S01` | Use one 5s take at 80%, then hold its clean final frame for 5.75s under room tone |
| `S02` | Use the 5s fall at 80%, then hold the dark final frame through the end of the sentence |
| `S03` | Generate near and wide takes; dissolve between them, then hold the second take's final frame |
| `S04` | Play at 80% and hold the intact grey border for the last 1.75s |
| `S05` | Generate ground-level and high-crane takes; bridge them with a 16-frame dissolve and two still holds |
| `S11` | Generate **hover** and **touch** as separate clips. Hold the final frame of hover for two silent seconds, then hard-cut to touch |

For `S11`, separating hover from touch is essential. A five-second model asked to enter, hover, pause, touch,
and flood the frame will compress or omit the pause — precisely the moment the film exists to communicate.

### Optional image-reference palette lock

Create or export a 16:9 still containing only the navy field, teal filaments, amber pages, and magenta rim
light. Upload it to **Reference** for the related lattice shots. Use the winning `S11A` final frame as the
first frame of `S11B`. This small chain is more reliable than trying to preserve style with prose alone.

---

## 🖥️ What the model must never generate

Generated footage carries the *feeling*. Real footage carries the *proof*. Mixing the two is the whole trick,
and the boundary is not negotiable: **anything with text, UI or a diagram in it is captured, never prompted.**

| Beat | Real asset | How to animate it in Resolve |
|---|---|---|
| 1:07–1:10 | Live site navigation — the sidebar filling with governed articles | Screen record at 3840×2160, slow-scroll the sidebar, then a 1.2× Fusion push-in |
| 1:10–1:14 | [Event pipeline diagram](../20260805.01-learn-deck/images/events-ingestion.svg) | Reveal the five columns left-to-right on a 0.4s stagger; arrows wipe on |
| 1:14–1:20 | [Live article analysis](../20260805.01-learn-deck/images/001.01-learn-site.png) | Slow vertical scroll behind a 30% navy scrim so the VO stays legible |
| 1:20–1:26 | [Architecture diagram](../../../../../06.00-idea/00.00-learning-hub/00-learning-hub/images/001.01-learning-hub-architecture.png) | Build the three bands bottom-to-top, then light the three coloured loop arrows in sequence |
| 1:37–1:43 | [Freshness proposal workflow](../20260805.01-learn-deck/images/freshness-proposal-v2.svg) | Reveal Detect → Assess → Propose left-to-right, then **stop hard before the decide gate** |

That last row is the edit that makes the film work. The diagram already separates a thick green autonomous
route from a thin red human route — cut on the gate, hold on black for two frames, and drop into `S11`.

**Capture hygiene:** every screen recording must be checked for in-frame disclosure before it is used —
address bar, window title, browser profile, bookmarks bar, notifications. Record in a clean profile with a
full-screen window and no chrome, or crop the top strip out entirely.

---

## 🎞️ DaVinci Resolve assembly

### Timeline

Project at **1920×1080, 24fps**, colour science DaVinci YRGB Color Managed, timeline colour space Rec.709 Gamma 2.4.

| Track | Content |
|---|---|
| V5 | End card and lower thirds |
| V4 | Kinetic typography (Text+ in Fusion) |
| V3 | Scrims and vignettes — a 25–35% navy gradient under every text moment |
| V2 | Real product footage and animated diagrams |
| V1 | Wan 2.2 footage |
| A1 | Voiceover |
| A2 | Music bed |
| A3 | Sound design and risers |

### Typography

- One typeface, two weights. Set text in **sentence case**, never all-caps — the film's tone is quiet.
- Text is **teal `#2DD4BF` on navy**, except `awaiting your approval`, which is **amber `#F5A524`**. That is
  the only amber text in the film, and it lands on the one moment that matters.
- Animate with opacity and a 6-pixel vertical rise over 12 frames. No slides, no bounces, no glow.
- Check every text-over-image moment for at least **4.5:1** contrast against the brightest pixel behind it.

### Cutting

- Acts 1–3: long takes, cut on the light change rather than on the beat.
- The turn at 0:58: cut **on** the filament ignition — the only hard cut in the film.
- Act 4: quicker, 3–5 second cuts, to signal that the system is working.
- Act 5: back to long takes. The hold at 1:43 is a single uninterrupted shot.
- Transitions: cross-dissolves at 16 frames between generated shots, hard cuts into and out of real footage.

### Grade

1. Balance every Wan clip to the same navy floor — lift the shadows to roughly `#0F1B33`, not to black.
2. Push a **teal/amber split-tone** with the Color Warper: shadows toward teal, highlights toward amber.
3. Grade the real screen recordings *toward* the generated footage, not the reverse — a 10–15% navy tint over the
   captures is usually enough to make the cut feel intentional.
4. Add a matched grain overlay across the whole timeline so the generated and captured material share texture.
5. Finish with a soft 15% vignette.

### Delivery

Export `H.264, 1920×1080, 24fps, 20 Mb/s, AAC 320 kb/s` as the master, plus a 1080×1920 vertical reframe for
social. For the vertical version, re-cut rather than crop — Acts 1, 3, 5 and 6 reframe cleanly; Act 4's
diagrams do not, and need to be re-laid-out vertically.

### Asset naming

Everything lands in `asset/` beside this page:

```text
asset/
  wan/      S01-auditorium-seed-0001.mp4, S02-falling-page-seed-0001.mp4, …
  stills/   S11A-hover-final-frame.png, palette-reference.png
  capture/  live-site-nav.mov, article-analysis.mov
  audio/    vo-final.wav, music-bed.wav
  export/   learning-hub-2min-master.mp4
```

---

## 🔊 Voice and sound

**Voice.** One narrator, close-mic'd, warm and conversational — someone telling you something they worked out
rather than someone selling. No smile in the voice. Record the whole script twice: once at conversational
pace and once 15% slower, and cut between the two.

**Music.** Use a licensed track only; generate no music with the video model, and never lift a commercial track. The shape
the film needs:

| Time | Music |
|---|---|
| 0:00–0:07 | Nothing. Room tone only |
| 0:07–0:56 | Single sustained low drone, almost sub-audible, slowly rising |
| 0:56–1:03 | The lift — one clean chord change on the filament ignition |
| 1:03–1:41 | Warm rhythmic pulse, quiet under the VO |
| 1:41–1:45 | **Full stop.** Silence under the hold |
| 1:45–1:57 | Return, resolved and open |
| 1:57–2:00 | Decay to silence under the end card |

**Sound design.** Three cues, no more: a soft low *thud* when the page lands at 0:19, a rising filament *hiss*
at 0:58, and a single deep *bloom* on the touch at 1:45. Everything else is silence and drone.

**Accessibility.** Ship burned-in-optional SRT captions built from the script table, and make sure no
information exists only in audio — every VO line that carries a claim has a matching visual.

---

## 🧪 The no-generated-video fallback cut

If the generated footage does not hold together, the film still exists. Cut it entirely from real assets plus
Fusion motion graphics:

- **Acts 1–3** become the architecture diagram deconstructed — the bands drawn, then progressively greyed out,
  with the connections severed one at a time. Cold, silent, and honest.
- **Act 4** is unchanged; it was always real footage.
- **Act 5** is the freshness-proposal diagram animated through Detect → Assess → Propose, then frozen on the
  gate with the amber `awaiting your approval` card.
- **Act 6** is the architecture diagram rebuilt in reverse, connections lighting up one by one.

This version is less emotional and more credible. For a technical judging panel it may well be the stronger
cut — build the fallback first, then decide whether generated footage improves it.

---

## ✅ Production checklist

- Lock the script and record a scratch VO **before** rendering anything — the edit is cut to the voice, and the voice determines every shot duration. (🟡 todo)
- Set Wan to **Omni, 480p, 16:9, custom 5s, audio off** for draft generation. (🟡 todo)
- Generate up to three drafts per prompt and render only selected compositions at 720p. (🟡 todo)
- Use **Reference** with the chosen lattice still for `S08` through `S11A`. (🟡 todo)
- Generate `S11A`, export its best final frame, then use **First&Last Frame** for `S11B`. (🟡 todo)
- Store selected outputs under `asset/wan/`; keep generation identifiers in their filenames or Resolve metadata. (🟡 todo)
- Capture the live-site recordings in a clean browser profile, no chrome, no bookmarks bar, no notifications. (🟡 todo)
- Review every capture for in-frame disclosure before it enters the timeline. (🟡 todo)
- Confirm no generated frame contains readable text, a logo, or a recognisable face. (🟡 todo)
- Confirm the music is licensed for the intended distribution. (🟡 todo)
- Verify 4.5:1 contrast on every text-over-image moment. (🟡 todo)
- Export the master and the vertical reframe; write both to `asset/export/`. (🟡 todo)
- Watch it once with the sound off. If the story still reads, the film is finished. (🟡 todo)

---

## 📚 References

### Internal references

- [Learning Hub — hackathon submission description](../20260805.01-learn-deck/overview.md) — the claims this film compresses, and the claim ledger that bounds them.
- [The thing you didn't know to look for](../../../../../06.00-idea/00.00-learning-hub/00-learning-hub/01-what-it-feels-like.md) — the five-beat walkthrough this arc is derived from.
- [Learning Hub: vision, strategy, implementation](../../../../../06.00-idea/00.00-learning-hub/00-learning-hub/00-learning-hub.md) — the canonical definition and the five-move cycle.
- [Architecture: one system in three layers](../../../../../06.00-idea/00.00-learning-hub/00-learning-hub/02-architecture.md) — the diagram animated in Act 4.
- [Own your learning loop](../../../../../06.00-idea/00.00-learning-hub/05-own-your-learning-loop.md) — the closing line's argument.

### External sources

**[Wan 2.2](https://github.com/Wan-Video/Wan2.2)** 📗 [Verified Community]  
The official model repository documents the Apache 2.0 licence, 5B and 14B variants, text-to-video and
image-to-video support, 720p output, and the consumer-GPU inference path. It is the authority for model
capabilities and licence terms used in this production kit.

**[Wan 2.2 native workflow for ComfyUI](https://docs.comfy.org/tutorials/video/wan/wan2_2)** 📗 [Verified Community]  
ComfyUI's official workflow guide provides the native template, exact model filenames and locations,
text-to-video and image-to-video node settings, and the approximately 8 GB VRAM guidance for the 5B model.

**[LTX-Video](https://github.com/Lightricks/LTX-Video)** 📗 [Verified Community]  
The official alternative considered for this project. LTX-Video offers fast previews and longer generation,
but uses model-specific Open Weights terms; review the exact checkpoint licence before distribution.

**[DaVinci Resolve support and manuals](https://www.blackmagicdesign.com/support/family/davinci-resolve-and-fusion)** 📘 [Official]  
Reference manuals for the edit, Fusion, colour and Fairlight pages used in the assembly section — colour
management setup, the Color Warper, and delivery presets.

<!--
validations:
  grammar: {status: "not_run", last_run: null}
  readability: {status: "not_run", last_run: null}
  structure: {status: "not_run", last_run: null}
  references: {status: "not_run", last_run: null}

article_metadata:
  filename: "overview.md"
  created: "2026-09-07"
  content_type: "work-item"
  subject: "learning-hub-video"
-->
