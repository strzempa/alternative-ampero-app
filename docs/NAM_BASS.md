# Extra low end after NAM conversion

## The problem

Ampero Editor 1.6.0 loads `.nam` captures into Sound Clone slots by converting them to its own
`.clo` format. Testers on the Ampero II report that the converted clone is bassier than the
original capture, and that turning the Clone block's **Bass** to 0 does not remove the difference.
For bass players this matters most: the extra low end muddies the amp and fights the kick drum.

We cannot fix the converter: it is inside Hotone's closed editor, and `.clo` is undocumented
(writing our own converter is on the roadmap only if the format ever becomes known). What we can
do is **measure the difference once per capture and correct it with the pedal's EQ**.

## How the app corrects it

1. `library/compensation.json` holds, for each capture url, the measured correction in dB per
   Graphic EQ band (31 Hz ... 16 kHz, 0 dB at 1 kHz, whole dB like the pedal's EQs).
2. `apply_recipe` with `variant: "captures"` puts the captures in place of the built-in blocks they
   replace and folds the correction of every measured Sound Clone into the EQ module:
   - no EQ in the recipe: a Graphic EQ with the correction;
   - Graphic EQ: the correction is added band by band;
   - Para EQ: the recipe's four bands stay, the low and high part of the correction go into
     **Lo Shelf** / **Hi Shelf**; anything left in the mids of 2 dB or more is reported;
   - several clones in one chain: their corrections add up (clamped to +/-12 dB).
3. Clones that are not measured are loaded as they are, and the reply says so, so the assistant
   can suggest cutting the bass by ear until they are measured. Nothing is guessed.
4. User IRs are not converted, so they get no correction.

## Measuring a capture

You need the `.nam` file, the pedal with the same capture loaded in its Sound Clone slot, and a
way to play a file through the pedal and record its output (an audio interface: out -> Ampero
input, Ampero output -> in; or USB reamping, if your firmware offers it).

```sh
python3 tools/clone_calibrate.py probe --out probe.wav
# Preset: only the Sound Clone block on, Gain/VOL/Bass/Middle/Treble at 50.
# Play probe.wav through the pedal, record the output as clone.wav (start recording first).
# Optional: record it again with every block off as dry.wav, to cancel your interface.
pip install neural-amp-modeler   # once; or render probe.wav through the NAM plugin yourself
python3 tools/clone_calibrate.py measure --nam capture.nam --recording clone.wav --dry dry.wav \
    --url https://www.tone3000.com/tones/<capture> --firmware <version> --write
python3 tools/validate_library.py
```

The probe is three bursts of pink noise at -30, -18 and -10 dBFS (soft, normal and hard playing).
Only long-term spectra are compared, so the recordings do not need to be sample-aligned. The tool
prints the correction per band and how much it varies between the three levels: a large spread
means the difference depends on how hard you play, and a fixed EQ only partly fixes it.

The `--url` must be the capture's url as written in the recipes; the validator checks that.
A measurement belongs to that capture, that editor version and that firmware, so redo it after
an update (and if Hotone fixes the converter, the measured correction should drop to about 0).

## Known limits

- For a clone in **FX1/FX2** (a drive pedal in front of an amp), the correction is applied after
  the amp, which is not the same as removing the bass before it. It is close for clean and mildly
  driven amps, less so for high gain.
- Para EQ's shelf corner frequencies are not documented; the shelf amounts come from the average
  of the 31-125 Hz (low) and 8-16 kHz (high) bands.
- The input level of the pedal vs. the capture's calibration is not matched; that is why the
  probe covers three levels.
- Not yet run against the real pedal (docs/ROADMAP.md: pedal day).
