"""Generate waveform and BER figures for coherent DSSS-BPSK in real AWGN."""
import csv
from math import erfc, sqrt
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

OUT = Path(__file__).resolve().parents[1] / "results"
OUT.mkdir(exist_ok=True)
BLUE, TEAL = "#315fcc", "#008578"
plt.rcParams.update({"axes.spines.top": False, "axes.spines.right": False,
                     "axes.edgecolor": "#bdcbd8", "text.color": "#142941"})
carrier = np.cos(2*np.pi*np.arange(20)/5)
carrier /= np.linalg.norm(carrier)


def batch(rng, n):
    signs = 2*rng.integers(2, size=(n, 1))-1
    chips = (2*rng.integers(2, size=(n, 4))-1).repeat(5, axis=1)
    template = carrier * chips
    return signs, chips, template, signs * template


def waveforms():
    signs, chips, template, tx = batch(np.random.default_rng(1), 8)
    recovered = np.sign((tx * template).sum(axis=1)).repeat(20)
    data = signs.repeat(20)
    assert np.array_equal(data, recovered)
    fig, axes = plt.subplots(5, 1, figsize=(10, 4), sharex=True)
    for i, (ax, label, values) in enumerate(zip(axes,
            ["Data", "Chip code", "Spread data", "BPSK", "Recovered"],
            [data, chips, signs*chips, tx, recovered])):
        y = values.ravel()
        for x in range(0, 160, 40):
            ax.axvspan(x, x+20, color="#edf3fb")
        ax.plot(np.arange(161), np.r_[y, y[-1]], color=TEAL if i == 4 else BLUE,
                drawstyle="default" if i == 3 else "steps-post", lw=1.6)
        ax.set_ylabel(label, rotation=0, ha="right", va="center", labelpad=12)
        ax.set_yticks([])
        ax.set_ylim(-1.35*max(abs(y)), 1.35*max(abs(y)))
        ax.spines["left"].set_visible(False)
    axes[-1].set(xlim=(0,160), xticks=np.arange(0,161,20), xlabel="Sample index")
    fig.tight_layout()
    fig.savefig(OUT/"waveforms.png", dpi=150)
    plt.close(fig)


def sweep():
    rng = np.random.default_rng(42)
    db = np.arange(-4, 9, 2)
    errors = np.zeros(len(db), dtype=int)
    n = 200_000
    for _ in range(n//10_000):
        signs, _, template, tx = batch(rng, 10_000)
        assert np.allclose((tx**2).sum(axis=1), 1)
        assert np.array_equal(np.sign((tx*template).sum(axis=1)), signs[:, 0])
        for k, level in enumerate(db):
            sigma = sqrt(0.5 / 10**(level/10))
            rx = tx + rng.normal(0, sigma, tx.shape)
            errors[k] += np.count_nonzero(((rx*template).sum(axis=1)>0) != (signs[:,0]>0))
    theory = np.array([0.5*erfc(sqrt(10**(v/10))) for v in db])
    assert np.all(np.abs(errors-n*theory) < 5*np.sqrt(n*theory*(1-theory)))
    with (OUT/"ber.csv").open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["EbN0_dB","bits","errors","simulated_ber","theoretical_ber"])
        writer.writerows(zip(db, [n]*len(db), errors, errors/n, theory))
    fig, ax = plt.subplots(figsize=(8, 4))
    x = np.linspace(-4,8,121)
    ax.semilogy(x, [0.5*erfc(sqrt(10**(v/10))) for v in x], color=BLUE,
                label="Coherent BPSK theory", lw=2)
    ax.semilogy(db, errors/n, "o", ms=8, color=TEAL, markeredgecolor="white",
                label="DSSS simulation")
    ax.set(xlabel="Energy per bit to noise density, Eb/N₀ (dB)", ylabel="Bit error rate",
           xticks=db)
    ax.grid(color="#dde6ee")
    ax.legend(frameon=False, loc="lower left")
    fig.tight_layout()
    fig.savefig(OUT/"ber.png", dpi=150)


if __name__ == "__main__":
    waveforms()
    sweep()
