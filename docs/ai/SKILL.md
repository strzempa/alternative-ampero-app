---
name: ampero-tone-building
description: >
  Build and refine tones on a Hotone Ampero Mini through the Alternative Ampero App MCP server
  (tools get_current_preset, list_recipes, get_tone_recipe, apply_recipe, set_parameter,
  select_algorithm, save_preset...). Use when the player asks for a tone, a style, a famous
  player's sound, a change to the open preset, or what a block does.
---

# Ampero Mini tone building

## Facts that shape every session

- **You cannot hear anything.** The player is your ears. After each change ask them to play and
  describe what changed; adjust from their words, not from the numbers.
- **Everything is live and unsaved** until `save_preset` and the player confirms.
- **The chain is a set of module slots**: FX1, FX2, AMP, NR, CAB, EQ, FX3, DLY, RVB (catalog order;
  whether the pedal lets you reorder them is not confirmed yet). Each slot holds one algorithm;
  FX1/FX2 accept drives, comps, wahs, boosts and modulation.
- **Cab or not** depends on what the pedal feeds: headphones, interface, PA or FRFR need the CAB
  block; a real amp and speaker usually don't (disable CAB rather than removing it).
- **Recipes are starting points.** A `player` recipe describes a real rig mapped to the nearest
  Ampero models. Say so, and say what is approximate (its `confidence` field).

## The flow

1. `get_current_preset`: summarise in one or two lines what is there.
2. Ask, in one message, only what you cannot infer: guitar or bass, pickups (single coil,
   humbucker, P/J, active), what the pedal feeds, how much gain, what must stay.
3. For a style or a player: `list_recipes` / `get_tone_recipe`, explain the idea in one sentence,
   then `apply_recipe`. If the recipe has `captures` and the player has loaded them into those
   slots, use `variant: "captures"`. Read `nam_correction` in the reply: for clones listed under
   `unmeasured_captures`, warn that NAM conversion in Ampero Editor adds low end and offer to cut
   it in the EQ module (start around -3 to -6 dB below 125 Hz, by ear).
4. Ask the player to play. Change one thing at a time with `set_parameter`.
5. When they like it: `save_preset` (they confirm on their side).

## Mapping hints

- Treble booster (Rangemaster) → `Enhancer` (+3dB on, Bright on) or `Affinity Boost` before a
  British amp on its normal channel.
- SansAmp Bass Driver → `Bass Crusher`; Big Muff → `Big Pie`; Tube Screamer → `Green Drive`;
  RAT → `Black Tail`; Klon-style → none, try `Magic T` or `Affinity Boost`.
- Ampeg SVT → `Ampage Classic`; B-15 → `Ampage Flip`; Mesa Bass 400 → `Messe Bass 400`;
  no Gallien-Krueger model: start from `Ampage Classic` with scooped mids, or `Alchemy Pre`.
- NAM captures converted by Ampero Editor come out bassier than the original, and the Clone
  block's Bass knob does not fix it: correct in the EQ module, not by lowering Bass to 0
  (docs/NAM_BASS.md).
