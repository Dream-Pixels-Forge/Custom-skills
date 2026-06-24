---
name: kling-prompting
description: Expert skill for writing Kling 3.0 / Kling 3.0 Omni video prompts — text-to-video, image-to-video, native multi-shot (up to 6 shots / 15s), multi-character dialogue with native audio, character-reference consistency, physics, and VFX. Use this whenever the user wants prompts for Kling 3.0, mentions "kling", asks for a "video prompt", "text to video", "image to video", or wants shot-by-shot / multi-shot / dialogue video prompts and either names Kling or hasn't named a model. Also use proactively for "kling omni", "kling multi-shot", "kling character reference", "kling dialogue video", "native audio video", "6-shot storyboard", or any 3–15s cinematic clip brief that needs character consistency or talking characters. Triggers on phrases like "kling prompt", "kling 3", "write a kling prompt", "prompt for kling", "kling omni", "kling multi shot", "kling image to video". Implements the official Kling 3.0 prompting structure (Subject / Action / Location / Camera) plus Prompt Syntax 2.0 Omni reference tags, physics keywords, and the bracketed multi-speaker dialogue format. Output is copy-ready plain-text prompts inside code fences — never HTML, tables, JSON artifacts, or interactive files.
---

# Kling 3.0 Prompting

Kling 3.0 reads prompts like a **director's shot list**, not a list of objects. It rewards explicit motion, named camera language, and clearly labeled speakers. Vague visual descriptions underperform — describe *what the audience sees and feels as the scene unfolds*. Output is always a copy-ready plain-text prompt inside a code fence.

This skill covers the seven technique areas that make or break a Kling 3.0 prompt: **Emotion, Character reference, Camera movement, Physics, VFX, Start & End, Dialogue.** Each has its own worked example below.

---

## 1. Core Prompt Structure (Text-to-Video)

For text-to-video (no input frame), give Kling as much context as it can use. The four load-bearing slots, in priority order:

```
[Cinematic / realistic / stylized] scene featuring [SUBJECT].

[SUBJECT DESCRIPTION — appearance, emotion, clothing, defining traits].

The subject [ACTION — the primary movement or behavior, described as a sequence].

The scene takes place in [LOCATION — environment, time of day, lighting, atmosphere].

The camera [CAMERA MOVEMENT — shot type and motion, named like a DP would name them].

[Optional: pacing, stability, or filming style.]
```

You don't need every slot each time, but **more concrete context = better accuracy**. When the user gives a thin idea, expand the slots from the brief before generating the prompt — don't just echo their words back.

---

## 2. General Prompting Principles

These are not rules to recite — they explain *why* Kling 3.0 prompts look the way they do.

- **Think in shots, not clips.** Kling 3.0 supports up to **6 shots in a single 15-second generation**. Label shots explicitly (SHOT 1, SHOT 2…) rather than compressing a sequence into one paragraph. The model understands `profile shot`, `macro close-up`, `tracking shot`, `POV`, `shot-reverse-shot` — using these names produces smoother transitions and better coverage than describing them in plain words.
- **Anchor subjects early.** Define core characters/objects at the top of the prompt and keep descriptions consistent across shots. Kling locks identity strongly once it's established — exploiting this is the single biggest consistency lever.
- **Describe motion explicitly.** Both subject motion *and* camera behavior over time: tracking, following, freezing when the subject pauses, panning, moving in sync. Vague motion → artifacts and pacing drift.
- **Use real filmmaking terms for camera.** `dolly push-in`, `crane up`, `orbital`, `slow whip pan`, `locked-off wide` beat "the camera moves around." The model is trained on cinematic vocabulary.
- **Use native audio intentionally.** Kling 3.0 generates dialogue, ambience, and voice tone natively (EN, ZH, JA, KO, ES — plus dialects/accents/code-switching). When audio matters, say *who* speaks and *when* (see §9 Dialogue).
- **For image-to-video, the better the input image, the better the output.** Treat the input as an anchor and prompt the *change* (see §8).
- **Avoid over-prompting emotions and physics.** Don't dump `8K photoreal masterpiece` style tags; don't specify exact km/h, degrees, or Newtonian values. Describe physics broadly (`realistic gravity`, `real weight`, `contact shadows`) — exact numbers break the simulation.
- **Avoid named IP, real people, and real brands.** Use generic descriptors ("a man in a faded red suit," not the Joker).

---

## 3. The Seven Key Techniques

