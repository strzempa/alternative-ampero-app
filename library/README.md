# Preset library

Each file in `recipes/` is one tone recipe, validated against [schema.json](schema.json) and against
the Ampero Mini catalog (`python3 tools/validate_library.py`).

## Send your preset / Wyślij swój preset

Presets from other players are welcome. Open an issue with the
[preset template](https://github.com/strzempa/alternative-ampero-app/issues/new?template=preset.yml)
or send a pull request with a recipe file. Only your own sounds, please.

Chętnie przyjmę presety od innych. Załóż zgłoszenie z
[szablonem presetu](https://github.com/strzempa/alternative-ampero-app/issues/new?template=preset.yml)
albo wyślij pull request z plikiem przepisu. Tylko własne brzmienia.

## Writing a recipe

1. **Pick an era.** Rigs change; "Lemmy" is less useful than "Lemmy, Marshall Super Bass years".
2. **Collect facts with sources**: amp, cab, pedals, any settings the artist or their tech described.
   At least one primary source (Rig Rundown, interview) where possible. Write `used_for` in your own
   words; don't paste paragraphs.
3. **Map to Ampero Mini.** Use the catalog's `based_on` field (generated from your editor install)
   to find the nearest model. When there is no direct model (e.g. Gallien-Krueger, Laney
   Supergroup), pick the closest character and say so in `confidence`.
4. **Values** are 0–100 for knobs, `0/1` for switches, the option label for menus.
5. **Precise variant (optional)**: `captures` lists NAM captures for the Sound Clone slots and IRs for the
   user IR slots, with links. Link only; the files stay on the player's computer (licenses forbid
   redistribution). Sound Clones converted by Ampero Editor come out bassier than the capture;
   `library/compensation.json` holds the measured correction per capture, applied automatically
   (`docs/NAM_BASS.md`).
6. **`preset_name`**: what the preset is called on the pedal, 16 characters at most, starting with
   `B ` for bass or `G ` for guitar so the list shows which is which (the validator checks it).
7. **Status**: `draft` until someone has played it through a real Ampero Mini and adjusted it.
   Then set `tested` and note the bass/guitar used in `notes`.

## Sound Clone and IR slots

Fixed so recipes never collide: AMP Sound Clone 6 = Marshall Super Bass, 7 = GK RB800, 8 = Mesa D-180, 9 = Laney LA100BL, 10 = Ampeg V-4B; FX Sound Clone 1 = Darkglass Alpha Omega Ultra, 2 = Darkglass B3K, 3 = Voodoo Lab Superfuzz, 4 = Z.Vex Fuzz Factory; User IR 1 = GK RBH 410, 2 = Mesa 1x15. See `captures` in each recipe.

## Index

| id | band / artist | instrument | NAM/IR variant | status |
|---|---|---|---|---|
| `angus-young-acdc` | AC/DC | guitar | - | draft |
| `billy-sheehan-mr-big` | Mr. Big | bass | - | draft |
| `clapton-cream-woman-tone` | Cream | guitar | - | draft |
| `claypool-primus` | Primus | bass | - | draft |
| `cliff-burton-kill-em-all` | Metallica | bass | yes | draft |
| `dirnt-dookie` | Green Day | bass | - | draft |
| `duff-appetite` | Guns N' Roses | bass | - | draft |
| `edge-joshua-tree` | U2 | guitar | - | draft |
| `flea-im-with-you-tour` | Red Hot Chili Peppers | bass | yes | draft |
| `geddy-lee-rickenbacker` | Rush | bass | - | draft |
| `geezer-butler-sabbath` | Black Sabbath | bass | - | draft |
| `gilmour-dark-side` | Pink Floyd | guitar | - | draft |
| `hendrix-experience` | The Jimi Hendrix Experience | guitar | - | draft |
| `iommi-early-sabbath` | Black Sabbath | guitar | yes | draft |
| `jaco-fretless` | Weather Report | bass | - | draft |
| `jamerson-motown` | The Funk Brothers (Motown) | bass | - | draft |
| `knopfler-sultans` | Dire Straits | guitar | - | draft |
| `lemmy-motorhead-superbass` | Motörhead | bass | yes | draft |
| `limp-bizkit-borland-significant-other` | Limp Bizkit | guitar | - | draft |
| `limp-bizkit-borland-vh4` | Limp Bizkit | guitar | - | draft |
| `limp-bizkit-clean-sam-rivers` | Limp Bizkit | bass | - | draft |
| `limp-bizkit-dist-sam-rivers` | Limp Bizkit | bass | yes | draft |
| `mccartney-pepper` | The Beatles | bass | - | draft |
| `metallica-hetfield-master-of-puppets` | Metallica | guitar | - | draft |
| `muse-bellamy-vh4-fuzz` | Muse | guitar | yes | draft |
| `muse-fuzz-wolstenholme` | Muse | bass | yes | draft |
| `muse-hysteria-wolstenholme` | Muse | bass | yes | draft |
| `nirvana-cobain-nevermind` | Nirvana | guitar | - | draft |
| `page-led-zeppelin` | Led Zeppelin | guitar | - | draft |
| `qotsa-dist` | Queens of the Stone Age | bass | yes | draft |
| `qotsa-fuzz-oliveri` | Queens of the Stone Age | bass | - | draft |
| `qotsa-homme-songs-for-the-deaf` | Queens of the Stone Age | guitar | yes | draft |
| `ratm-morello-jcm800` | Rage Against the Machine | guitar | - | draft |
| `rhcp-frusciante-californication` | Red Hot Chili Peppers | guitar | - | draft |
| `slash-appetite` | Guns N' Roses | guitar | - | draft |
| `soad-clean-shavo` | System of a Down | bass | - | draft |
| `soad-dist-shavo` | System of a Down | bass | yes | draft |
| `soad-malakian-mezmerize` | System of a Down | guitar | - | draft |
| `soad-malakian-toxicity` | System of a Down | guitar | - | draft |
| `srv-texas-flood` | Double Trouble | guitar | - | draft |
| `steve-harris-maiden` | Iron Maiden | bass | - | draft |
| `tool-drive-chancellor` | Tool | bass | yes | draft |
| `van-halen-brown-sound` | Van Halen | guitar | - | draft |
