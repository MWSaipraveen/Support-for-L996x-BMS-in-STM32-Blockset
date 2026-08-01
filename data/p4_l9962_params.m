function p = p4_l9962_params()
% P4_L9962_PARAMS  Central workspace parameters for the L9962/STM32 BMS models.
%
% Single source of truth for numeric values used across:
%   * p4_l9962_telemetry  (deployment-target, External Mode dashboard)
%   * p5_soc_emulation    (hybrid Simscape battery + AKF estimator)
%   * p5b_ocv_soc         (OCV-table-based estimator)
%
% Pattern borrowed from TI BQ7971x reference (BMSData.m): parameters live in
% one MATLAB file rather than scattered across mask dialogs. PreloadFcn for
% each model adds /data to path, calls l9962_regmap() into `r`, and
% p4_l9962_params() into `p`. Block parameters then reference p.* and
% r.scales.* by name.
%
% Why split p and r:
%   r = l9962_regmap()   -- vendor-derived register map and ADC scales (read
%                           from the silicon datasheet/exe; do not edit).
%   p = p4_l9962_params() -- application-level constants (cell count, sample
%                           rate, init values, ECM/OCV chemistry tables) that
%                           we own and tune.

%% Pack topology (EVL9962 + emulator)
p.numCells       = 10;                       % Cell channels populated on EVL9962 (Vcell1..10).
p.slaveAddr7bit  = 73;                       % 0x49 — L9962 default 7-bit I2C address (l9962_regmap.SLAVE_ADDR_7BIT).
p.i2cModule      = 'I2C2';                   % STM32 peripheral wired to EVL9962 SDA/SCL on G071RB.

%% Sampling
p.Ts             = 0.1;                      % Telemetry/control loop period [s] -- matches T_MEAS_CYCLE = 5 (100 ms).
p.tMeasCycleCode = 5;                        % CFG1_FILTERS_CYCLES.T_MEAS_CYCLE field code: 5 * 20ms = 100 ms (datasheet).

%% Init register values (Init_L9962 subsystem)
% CFG1_FILTERS_CYCLES = 0x0280
%   T_MEAS_CYCLE = 5 (b11:b7 -> 100ms cycle), CRC_EN = 0, all UVLO masks off.
p.cfg1FiltersCycles = uint16(hex2dec('0280'));

% CFG2_ENABLES = 0x3FFF
%   CC_ACC_EN, CSA_EN, NTC_EN, VB_EN, all 10 VCELL_EN on; SC and OVC off.
%   Verified bit-for-bit against U8JAA_dig_reg_map.csv (project_phase4_wrapup memory).
p.cfg2Enables       = uint16(hex2dec('3FFF'));

%% OV/UV thresholds (only applied when a real pack is connected — leave 0
%  on emulator board so resistor-divider voltages don't trip protection).
p.applyOvUvOnInit = false;
p.vcellOvCode     = 0;                       % VCELL_OV_TH formula: 16*0.00122*code V.
p.vcellUvCode     = 0;
p.vbOvCode        = 0;
p.vbUvCode        = 0;

%% ECM (Thevenin 1-RC) chemistry — must match Simscape Battery Equivalent
%  Circuit block in p5_soc_emulation/VirtualPack so the AKF references the
%  same plant it was tuned against.
p.SOC_vec = [0, 0.10, 0.25, 0.50, 0.75, 0.90, 1.00];
p.T_vec_K = [278, 293, 313];                 % 5 / 20 / 40 degC.
p.OCV_V   = [3.5057, 3.5660, 3.6337, 3.7127, 3.9259, 4.0777, 4.1928];  % per-cell OCV (matches p5b_ocv_table).
p.SOC0    = 0.5;                             % Initial SOC estimate.
p.AH_perCell    = 27.0;                      % Cell capacity [A*hr] — placeholder until real cells specified.
p.cellTempK_init = 298.15;                   % 25 degC reference for AKF thermal input.
p.R0_init_ohm    = 0.01;                     % Initial estimate for Adaptive Kalman R0.

%% Display / dashboard limits (used by build_p4_dashboard)
p.dashVcellMax_V = 5.0;                      % Linear gauge upper bound (>4.2 V max OCV).
p.dashIpackAbs_A = 30.0;                     % Half gauge symmetric range.
p.dashTimeSpan_s = 30;                       % Dashboard scope time span.

end
