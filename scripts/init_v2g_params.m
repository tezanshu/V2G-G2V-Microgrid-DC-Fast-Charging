%% init_v2g_params.m
% =========================================================================
%  V2G & G2V Technology in a Micro-Grid Using DC Fast Charging Architecture
%  Exact parameters from Basepaper.pdf:
%    F. M. Shakeel and O. P. Malik, "Vehicle-To-Grid Technology in a
%    Micro-grid Using DC Fast Charging Architecture," 2019 IEEE Canadian
%    Conference of Electrical and Computer Engineering (CCECE), pp. 1-4.
%
%  Usage:
%    params = init_v2g_params();
% =========================================================================

function params = init_v2g_params()

params = struct();

%% 1. Simulation Settings (Basepaper Section V & Figs. 6-11)
params.stopTime      = 6.0;         % [s] 0-1s idle, 1-4s EV1 V2G (+80A), 4-6s EV2 G2V (-40A)
params.Ts_power      = 50e-6;       % [s] Discrete powergui sample time (20 kHz)
params.Ts_ctrl       = 50e-6;       % [s] Discrete controller sample time
params.fn            = 60;          % [Hz] System frequency (Basepaper Fig. 12: Fundamental 60 Hz)
params.wn            = 2*pi*params.fn; % [rad/s] 376.99 rad/s

%% 2. Utility Grid, Transformers & AC Micro-Grid (Basepaper Sec IV, V & Fig. 5)
params.V_tx          = 120e3;       % [Vrms L-L] Equivalent transmission system
params.V_feeder      = 25e3;        % [Vrms L-L] Distribution feeder
params.V_pcc         = 480;         % [Vrms L-L] AC micro-grid / PCC bus voltage
params.V_pcc_ph_pk   = params.V_pcc * sqrt(2/3); % [Vpk L-N] 391.92 V
params.V_wt_lv       = 575;         % [Vrms L-L] Wind turbine LV side (0.575/25 kV transformer)
params.S_base        = 250e3;       % [VA] Charging station rated capacity (Appendix)
params.I_base_pk     = params.S_base * sqrt(2) / (sqrt(3) * params.V_pcc); % [Apk] 425.17 A
params.Z_base        = params.V_pcc^2 / params.S_base; % [Ohm] 0.9216 Ohm

%% 3. Generation Sources & Local AC Load (Basepaper Section V)
params.P_wind        = 100e3;       % [W] 100 kW DFIG Wind Turbine at rated speed
params.P_solar       = 50e3;        % [W] 50 kW Solar PV array at STC (1000 W/m^2, 25 degC)
params.G_stc         = 1000;        % [W/m^2] Standard Test Condition irradiance
params.T_stc         = 25;          % [degC] Standard Test Condition temperature
params.P_load        = 150e3;       % [W] 150 kW resistive AC load at 480 V bus

%% 4. DC Fast Charging Station & LCL Filter (Basepaper Appendix Table)
params.V_dc_ref      = 1500;        % [V] Common DC bus voltage (1.5 kV)
params.C_dc          = 850e-6;      % [F] DC-link capacitor (850 uF)
params.L_inv         = 0.25e-3;     % [H] Inverter-side filter inductor (0.25 mH)
params.L_grid        = 0.25e-3;     % [H] Grid-side filter inductor (0.25 mH)
params.C_filter      = 133e-6;      % [F] LCL shunt filter capacitor (133 uF)
params.R_L_inv       = 2e-3;        % [Ohm] Small parasitic resistance for numerical stability
params.R_L_grid      = 2e-3;        % [Ohm] Small parasitic resistance
params.R_damp        = 0.15;        % [Ohm] Passive damping resistor in series with C_filter
params.L_total       = params.L_inv + params.L_grid; % [H] 0.50 mH total coupling inductance
params.f_sw          = 5000;        % [Hz] Inverter PWM switching frequency

%% 5. EV Battery Parameters (Basepaper Appendix & Section V)
params.n_EV          = 4;           % 4 off-board chargers (4 x 40 kW)
params.P_EV_rated    = 40e3;        % [W] Individual EV charger rated power (40 kW)
params.V_batt_nom    = 500;         % [V] Nominal battery voltage (Appendix)
params.Q_batt_Ah     = 48;          % [Ah] Battery capacity (Appendix)
params.SOC_init_EV1  = 48.3;        % [%] Matches Basepaper Fig. 6 initial SOC (~48.3%)
params.SOC_init_EV2  = 50.0;        % [%] Matches Basepaper Section V & Fig. 7 (50%)
params.SOC_init_EV3  = 50.0;        % [%]
params.SOC_init_EV4  = 50.0;        % [%]
params.R_batt_int    = 0.25;        % [Ohm] Internal resistance (~20V drop at +80A, ~10V rise at -40A)
params.V_batt_oc_0   = 538.0;       % [V] Open-circuit voltage near 50% SOC (matches Figs. 6 & 7)
params.L_batt        = 2e-3;        % [H] Off-board bidirectional charger inductor

%% 6. EV Current Set-Points (Basepaper Table I)
%   Time (s):   0-1      1-4      4-6
%   EV1 (A):     0       +80       0    (+80 A = discharging / V2G)
%   EV2 (A):     0        0       -40   (-40 A = charging / G2V)
params.I_EV1_ref_t   = [0, 1.0, 1.001, 4.0, 4.001, 6.0];
params.I_EV1_ref_val = [0, 0,   80,    80,  0,     0];
params.I_EV2_ref_t   = [0, 4.0, 4.001, 6.0];
params.I_EV2_ref_val = [0, 0,  -40,   -40];

%% 7. Cascaded Vector Controller PI Gains (Basepaper Fig. 4)
% Outer DC-bus voltage loop: V_dc_ref - V_dc -> id_ref (pu or A)
params.Kp_vdc        = 0.018;       % [pu/V]
params.Ki_vdc        = 0.65;        % [pu/(V*s)]
% Inner d-axis current loop: id_ref - id -> ud (pu)
params.Kp_id         = 0.45;        % [pu/pu]
params.Ki_id         = 25.0;        % [pu/(pu*s)]
% Inner q-axis current loop: iq_ref(=0) - iq -> uq (pu)
params.iq_ref        = 0.0;         % [pu] Unity power factor operation (Basepaper Sec V)
params.Kp_iq         = 0.45;        % [pu/pu]
params.Ki_iq         = 25.0;        % [pu/(pu*s)]

%% 8. Off-Board Bidirectional Charger PI Gains (Basepaper Fig. 3)
params.Kp_chg        = 0.008;
params.Ki_chg        = 1.20;

%% 9. Export conveniently to base workspace for Simulink block dialogs
assignin('base', 'params', params);
fprintf('[init_v2g_params] Loaded Basepaper (Shakeel & Malik, CCECE 2019): 250 kVA | Vdc=%.0f V | Vpcc=%.0f V @ %d Hz | C_dc=%.0f uF | LCL=(%.2f mH, %.0f uF, %.2f mH) | EV=%dV/%dAh\n', ...
    params.V_dc_ref, params.V_pcc, params.fn, params.C_dc*1e6, ...
    params.L_inv*1e3, params.C_filter*1e6, params.L_grid*1e3, ...
    params.V_batt_nom, params.Q_batt_Ah);

end
