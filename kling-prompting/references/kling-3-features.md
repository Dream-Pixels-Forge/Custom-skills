# Kling 3.0 / 3.0 Omni — Feature & Parameter Reference

Load this when the user asks technical/spec questions, wants API-level detail, or needs to choose between Kling variants. For *writing prompts*, the main SKILL.md is enough — you don't need this for normal prompt generation.

## Table of Contents
1. Model variants & when to pick which
2. Modes (T2V, I2V, Multi-Shot, Omni)
3. Durations, resolution, aspect ratios
4. Native audio & supported languages
5. Omni Reference Tags (depth)
6. Physics parameters
7. Multi-shot `multi_prompt` mechanics
8. API / CLI parameters

---

## 1. Model variants

| Variant | When to use | Tradeoff |
|---------|-------------|----------|
| **Kling 3.0** | Default serious all-purpose video — single clean shot without heavy dynamics, lower cost than alternatives | Strong identity & motion; cheaper |
| **Kling 3.0 Turbo** (`kling3_0_turbo`) | User explicitly asks for "turbo", "faster", "lower-cost Kling" | Faster + cheaper, slightly lower fidelity |
| **Kling 3.0 Omni** | Multi-character dialogue, native synced audio, voice + character references bound to speakers, unified video+audio+identity pass | Best for talking characters and consistency; higher cost |

Pick Kling 3.0 by default. Upgrade to Omni the moment the brief involves **spoken dialogue**, **multiple recurring characters with audio**, or **voice reference**. Use Turbo only when the user prioritizes speed/cost.

---

## 2. Modes

- **Text-to-Video (T2V)** — prompt only, no input frame. Use the four-slot structure (Subject / Action / Location / Camera) from SKILL.md §1.
- **Image-to-Video (I2V)** — supply a **start frame** (`--start-image` / `start_image` param). Prompt the motion that emerges from it. Identity, layout, and text/logos from the input are preserved well. Optionally supply an **end frame** and prompt the journey between them (SKILL.md §3.6).
- **Multi-Shot** — up to **6 shots** within a single ≤15s generation. Two sub-modes:
  - *Intelligence* — one master prompt, model designs coverage.
  - *Customize* — explicit `multi_prompt` list with per-shot content + duration (SKILL.md §4).
- **Omni** — unified pass for video + audio + character identity. Activates native audio, voice binding, and stronger multi-character consistency.

---

## 3. Durations, resolution, aspect ratios

- **Duration:** 3–15 seconds per generation. For multi-shot, durations sum across shots (≤15s total, ≤6 shots).
- **Resolution:** up to native **4K at 60 FPS** (Kling 3.0 generation). Common practical tiers: 480p, 720p, 1080p.
- **Aspect ratios:** `auto`, `21:9`, `16:9`, `4:3`, `1:1`, `3:4`, `9:16`. Default to `16:9` for cinematic, `9:16` for vertical/social.

---

## 4. Native audio & supported languages

Kling 3.0 generates **dialogue, ambience, and voice tone** natively (no separate TTS pass needed) when speakers are written explicitly with the bracket format from SKILL.md §3.7.

- **Primary languages:** English (EN), Mandarin Chinese (ZH), Japanese (JA), Korean (KO), Spanish (ES).
- **Also supported:** regional dialects, accents, and code-switching between languages.
- **Voice binding (Omni):** use `<<<voice_1>>>` etc. to bind one uploaded voice profile to one character across the entire clip.

If the user doesn't mention audio, you can still write silent/atmospheric prompts. Native audio is opt-in via explicit speaker labels.

---

## 5. Omni Reference Tags (depth)

Triple-angle-bracket tags bind uploaded assets to roles in the prompt. They are not text — they trigger the relevant model module (identity preservation, lip-sync, motion transfer).

| Tag | Asset | What it does |
|-----|-------|--------------|
| `<<<element_N>>>` | character / object reference image | preserves identity + features across shots/generations |
| `<<<image_N>>>` | reference image | guides style or supplies a starting frame |
| `<<<video_N>>>` | reference video | anchors motion or performance |
| `<<<voice_N>>>` | voice profile (Omni) | binds one voice to one character across the whole clip |

