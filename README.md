# Direct-sequence spread spectrum with BPSK

**Harsh B. Modi and Markand V. Joshi** · Electronics and Communication Engineering, Nirma University

[Project report (PDF, 6 pages)](docs/DSSS-BPSK-report.pdf) · [MATLAB and Simulink files](original) · [BER results](results/ber.csv)

This project follows a binary message through spreading, binary phase-shift keying (BPSK) and coherent recovery. The [coursework](original) includes five MATLAB scripts and a Simulink model. A separate [reference experiment](reference) checks the bit error rate (BER) in additive white Gaussian noise.

![Eight data bits, the spreading code, spread data, BPSK waveform and recovered bits](results/waveforms.png)

Each shaded or white interval spans one bit. Four chips multiply each bit, and five samples represent each chip. In this noiseless example the recovered sequence matches the input.

## Run the coursework

Open the `original` folder in MATLAB. Run these four scripts in order in the same workspace to build the six-panel waveform figure.

```matlab
DSSS_BPSK
PN_Carrier
Spreading_BPSK
DE_mod_spread
```

The first script clears the workspace and closes figures. Save any open work first. The separate [BER script](original/dsss_ber.m) uses the Communications Toolbox. Open [untitled.slx](original/untitled.slx) in Simulink with Communications Toolbox to inspect the PN generator, modulation blocks, AWGN channel, integrate-and-dump receiver and error calculation. The model was saved in R2026a.

## How the noise comparison works

The coursework BER script passes its sweep values directly to `awgn`, which uses sample SNR, while the plot labels them as Eb/N0. It also draws a new spreading sign per sample. The reference experiment uses four chips per bit, a sampled cosine with no repeated endpoint, and a unit-energy transmit waveform for each bit.

For a real signal with unit bit energy and linear ratio γ = Eb/N0, each noise sample has variance 1/(2γ). The receiver correlates the noisy samples with the known spreading sequence and carrier, then decides the bit from the sign of the sum. With perfect synchronization and white noise, this yields the coherent BPSK curve at equal bit energy.

![Simulated bit error rates follow coherent BPSK theory from minus four to eight dB](results/ber.png)

The Python reference used 200,000 bits per point. At 0 dB it recorded 15,695 errors (7.85%). At 8 dB it recorded 40 errors (0.020%). [See all seven results](results/ber.csv).

## Reproduce the figures

Run from the repository root with Python 3.12.

```sh
python -m venv .venv
source .venv/bin/activate
python -m pip install numpy==2.3.5 matplotlib==3.10.8
python reference/simulate.py
```

The script verifies unit bit energy, exact noiseless recovery and agreement with theory within five binomial standard deviations at each point. It regenerates the PNGs and CSV in `results/`.

For the equivalent MATLAB sweep, run `run('reference/ber_reference.m')` from the repository root. The two implementations use different random number generators, so individual error counts can vary.

The figures and CSV come from the Python run. The MATLAB files passed static checks and the model archive was checked for integrity. MATLAB and Simulink were unavailable for execution.

[MATLAB noise function](https://www.mathworks.com/help/comm/ref/awgn.html) · [Noise and energy conventions](https://www.mathworks.com/help/comm/ref/awgnchannel.htm)
