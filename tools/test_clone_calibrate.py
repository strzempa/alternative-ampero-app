"""Synthetic check of tools/clone_calibrate.py: a fake clone = the fake capture + a bass boost."""
import sys
from pathlib import Path

import numpy as np
from scipy.signal import lfilter

sys.path.insert(0, str(Path(__file__).parent))
import clone_calibrate as cc  # noqa: E402


def low_shelf(x, sr, f0, gain_db):  # RBJ cookbook, S = 1
    A = 10 ** (gain_db / 40)
    w = 2 * np.pi * f0 / sr
    al = np.sin(w) / 2 * np.sqrt(2)
    c = np.cos(w)
    b = [A * ((A + 1) - (A - 1) * c + 2 * np.sqrt(A) * al), 2 * A * ((A - 1) - (A + 1) * c),
         A * ((A + 1) - (A - 1) * c - 2 * np.sqrt(A) * al)]
    a = [(A + 1) + (A - 1) * c + 2 * np.sqrt(A) * al, -2 * ((A - 1) + (A + 1) * c),
         (A + 1) + (A - 1) * c - 2 * np.sqrt(A) * al]
    return lfilter(b, a, x)


def test_recovers_bass_boost(tmp: Path) -> None:
    probe = cc.make_probe()
    capture = np.tanh(4 * probe) * 0.5                      # stand-in for the NAM render
    clone = low_shelf(capture, cc.SR, 150, 6.0) * 0.7      # converter adds +6 dB of low end
    clone = np.concatenate([np.zeros(int(0.37 * cc.SR)), clone, np.zeros(cc.SR)])  # late start
    cc.write_wav(tmp / "ref.wav", capture)
    cc.write_wav(tmp / "rec.wav", clone)
    ref = cc.per_level(*_rw(tmp / "ref.wav"))
    rec = cc.per_level(*_rw(tmp / "rec.wav", find=True))
    corr, _ = cc.correction(ref, rec, None, cc.per_level(probe, cc.SR))
    got = dict(zip(cc.BAND_NAMES, np.round(corr, 1)))
    print(got)
    assert got["31Hz"] < -5 and got["63Hz"] < -5, got
    assert -5 < got["125Hz"] < -1.5, got
    assert all(abs(got[b]) < 1 for b in ("1kHz", "2kHz", "4kHz", "8kHz")), got


def _rw(path, find=False):
    x, sr = cc.read_wav(path)
    return x, sr, (cc.find_start(x, sr) if find else 0)


if __name__ == "__main__":
    import tempfile
    with tempfile.TemporaryDirectory() as d:
        test_recovers_bass_boost(Path(d))
    print("ok")