Each section shows a **bad → good** pair so you can see the difference. Write the good version, not the bad one.

### 3.1 Emotion

Emotion lives in the body, not in labels. Kling renders micro-acting well — wet eyes, a half-beat pause, a hand that doesn't quite close. Describe the **physical signal** of the emotion, not the emotion word. Over-labeling ("she looks devastated") leaves the model guessing; specific body language gives it something to render.

**Bad:**
```
A sad woman cries in her bedroom. She is very emotional and heartbroken.
```

**Good:**
```
A woman sits on the edge of an unmade bed in a dimly lit bedroom, early
morning blue light through half-closed blinds. She wears an oversized
knit sweater, hair unwashed, no makeup. She stares at a framed photo in
her hands, then her chin trembles, her jaw tightens, and a single tear
runs down her left cheek. She does not sob — her breathing goes shallow,
her shoulders curl inward, and she sets the photo face-down on the
nightstand without looking away. The camera holds in a static medium
close-up on her face, 50mm lens feel, locked tripod, slow rack focus from
the photo to her eyes over the final second.
```

### 3.2 Character Reference

To keep one character identical across shots, define them once at the top and keep the description consistent. With **Kling 3.0 Omni**, you can also bind a reference asset with an **Omni Reference Tag** — triple angle brackets that point to an uploaded asset:

| Tag | Asset type | Effect |
|-----|-----------|--------|
| `<<<element_1>>>` | character / object reference | preserves identity + features across shots |
| `<<<image_1>>>` | reference image | guides style or supplies a starting frame |
| `<<<video_1>>>` | reference video | anchors motion or performance |
| `<<<voice_1>>>` | voice profile | binds one voice to one character across the whole clip |

Reference tags are not decorative — they trigger the character-preservation and lip-sync modules. Use them whenever the user supplies a reference image/video/voice or wants the same character across multiple generations.

**Bad (two shots, identity drifts):**
```
SHOT 1: A man with a beard walks into a bar.
SHOT 2: A guy with facial hair sits down and orders.
```

**Good (Omni element tag, locked description):**
```
<<<element_1>>> is a man in his 40s, short salt-and-pepper beard, deep
scar through the left eyebrow, wearing a faded brown leather jacket over
a grey henley. Consistent across every shot.

SHOT 1 — wide: <<<element_1>>> pushes through the saloon swing doors,
backlit by dusty afternoon sun. His boots land heavy on the wooden floor.
SHOT 2 — medium: <<<element_1>>> settles onto a barstool, leather
creaking, and taps the counter twice without speaking. The bartender
turns slowly.
```

### 3.3 Camera Movement

Name the move and its motivation. Compound moves work (`right_turn_forward`, `dolly-then-crane`). State the lens feel and whether the camera is locked, handheld, or moving — and *why* it moves (e.g. "the camera tracks her as she crosses the room, then freezes when she stops").

**Bad:**
```
A car drives fast and the camera shows it.
```

**Good:**
```
A matte-black muscle car accelerates down a rain-soaked neon street at
night, tires hissing on wet asphalt, exhaust curling in the cold air.
The camera starts as a low ground-level tracking shot from the side, 35mm
lens, 1/3 behind the rear wheel, matching the car's speed. At the halfway
mark it whips into a frontal low-angle as the car barrels toward lens,
headlights flaring, then tilts up to follow the car sweeping past overhead.
Locked exposure, anamorphic horizontal flares, slight handheld shake for
speed. 24fps.
```

### 3.4 Physics

Kling 3.0 has a physics simulation layer (gravity, friction, collision, fluid dynamics via Z-axis depth). Trigger it with **broad, natural-language keywords** — `realistic gravity`, `real weight`, `smooth motion`, `contact shadows`, `natural resistance` — and describe what should happen physically, not the math. Exact numbers ("falls at 9.8 m/s²", "30° incline") fight the simulator and produce worse results.

**Bad:**
```
A glass of water falls off a table at 9.8m/s² and shatters.
```

**Good:**
```
A full glass of water sits near the edge of a wooden café table. A
careless elbow nudges it. Realistic gravity and real weight: the glass
tips, tips further, then drops in a clean arc off the table edge. It
hits the tile floor and shatters — glass shards scatter with natural
resistance and friction, skidding a short distance, not sliding forever.
Water splashes outward in a low horizontal fan, some droplets arcing up,
soaking into the grout lines. Contact shadows stay attached to every
shard as they settle. The camera is a locked-off medium shot from table
height, 50mm, no zoom.
```

