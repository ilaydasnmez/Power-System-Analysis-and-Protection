# Power System Analysis and Protection

Load flow, three-phase short-circuit analysis and two-stage overcurrent protection of an 11 kV / 0.4 kV radial distribution system, built with MATLAB, Simulink and Simscape Electrical.

> Simplified educational model. Parameters and relay settings are assumed values and do not represent a real network.

![Simulink model](figures/model.png)

## System

```
11 kV source ─ 11 kV line ─ CB1 (Relay 1) ─┬─ 11/0.4 kV transformer ─ CB2 (Relay 2) ─┬─ Load
                                           │                                         ├─ Extra load (overload test)
                                       MV fault                                      └─ LV fault
```

| Parameter | Value |
|---|---|
| Source | 11 kV, 50 Hz, 250 MVA, X/R = 10 |
| Line | R = 0.2 Ω, L = 1 mH |
| Transformer | 160 kVA, 11/0.4 kV, Y-Y |
| Load (100%) | 100 kW, pf 0.90 lagging, constant impedance |
| Relay 1 (backup, MV) | 15 A RMS, 0.4 s definite time |
| Relay 2 (primary, LV) | 300 A RMS, 0.1 s definite time |
| Solver | Fixed step 1e-5 s, Backward Euler local solver |

## Requirements

MATLAB R2025b, Simulink, Simscape, Simscape Electrical.

## How to run

From the repository root:

```matlab
addpath scripts
run_all
```

| Script | Content |
|---|---|
| `params.m` | System parameters |
| `hesap_temel.m` | Basic hand calculation (ideal source) |
| `run_load_levels.m`, `plot_load_results.m` | 50 / 75 / 100% load, Figures 1 and 4 |
| `run_fault_3ph.m` | Three-phase fault on the LV bus |
| `run_koruma_cb2.m` | Primary protection, Figure 3 |
| `run_koruma_testleri.m` | Primary, backup and selectivity tests, Figure 3b |
| `grafik2_ariza_akim_gerilim.m` | Figure 2 |
| `run_asiri_yuk_testi.m` | Overload test, Figure 5 |

## Results

### Load flow and losses

| Load | LV current (sim.) | Line voltage (sim.) | Line voltage (calc.) | Copper loss, transformer + line (calc.) |
|---|---|---|---|---|
| 50% | 78.4 A | 391.2 V | 391.4 V | 375 W |
| 75% | 116.3 A | 386.9 V | 387.1 V | 826 W |
| 100% | 153.3 A | 382.6 V | 382.8 V | 1437 W |

![Voltage profile](figures/grafik1_gerilim_profili.png)
![Losses](figures/grafik4_kayiplar.png)

### Short circuit

Three-phase fault on the LV bus: 2226 A RMS simulated, 2231.5 A calculated (-0.25%), first peak 4.68 kA.

![Fault current and voltage](figures/grafik2_ariza_akim_gerilim.png)

### Protection and selectivity

The fault is applied at t = 0.1 s.

| Scenario | Breaker that trips | Trip command (s) | Current interrupted (s) | Clearing time (s) |
|---|---|---|---|---|
| S1: LV fault | CB2 | 0.20158 | 0.20928 | 0.109 |
| S2: LV fault, CB2 disabled | CB1 | 0.50208 | 0.50925 | 0.409 |
| S3: MV fault | CB1 | 0.50009 | 0.50701 | 0.407 |

- CB1 does not trip in S1. The coordination interval between the relays is 0.3 s.
- S3 steady-state fault current: 7302 A simulated, 7312 A calculated (-0.1%).

![Protection response](figures/grafik3_koruma_tepkisi.png)
![Selectivity](figures/grafik3b_secicilik.png)

### Overload

| Extra load | LV current | Line voltage | CB2 |
|---|---|---|---|
| +50 kW | 224.8 A | 374.1 V | No trip |
| +90 kW | 279.6 A | 367.4 V | No trip |
| +150 kW | 357.9 A | 357.5 V | Current interrupted at 0.220 s (load added at 0.1 s) |

![Overload](figures/grafik5_asiri_yuk.png)

## Limitations

- The source is an ideal voltage source behind an equivalent impedance (no generator dynamics).
- Only symmetrical three-phase faults are studied.
- Relays are definite-time only (no instantaneous or inverse-time elements).
- CT saturation and breaker mechanical delay are not modelled.
- At +90 kW the current exceeds the transformer rating (231 A) without a trip; there is no thermal protection.

## Acknowledgements

Claude (Anthropic) was used as an AI assistant for guidance, MATLAB scripting, debugging and documentation. I built the Simulink model and ran the simulations.
