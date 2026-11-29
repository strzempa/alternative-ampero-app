#!/usr/bin/env python3
"""Measure how a Sound Clone on the Ampero differs from the NAM capture it was converted from.

Testers report that Ampero Editor's NAM -> .clo conversion adds low end: even with the Clone
block's Bass at 0 the pedal is bassier than the original capture. We cannot fix the converter
(it is inside Hotone's closed editor), so we measure the difference once per capture and let
the app correct it with the EQ module (library/compensation.json, see docs/NAM_BASS.md).

  1. probe      write probe.wav (noise bursts at three levels, 48 kHz mono)
  2. reamp the probe through the pedal with only the Clone block on, record the output;
     optionally record the same probe with every block off (--dry) to cancel your interface
  3. measure    compare the recording with the NAM render of the same probe:
                  --nam capture.nam      render with the neural-amp-modeler package (pip), or
                  --reference ref.wav    a render you made yourself (NAM plugin in a DAW)
                prints the octave-band correction and, with --write, stores it in
                library/compensation.json under the capture's TONE3000 url

Only magnitude spectra are compared (Welch averages), so the recordings need no sample alignment,
and the clone's nonlinearity is handled by comparing at the same input levels.
"""

from __future__ import annotations

import argparse
import datetime as dt
import json
import sys
import wave
from pathlib import Path

import numpy as np

SR = 48000
LEVELS_DBFS = (-30.0, -18.0, -10.0)  # quiet picking, normal, hard
BURST_S = 6.0
GAP_S = 1.0
# Octave centres = the Ampero Graphic EQ bands; the correction is stored in these terms.
BANDS = (31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000)
BAND_NAMES = ("31Hz", "63Hz", "125Hz", "250Hz", "500Hz", "1kHz", "2kHz", "4kHz", "8kHz", "16kHz")
LIMIT_DB = 12.0  # Graphic EQ / Para EQ shelf range


# ---------------------------------------------------------------- audio io

def read_wav(path: Path) -> tuple[np.ndarray, int]:
    with wave.open(str(path), "rb") as w:
        sr, n, ch, width = w.getframerate(), w.getnframes(), w.getnchannels(), w.getsampwidth()
        raw = w.readframes(n)
    if width == 2:
        x = np.frombuffer(raw, "<i2").astype(np.float64) / 32768.0
    elif width == 3:
        b = np.frombuffer(raw, np.uint8).reshape(-1, 3)
        v = (b[:, 0].astype(np.int32) | (b[:, 1].astype(np.int32) << 8) | (b[:, 2].astype(np.int32) << 16))
        v = np.where(v & 0x800000, v - 0x1000000, v)
        x = v.astype(np.float64) / 8388608.0
    elif width == 4:
        x = np.frombuffer(raw, "<i4").astype(np.float64) / 2147483648.0
    else:
        raise SystemExit(f"{path}: unsupported sample width {width}")
    x = x.reshape(-1, ch)[:, 0]  # first channel
    return x, sr


def write_wav(path: Path, x: np.ndarray, sr: int = SR) -> None:
    pcm = np.clip(np.round(x * 8388607.0), -8388608, 8388607).astype(np.int32)
    b = np.stack([pcm & 0xFF, (pcm >> 8) & 0xFF, (pcm >> 16) & 0xFF], axis=1).astype(np.uint8)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(3)
        w.setframerate(sr)
        w.writeframes(b.tobytes())


# ---------------------------------------------------------------- probe

def make_probe(seed: int = 7) -> np.ndarray:
    """Pink-ish noise bursts with silence between them; guitar/bass spectrum is roughly pink."""
    rng = np.random.default_rng(seed)
    n = int(BURST_S * SR)
    white = rng.standard_normal(n)
    spec = np.fft.rfft(white)
    f = np.fft.rfftfreq(n, 1 / SR)
    spec[1:] /= np.sqrt(f[1:])
    spec[0] = 0
    spec[f < 25] = 0
    pink = np.fft.irfft(spec, n)
    pink /= np.sqrt(np.mean(pink**2))
    fade = np.minimum(1, np.minimum(np.arange(n), np.arange(n)[::-1]) / (0.05 * SR))
    parts = [np.zeros(int(GAP_S * SR))]
    for db in LEVELS_DBFS:
        parts += [pink * fade * 10 ** (db / 20), np.zeros(int(GAP_S * SR))]
    return np.concatenate(parts)


def burst_spans(total: int, sr: int) -> list[tuple[int, int]]:
    """Where each burst sits (skipping 0.5 s at both ends), scaled to the recording's rate."""
    spans, t = [], GAP_S
    for _ in LEVELS_DBFS:
        spans.append((int((t + 0.5) * sr), int((t + BURST_S - 0.5) * sr)))
        t += BURST_S + GAP_S
    if spans[-1][1] > total:
        raise SystemExit("recording is shorter than the probe: start recording before playback")
    return spans


def find_start(rec: np.ndarray, sr: int) -> int:
    """Offset of the probe in a recording: the first burst onset relative to its nominal place."""
    env = np.convolve(np.abs(rec), np.ones(int(0.01 * sr)) / (0.01 * sr), "same")
    floor = np.median(env[: int(0.5 * sr)]) if len(env) > sr else 0
    above = np.nonzero(env > max(floor * 10, np.max(env) * 0.01))[0]
    if not len(above):
        raise SystemExit("recording is silent")
    return max(0, above[0] - int(GAP_S * sr))


# ---------------------------------------------------------------- analysis