Best practice:
- Define the tagged element in prose at the top of the prompt ("`<<<element_1>>>` is a man in his 40s…") so the model knows what the tag refers to.
- Keep one tag per character/element; reuse the same tag every time that character appears.
- For dialogue + consistency, pair `<<<element_1>>>` (face) with `<<<voice_1>>>` (voice) on the same character.

---

## 6. Physics parameters

Kling 3.0 has a physics simulation layer (gravity, friction, collision, fluid dynamics via Z-axis depth). Trigger and steer it with **broad natural-language keywords**:

- `realistic gravity`, `real weight`, `natural mass`
- `contact shadows` (keeps shadows attached to objects)
- `natural resistance`, `friction` (stops objects sliding forever)
- `smooth motion`, `fluid dynamics`

**Avoid exact numbers** (`9.8 m/s²`, `30°`, specific km/h) — they fight the simulator and produce worse results. Describe *what should happen physically* (SKILL.md §3.4).

---

## 7. Multi-shot `multi_prompt` mechanics

Customize mode is driven by a structured multi-prompt. Two required fields per shot:

- **Content** — framing, subject, action, camera for that shot.
- **Duration** — seconds; the sum across all shots must be ≤15.

Optional `Master Prompt` field gives the model the overarching intent so shot transitions stay coherent.

```
Master Prompt: <one-line intent for the whole sequence>.

Multi-shot Prompt 1: <content>. (Duration: <N>s)
Multi-shot Prompt 2: <content>. (Duration: <N>s)
...
```

Constraints: max 6 shots, total ≤15s. For coverage that needs more, split into separate generations run as a sequence.

---

## 8. API / CLI parameters

Common params (names may differ slightly by platform — Kling native API, fal.ai, Higgsfield, inference.sh — but the concepts map):

| Param | Purpose |
|-------|---------|
| `prompt` | the text prompt (or master prompt for multi-shot) |
| `multi_shot` | boolean — enable multi-shot mode |
| `shot_type` | `intelligence` (model designs coverage) or `customize` (explicit multi_prompt) |
| `multi_prompt` | list of {content, duration} per shot (customize mode) |
| `start_image` / `end_image` | first/last frame for I2V |
| `negative_prompt` | what to avoid (use sparingly) |
| `aspect_ratio` | `16:9`, `9:16`, `1:1`, `4:3`, `21:9`, `3:4`, `auto` |
| `duration` | total seconds, 3–15 |
| `resolution` / `quality` | `480p` / `720p` / `1080p` / up to 4K |
| `cfg_scale` | prompt adherence (higher = stricter to prompt) |
| `callback_url` | webhook for async result delivery |
| `external_task_id` | caller's own tracking id |
| `config` | camera control object — `pan`, `tilt`, `roll`, `zoom` each **−10 to +10** (left/right, down/up, ccw/cw, out/in) |
| `voice_list` (Omni) | bind voice references to speakers |
| `element_list` (Omni) | bind character/object references to tags |

**Camera `config` note:** `config` takes signed values −10 to +10 per axis. `zoom: +10` = max push-in, `zoom: −10` = max pull-out; `pan` left/right, `tilt` up/down, `roll` counter/clockwise. This is for programmatic camera control on top of — not instead of — descriptive camera language in the prompt.

---

## Quick model picker

- "I just want a clean cinematic clip, one shot" → **Kling 3.0**
- "Make it cheaper / faster" → **Kling 3.0 Turbo**
- "Two characters talking, synced voices" → **Kling 3.0 Omni**
- "Same character across many generations" → Kling 3.0 (+ `<<<element_N>>>` reference, or Omni for voice too)
- "Start from this image" → Kling 3.0 I2V (`start_image`)
- "Animate from image A to image B" → Kling 3.0 I2V (`start_image` + `end_image`)
- "Real coverage, multiple angles" → Kling 3.0 Multi-Shot (customize mode)