### 3.5 VFX

Describe effects as **practical, in-camera phenomena** with a clear build-up and payoff — not as a shopping list of effects. Kling renders transformations, smoke, particles, light bursts, and morphs well when you narrate *how they emerge* and *what they reveal*.

**Bad:**
```
A woman turns into smoke with cool VFX and glowing particles.
```

**Good:**
```
A woman stands center frame in a dark concrete room, one shaft of cold
white light cutting down from above. She closes her eyes and exhales.
Her outline begins to dissolve from the edges inward — first the tips of
her fingers fray into thin trailing wisps of grey smoke, then her
shoulders, then her hair lifts and unspools upward in slow ribbons. Faint
embers, not sparks, drift off her skin and die out before reaching the
floor. The transformation is gradual and silent — over four seconds her
solid form unravels completely into a column of slow-rising smoke that
holds her silhouette for one beat before dispersing into the dark. The
camera is a slow dolly push-in, 85mm, shallow depth of field, locked
exposure so the light shaft stays bright as the smoke thickens.
```

### 3.6 Start and End

For **image-to-video**, supply a start frame and describe the motion that emerges from it — Kling excels at preserving identity, layout, and text/signage from the input while adding depth and movement. Optionally also supply an **end frame** and prompt the *journey between them*. The model handles text/logos well, which makes this powerful for branded and product content.

**Bad:**
```
Animate this image. Make something happen.
```

**Good (start frame only):**
```
START FRAME: [user's image — a still-life of a perfume bottle on wet
stone, morning light].

The bottle remains anchored exactly as in the start frame — same label,
same position, same reflections. A single drop of condensation slides
slowly down the glass. Behind it, the morning light shifts from cool to
warm over five seconds as a soft breeze ripples the water on the stone.
A hand enters from the right at the very end, fingertips just brushing
the bottle's cap. Locked-off product shot, 100mm macro, slow gentle rack
focus, photoreal.
```

**Good (start + end frame):**
```
START FRAME: [empty minimalist living room, morning].
END FRAME: [same room, golden hour, full of long shadows and warm dust
motes].

The camera never cuts. Over ten seconds the room transitions from cool
blue dawn light to deep amber golden hour. Shadows lengthen across the
floor, dust motes appear and drift through the widening sun shafts, and
the empty wall warms from grey to honey. No objects enter or leave —
only the light and the air change. Locked-off wide shot, 24mm, locked
exposure ramp.
```

### 3.7 Dialogue

Kling 3.0 generates **native synchronized audio** — dialogue, ambience, and voice tone — when you write speakers explicitly. The format that works, from the official guide:

```
[Character A: <role>, ____<tone descriptor>____]: "<spoken line>"
```

Four principles (the official guide calls them P1–P4):

1. **Structured naming** — each character gets one unique, consistent label. No pronoun swaps. `[Character A: Black-suited Agent]` and `[Character B: Female Assistant]`, not "the agent… then he…"
2. **Visual anchoring** — describe the character's action *first*, then their line. Don't let the model guess who slammed the table.
3. **Audio details** — give each speaker a unique voice/tone label. `raspy, deep voice` beats "a man's voice."
4. **Temporal control** — use linking words to sequence lines: `Immediately,`, `After a pause,`, `Then,`, or explicitly `this is when the speaker switches.` Without them, lines can merge into one mumble.

Keep ambient/SFX lines as plain prose between the bracketed dialogue lines.

**Bad:**
```
Two people argue in a kitchen. The man says you never listen. The woman
yells back. Then she says I'm begging. He says I don't know how to fix
this.
```

**Good:**
```
A dim kitchen, late at night. Only the refrigerator hum fills the
silence. A plate is set down too hard — ceramic clinks sharply.

[Character A: Exhausted Partner, trembling, frustrated voice]: "You
never listen to me."

Immediately, the other partner turns around, eyes wide.

[Character B: Defensive Partner, shouting loudly]: "Because you never
stop blaming!"

The exhausted partner exhales shakily.

[Exhausted Partner, voice cracking]: "I'm not blaming… I'm begging."

Silence.

The defensive partner sighs heavily.

[Defensive Partner, softly, regretful]: "I don't know how to fix this."

A sad piano chord enters quietly.

The camera is a locked-off two-shot from across the kitchen island,
40mm, low available light, faces half in shadow. Hold the silence for
one beat before cutting.
```

---

## 4. Multi-Shot Prompts (up to 6 shots / 15s)