def band_levels(x: np.ndarray, sr: int) -> np.ndarray:
    """Octave-band power (dB) via Welch PSD integrated over each octave."""
    from scipy.signal import welch

    f, p = welch(x, sr, nperseg=8192)
    out = []
    for c in BANDS:
        lo, hi = c / np.sqrt(2), min(c * np.sqrt(2), sr / 2 * 0.95)
        m = (f >= lo) & (f < hi)
        out.append(10 * np.log10(np.sum(p[m]) + 1e-20) if m.any() else np.nan)
    return np.array(out)


def per_level(x: np.ndarray, sr: int, start: int = 0) -> list[np.ndarray]:
    x = x[start:]
    return [band_levels(x[a:b], sr) for a, b in burst_spans(len(x), sr)]


def correction(reference: list[np.ndarray], recording: list[np.ndarray], dry: list[np.ndarray] | None,
               probe: list[np.ndarray]) -> tuple[np.ndarray, np.ndarray]:
    """dB to add on the pedal so it matches the NAM render, normalised to 0 dB at 1 kHz.

    Averaged over the input levels; also returns the spread between levels (a large spread means
    the difference depends on how hard you play, so a fixed EQ only partly fixes it)."""
    diffs = []
    for i, (ref, rec) in enumerate(zip(reference, recording)):
        d = ref - rec
        if dry is not None:
            d = d + (dry[i] - probe[i])  # remove the interface/converter loop response
        d = d - d[BANDS.index(1000)]
        diffs.append(d)
    diffs = np.array(diffs)
    return np.nanmean(diffs, axis=0), np.nanmax(diffs, axis=0) - np.nanmin(diffs, axis=0)


def render_nam(nam_path: Path, x: np.ndarray) -> np.ndarray:
    try:
        import torch
        from nam.models import init_from_nam
    except ImportError:
        raise SystemExit("rendering needs: pip install neural-amp-modeler  (or pass --reference)")
    config = json.loads(nam_path.read_text())
    if config.get("sample_rate", SR) != SR:
        raise SystemExit(f"{nam_path.name} is a {config['sample_rate']} Hz model; render it yourself and pass --reference")
    model = init_from_nam(config)
    model.eval()
    with torch.no_grad():
        y = model(torch.tensor(x, dtype=torch.float32), pad_start=True)
    return y.numpy().astype(np.float64)


# ---------------------------------------------------------------- cli

def cmd_probe(a: argparse.Namespace) -> int:
    write_wav(a.out, make_probe())
    print(f"wrote {a.out}: {len(LEVELS_DBFS)} bursts at {', '.join(f'{d:g}' for d in LEVELS_DBFS)} dBFS, {SR} Hz")
    return 0


def cmd_measure(a: argparse.Namespace) -> int:
    probe = make_probe()
    rec, sr = read_wav(a.recording)
    if a.reference:
        ref, rsr = read_wav(a.reference)
        ref_levels = per_level(ref, rsr, find_start(ref, rsr))
    else:
        ref_levels = per_level(render_nam(a.nam, probe), SR)
    probe_levels = per_level(probe, SR)
    rec_levels = per_level(rec, sr, find_start(rec, sr))
    dry_levels = None
    if a.dry:
        dry, dsr = read_wav(a.dry)
        dry_levels = per_level(dry, dsr, find_start(dry, dsr))
    corr, spread = correction(ref_levels, rec_levels, dry_levels, probe_levels)
    corr = np.clip(np.round(corr), -LIMIT_DB, LIMIT_DB)  # the EQs step in whole dB

    print("band     correction  spread-across-levels")
    for name, c, s in zip(BAND_NAMES, corr, spread):
        flag = "  <- depends on picking strength" if s > 3 else ""
        print(f"{name:>6}   {c:+6.1f} dB   {s:4.1f} dB{flag}")
    low = float(np.mean(corr[:3]))
    print(f"\nlow end (31-125 Hz) on average {low:+.1f} dB"
          + ("  -> the clone is bassier than the capture" if low < -1 else ""))

    if a.write:
        if not a.url:
            raise SystemExit("--write needs --url (the capture's TONE3000 url, as in the recipe)")
        table = json.loads(a.table.read_text()) if a.table.is_file() else {"version": 1, "captures": {}}
        table.setdefault("captures", {})[a.url] = {
            "bands_db": {n: int(c) for n, c in zip(BAND_NAMES, corr)},
            "spread_db": {n: round(float(s), 1) for n, s in zip(BAND_NAMES, spread)},
            "firmware": a.firmware,
            "editor": a.editor,
            "clone_settings": "Gain/VOL/Bass/Middle/Treble at 50",
            "dry_loop_removed": bool(a.dry),
            "measured": dt.date.today().isoformat(),
        }
        a.table.write_text(json.dumps(table, indent=2, ensure_ascii=False) + "\n")
        print(f"stored in {a.table}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("probe", help="write the test signal")
    p.add_argument("--out", type=Path, default=Path("probe.wav"))
    p.set_defaults(fn=cmd_probe)
    m = sub.add_parser("measure", help="compare a pedal recording with the NAM render")
    src = m.add_mutually_exclusive_group(required=True)
    src.add_argument("--nam", type=Path, help=".nam file to render the probe through")
    src.add_argument("--reference", type=Path, help="the probe already rendered through the NAM capture")
    m.add_argument("--recording", type=Path, required=True, help="the probe recorded through the Sound Clone")
    m.add_argument("--dry", type=Path, help="the probe recorded through the pedal with every block off")
    m.add_argument("--url", help="TONE3000 url of the capture (key in compensation.json)")
    m.add_argument("--write", action="store_true", help="store the result in compensation.json")
    m.add_argument("--table", type=Path, default=Path("library/compensation.json"))
    m.add_argument("--firmware", default="unknown")
    m.add_argument("--editor", default="1.6.0")
    m.set_defaults(fn=cmd_measure)
    a = ap.parse_args()
    return a.fn(a)


if __name__ == "__main__":
    sys.exit(main())
