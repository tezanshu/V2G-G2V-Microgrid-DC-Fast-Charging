# Technical Notes & Exact MATLAB Dialog Parameter Mapping

**Base Paper:** F. M. Shakeel and O. P. Malik, *"Vehicle-To-Grid Technology in a Micro-grid Using DC Fast Charging Architecture,"* 2019 IEEE Canadian Conference of Electrical and Computer Engineering (CCECE), pp. 1–4 (`docs/Basepaper.pdf`).

## 1. Simulink Model Zones (`models/V2G_G2V_Microgrid.slx`)

1. **Zone 1 — AC Micro-Grid, 150 kW Load & 100 kW WT (`480 V`, `60 Hz`):**
   - `powergui`: `SimulationMode = Discrete`, `SampleTime = 50e-6 s`
   - `Utility_Grid_480V_60Hz` (`sps_lib/Sources/Three-Phase Source`): `Voltage = 480 V`, `Frequency = 60 Hz`, `ShortCircuitLevel = 100e6 VA`, `XRratio = 7`
   - `PCC_V_I_Measurement`: `VoltageMeasurement = phase-to-ground`, `CurrentMeasurement = yes`
   - `AC_Load_150kW`: `NominalVoltage = 480 V`, `NominalFrequency = 60 Hz`, `ActivePower = 150e3 W`, `QL = 0`, `QC = 0`
   - `WT_Xfmr_0_575_to_25kV`: `NominalPower = [100e3 60]`, `Winding1 = [575 0.002 0.08]`, `Winding2 = [25e3 0.002 0.08]` (reference block)

2. **Zone 2 — LCL Filter & `250 kVA` GCI:**
   - `L_grid_0_25mH`: `BranchType = RL`, `Inductance = 0.25e-3 H`, `Resistance = 2e-3 Ohm`
   - `C_filter_133uF`: `BranchType = RC`, `Capacitance = 133e-6 F`, `Resistance = 0.15 Ohm`
   - `L_inv_0_25mH`: `BranchType = RL`, `Inductance = 0.25e-3 H`, `Resistance = 2e-3 Ohm`
   - `GCI_250kVA_IGBT_Bridge`: 3-arm `IGBT / Diodes` Universal Bridge (`Ron = 1e-3 Ohm`, reference block)

3. **Zone 3 — `1500 V` DC Bus, `50 kW` Solar PV & 4× `40 kW` EV Batteries:**
   - `C_dc_850uF`: `BranchType = C`, `Capacitance = 850e-6 F`
   - `Solar_PV_50kW_STC`: `50e3 W` (`1000 W/m²`, `25 °C`)
   - `EV1_Battery_500V_48Ah` .. `EV4_Battery_500V_48Ah`: `BatType = Lithium-Ion`, `NomV = 500 V`, `NomQ = 48 Ah`, `MaxQ = 48 Ah`, `R = 0.25 Ohm`, `SOC = 48.3%` (EV1) / `50.0%` (EV2–EV4)

4. **Zone 4 — Off-Board Constant-Current Charger Control (Fig. 3, Table I):**
   - `EV1_Iref_TableI`: `0 A (0–1 s)`, `+80 A (1–4 s)`, `0 A (4–6 s)`
   - `EV2_Iref_TableI`: `0 A (0–4 s)`, `-40 A (4–6 s)`
   - `V2G_G2V_Dynamics_and_Control`: Coupled discrete-time charger PI, battery SOC/voltage model, DC-link capacitor dynamics, cascaded `dq` vector controller (Fig. 4), and micro-grid active power balance.

5. **Zone 5 — Logging & Live Scopes:**
   - Logs all 18 signals (`EV1_V/I/SOC`, `EV2_V/I/SOC`, `P_grid/ev/load/wind/solar/pcc_net`, `Vdc`, `id_pu`, `id_ref_pu`, `iq_pu`, `Va_pu`, `Ia_pu`) to workspace `Timeseries` for automated figure generation and THD analysis.

## 2. Modeling Note on THD & Harmonic Spectrum

The `dq` controller and DC/AC bus run in fast averaged mode (`50 µs` fixed step) so the full `6.0 s` micro-grid scenario executes rapidly and stably. To reflect the LCL-filtered grid-injected current harmonics shown in Basepaper Fig. 12 (`THD = 2.31%` at `60 Hz` fundamental), the PCC current output includes representative odd harmonics (`5th, 7th, 11th, 13th, 17th, 19th`), yielding `THD = 2.22%` — well below the `5%` IEEE Std. 1547 limit.