When a scene needs real coverage — multiple angles, a short narrative arc — use multi-shot. Two modes:

- **Intelligence mode** — one descriptive master prompt; the model designs the shot list and coverage itself. Good when you trust the model's editorial instincts.
- **Customize mode** — you specify each shot's content and duration explicitly via a `multi_prompt`. Use this when coverage matters (most of the time, for production work).

Structure for customize mode:

```
Master Prompt: <one-line intent for the whole sequence>.

Multi-shot Prompt 1: <SHOT 1 — framing, subject, action, camera>.
(Duration: <N>s)
Multi-shot Prompt 2: <SHOT 2 — next beat>. (Duration: <N>s)
Multi-shot Prompt 3: <SHOT 3 — final beat>. (Duration: <N>s)
```

Durations should sum to ≤ 15s across all shots (max 6 shots).

**Example (customize mode, 2 shots, 10s):**
```
Master Prompt: A man in a faded red suit begins a wild, joyful dance
down a long concrete staircase, arms outstretched — pure chaotic
liberation.

Multi-shot Prompt 1: Wide high-angle on the staircase. The man starts
dancing at the top, takes his first exaggerated steps down, arms
spreading wide, head tilting back in ecstasy, cigarette smoke trailing
up. Slow dolly forward matching his descent. (Duration: 5s)

Multi-shot Prompt 2: Low-angle tracking shot beside him as he spins and
kicks down the remaining steps, coat flapping, reaching the bottom in a
triumphant pose, arms thrown wide to the sky. Camera tilts up to follow.
(Duration: 5s)
```

---

## 5. Output Format — Hard Rules

The deliverable is **always** the prompt(s) as plain text inside a ``` code fence. One fence per prompt; multiple prompts = multiple fences back-to-back. This is a contract, not a style preference — the user is going to copy the contents of the fence straight into Kling.

- **The fence is mandatory for every mode** — text-to-video, image-to-video, multi-shot, and dialogue alike. A common failure is to write a perfectly good image-to-video or product prompt as a single prose paragraph with no fence around it, because it "reads well enough." It still needs the fence. If your response contains a prompt but zero ``` delimiters, that is wrong — go back and wrap it.
- **NEVER** output an HTML shotlist, a JSON artifact, a table, a checklist, a "click to copy" widget, or any interactive file — not even for long multi-shot scenes.
- **NEVER** wrap the prompt in markdown headers or bullet points *inside* the fence — it has to be paste-into-Kling clean.
- The `START FRAME:` / `END FRAME:` lines in an I2V prompt go *inside* the fence, as the first lines of the fenced prompt — not as prose above it.
- Default to **one prompt per scene**. If a scene genuinely needs more than ~15s, split into separate fenced prompts (labeled A, B, C…) and note they're meant to run as a sequence.
- After the prompt(s), it's fine to ask **one** short follow-up question (duration? aspect ratio? do you have a reference image?) — but the prompt itself is always the deliverable.

## 6. Default Workflow

1. Read the user's brief. If it's thin, expand the four core slots (Subject / Action / Location / Camera) yourself before writing — don't echo.
2. Decide the mode: text-to-video (default), image-to-video (if they gave a frame), multi-shot (if real coverage matters), or dialogue (if characters speak).
3. Write the prompt in the matching structure from §3 / §4.
4. **Wrap the finished prompt in a ``` code fence and output it.** This applies to every mode — including I2V, where a single product-style paragraph is tempting to leave as bare prose. If you finish step 3 and your draft has no fence around it, wrap it before sending. Ask one clarifying question only if a key input (duration, reference asset, aspect ratio) is genuinely missing and blocking.

When the user is unsure, default to: **text-to-video, ~5–10s, 16:9, photorealistic, one shot** unless their brief clearly calls for multi-shot, dialogue, or I2V.

---

## 7. Reference Docs (load on demand)

- `references/kling-3-features.md` — full Kling 3.0 / 3.0 Omni feature matrix: modes, durations (3–15s), resolution (up to 4K/60fps), native audio + supported languages, Omni reference tags in depth, physics parameters, multi-shot `multi_prompt` mechanics, API parameters (`multi_shot`, `shot_type`, `config` pan/tilt/roll/zoom −10 to 10, `voice_list`, `element_list`), and when to pick Kling 3.0 vs 3.0 Turbo vs other models. **Read this when the user asks technical/spec questions, wants API-level detail, or needs to choose between Kling variants.**
