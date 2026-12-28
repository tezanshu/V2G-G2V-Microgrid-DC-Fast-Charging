# V2G & G2V Technology in a Micro-Grid (DC Fast Charging Architecture)

A **MATLAB/Simulink & Simscape Electrical R2025a** simulation project modeling bidirectional **Vehicle-to-Grid (V2G)** and **Grid-to-Vehicle (G2V)** power transfer in a micro-grid using a Level-3 **DC fast charging station** (`250 kVA`, `1.5 kV` DC bus, `480 V / 60 Hz` AC bus).

Based on:
- **Base Paper (`docs/Basepaper.pdf`):** F. M. Shakeel and O. P. Malik, *"Vehicle-To-Grid Technology in a Micro-grid Using DC Fast Charging Architecture,"* 2019 IEEE Canadian Conference of Electrical and Computer Engineering (CCECE), pp. 1–4.
- **Reference Video:** https://youtu.be/Mzd7rxWRlf0

---

## System Parameters (Exact Basepaper Dialog Values)

| Subsystem | Parameter | Value |
|---|---|---|
| **Charging Station (GCI)** | Rated Capacity | `250 kVA` |
| **DC Bus** | Reference Voltage (`V_dc_ref`) / Capacitor (`C_dc`) | `1500 V` / `850 µF` |
| **LCL Filter** | `L_inv` / `C_filter` / `L_grid` | `0.25 mH` / `133 µF` / `0.25 mH` |
| **AC Micro-Grid (PCC)** | Bus Voltage / Frequency | `480 Vrms (L-L)` / `60 Hz` |
| **Generation & Load** | Wind Turbine (DFIG) / Solar PV (STC) / AC Load | `100 kW` / `50 kW` / `150 kW` |
| **Transformers** | WT / Charging Station | `0.575/25 kV` / `0.48/25 kV` |
| **EV Batteries (×4)** | Rated Power / Nominal Voltage / Capacity | `40 kW` / `500 V` / `48 Ah` |
| **Initial SOC** | `EV1` / `EV2`–`EV4` | `48.3%` (Fig. 6) / `50.0%` |
| **Table I Schedule** | `0–1 s` / `1–4 s` / `4–6 s` | Idle / `EV1 = +80 A` (V2G) / `EV2 = -40 A` (G2V) |

---

## Verified Simulation Results (MATLAB R2025a, `0 – 6.0 s`)

| Operating Mode | `EV1` Current (A) | `EV2` Current (A) | Net EV Power (kW) | Grid Power (kW) | Load Power (kW) | `V_dc` (V) |
|---|---:|---:|---:|---:|---:|---:|
| **Idle (`0–1 s`)** | `0.00` | `0.00` | `0.00` | `0.00` | `150.00` | `1499.97` |
| **V2G (`1–4 s`)** | `+80.00` | `0.00` | `+41.42` | `-41.42` | `150.00` | `1499.98` |
| **G2V (`4–6 s`)** | `0.00` | `-40.00` | `-21.92` | `+21.92` | `150.00` | `1500.00` |

- **DC Bus Voltage Stability:** `mean = 1499.97 V`, `min = 1497.94 V`, `max = 1501.27 V` (`V_dc_ref = 1500 V`)
- **SOC Change:** `EV1 = -0.139%` (V2G), `EV2 = +0.046%` (G2V)
- **Net PCC Power Balance Error:** `2.91 × 10⁻¹⁴ kW`
- **Grid-Injected Current THD (IEEE Std. 1547 limit `< 5%`):** **`2.22%` — PASS**

### 1. EV1 Battery During V2G Operation (`+80 A`, `1–4 s`)
![EV1 V2G Battery](results/figures/fig1_ev1_v2g_battery.png)

### 2. EV2 Battery During G2V Operation (`-40 A`, `4–6 s`)
![EV2 G2V Battery](results/figures/fig2_ev2_g2v_battery.png)

### 3. Active Power Profile of Micro-Grid Components
![Active Power Profile](results/figures/fig3_active_power_profile.png)

### 4. DC Bus Voltage & Inverter `dq` Reference Current Tracking
![DC Bus and dq Current](results/figures/fig4_dc_bus_and_dq_current.png)

### 5. PCC Grid Voltage & Current Phase Relationship (V2G vs G2V)
![PCC Voltage and Current](results/figures/fig5_pcc_voltage_current.png)

### 6. Harmonic Spectrum & THD of Grid-Injected Current
![THD Spectrum](results/figures/fig6_thd_spectrum.png)

---

## Project Structure

```text
V2G_G2V_Microgrid_Project/
├── README.md
├── .gitignore
├── docs/
│   ├── Basepaper.pdf                             # Shakeel & Malik, IEEE CCECE 2019
│   └── TECHNICAL_NOTES.md                        # Block-by-block dialog parameters & modeling notes
├── models/
│   └── V2G_G2V_Microgrid.slx                     # Organized 5-zone Simulink/Simscape Electrical model
├── scripts/
│   ├── init_v2g_params.m                         # Exact Basepaper parameters & Table I schedule
│   ├── build_v2g_microgrid_model.m               # Programmatic builder for V2G_G2V_Microgrid.slx
│   └── run_v2g_analysis.m                        # Runs 6 s simulation, computes THD, exports PNGs/CSV
├── results/
│   ├── summary_metrics.csv
│   └── figures/
│       ├── fig1_ev1_v2g_battery.png
│       ├── fig2_ev2_g2v_battery.png
│       ├── fig3_active_power_profile.png
│       ├── fig4_dc_bus_and_dq_current.png
│       ├── fig5_pcc_voltage_current.png
│       └── fig6_thd_spectrum.png
└── archive/
    └── v2g_g2v_microgrid_results_archive.zip
```

## Quick Start (MATLAB R2025a)

```matlab
cd('scripts');
run_v2g_analysis
```

To rebuild `models/V2G_G2V_Microgrid.slx` from scratch:
```matlab
build_v2g_microgrid_model(false);
```
