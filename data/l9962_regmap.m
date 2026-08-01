function regmap = l9962_regmap()
% L9962_REGMAP  ST L9962 register map for the EVL9962 evaluation kit.
%
% SOURCE: register definitions string-mined from L9962Demo.exe (STSW-L9962
% v1.x, installed at C:\Program Files (x86)\STMicroelectronics\L9962 Demo Tool).
% Raw rows preserved at .tmp_extract\L9962Demo_csv_rows.txt (305 rows, 56
% registers). Cross-checked against the body text of References\l9962.pdf —
% see notes by individual fields where the exe and the datasheet disagree.
%
% Returned struct shape:
%   regmap.SLAVE_ADDR_7BIT          7-bit I2C address (0x49 default).
%   regmap.regs.<NAME>.addr         8-bit register address.
%   regmap.regs.<NAME>.fields.<F>   field metadata struct:
%       .bitstart  LSB position    0..15
%       .bitwidth  field width     1..16 bits
%       .reset     POR reset code  decimal (NaN if datasheet marks 'X')
%       .access    'RO' | 'RW' | 'WO' | 'RLW'
%       .enc       'STATE' | 'VALUE' | 'FORMULA' | 'NA'
%       .payload   encoding payload (formula text, state map, etc.)
%       .unit      engineering unit ('', 'V', 'mV', 'ms', 'us', 'C', 'A', ...)
%       .comment   datasheet/exe comment
%   regmap.scales.<NAME>            scale constants used in firmware.
%
% IMPORTANT — field encoding semantics:
%   When .enc == 'FORMULA', .payload is the engineering-unit conversion as
%   originally written by ST; the literal '%CODE%' is the field's raw integer
%   readout. Compute physical = eval(strrep(payload,'%CODE%',num2str(code))).
%   When .enc == 'STATE', .payload is the symbolic-state mapping.
%
% IMPORTANT — discrepancies recorded so we don't silently pick one:
%   * T_MEAS_CYCLE: exe says 10*CODE ms; l9962.pdf Table 9 (lines 1228-1234
%     of l9962.txt) says 20*CODE ms with range 20-620 ms. ST's own CSV row
%     for T_SC_FILTER carries a comment: 'Spreadsheet of registers and DS
%     calculations are different - Jen following up on which is correct'
%     -- so ST acknowledges the divergence. Trust the datasheet (20*CODE
%     for now); revisit when ST hands over the corrected map.
%   * VCUR_RES (current LSB) is NOT in the exe-mined CSV either; only the
%     CC_INST_MEAS formula carries it inline ('(%CODE% * 0.000009155)/0.001'
%     -> 9.155 uV/LSB on the shunt -> divided by 5 mOhm gives current).
%     Captured in regmap.scales.CC_INST_VOLTAGE_RES_V.

regmap.SLAVE_ADDR_7BIT = uint8(hex2dec('49'));   % L9962 default 7-bit address (l9962.pdf line 3777, also DEV_ADDR_ID reset = 0x49).
regmap.I2C_FAST_HZ_MAX = 400e3;                  % l9962.pdf Table 29 line 3870.
regmap.I2C_FAST_HZ_MIN = 80e3;                   % l9962.pdf Table 29 line 3870.
regmap.CRC_POLY        = uint16(263);             % 0x107 = x^8+x^2+x+1, init 0 (l9962.pdf 3793-3794). Optional, off at POR.

% Hardware constants the firmware needs:
regmap.scales.VCELL_RES_V          = 1.22e-3;     % 12-bit VCELL ADC LSB; Table 8 lines 1583-1638. Confirms exe-CSV formula '%CODE% *1.22 mV'.
regmap.scales.VB_RES_V             = 12.2e-3;     % VB ADC LSB derived from exe-CSV row 215: '%CODE% *12.2 mV'.
regmap.scales.NTC_RES_V            = 0.806e-3;    % NTC channel LSB derived from exe-CSV row 218: '0.806*%CODE% mV'.
regmap.scales.DIE_TEMP_OFFSET_C    = 343.165;     % exe-CSV row 221: 343.165 - %CODE%*0.196 (degC).
regmap.scales.DIE_TEMP_SLOPE_C     = -0.196;
regmap.scales.CC_INST_VOLTAGE_RES_V= 9.155e-6;    % exe-CSV row 287: I_meas[A] = (%CODE%*9.155e-6)/R_shunt.
regmap.scales.SHUNT_OHMS           = 5e-3;        % EVL9962 R19||R20 = 10 mOhm || 10 mOhm; UM3587 sec 2.2.1.
regmap.scales.OV_TH_LSB_V          = 16*1.22e-3;  % VCELL_OV_TH formula 16*0.00122*CODE V.
regmap.scales.UV_TH_LSB_V          = 16*1.22e-3;  % VCELL_UV_TH same scale.
regmap.scales.VB_OV_TH_LSB_V       = 16*12.2e-3;  % VB_OV_TH formula 16*0.0122*CODE V.

% T_MEAS_CYCLE: exe says 10ms*CODE, datasheet (Table 9) says 20ms*CODE.
% Use datasheet until ST resolves; flag both for visibility.
regmap.scales.T_MEAS_CYCLE_MS_PER_CODE_DS  = 20;  % datasheet (preferred)
regmap.scales.T_MEAS_CYCLE_MS_PER_CODE_EXE = 10;  % exe register-map disagrees
regmap.scales.T_MEAS_CYCLE_MS_PER_CODE     = 20;  % active value

regmap.regs = struct();

% 0x0 - CHIPID
regmap.regs.CHIPID.addr = uint8(0x0);
regmap.regs.CHIPID.fields = struct();
regmap.regs.CHIPID.fields.UNUSED_B8 = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.CHIPID.fields.SILICON_ID = struct('bitstart',4,'bitwidth',4,'reset',NaN,'access','RO','enc','VALUE','payload','$CODE$','unit','','comment','');
regmap.regs.CHIPID.fields.METAL_ID = struct('bitstart',0,'bitwidth',4,'reset',NaN,'access','RO','enc','VALUE','payload','$CODE$','unit','','comment','');

% 0x01 - CFG3_ACT
regmap.regs.CFG3_ACT.addr = uint8(0x01);
regmap.regs.CFG3_ACT.fields = struct();
regmap.regs.CFG3_ACT.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.CFG3_ACT.fields.CHG_ON = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.DCHG_ON = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL10_ON = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL9_ON = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL8_ON = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL7_ON = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL6_ON = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL5_ON = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL4_ON = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL3_ON = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL2_ON = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');
regmap.regs.CFG3_ACT.fields.BAL1_ON = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','On=1, Off=0','unit','','comment','');

% 0x02 - CFG1_FILTERS_CYCLES
regmap.regs.CFG1_FILTERS_CYCLES.addr = uint8(0x02);
regmap.regs.CFG1_FILTERS_CYCLES.fields = struct();
regmap.regs.CFG1_FILTERS_CYCLES.fields.VB_UVLO_EN = struct('bitstart',15,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG1_FILTERS_CYCLES.fields.VB_UVLO_PRDRV_MSK = struct('bitstart',14,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CFG1_FILTERS_CYCLES.fields.VB_UVLO_FAULTN_MSK = struct('bitstart',13,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CFG1_FILTERS_CYCLES.fields.CRC_EN = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG1_FILTERS_CYCLES.fields.T_MEAS_CYCLE = struct('bitstart',7,'bitwidth',5,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','10*%CODE%','unit','ms','comment','');
regmap.regs.CFG1_FILTERS_CYCLES.fields.T_CUR_FILTER = struct('bitstart',5,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','4.22=0, 8.44=1, 16.89=2, 33.79=3','unit','ms','comment','');
regmap.regs.CFG1_FILTERS_CYCLES.fields.T_SC_FILTER_MIN_MAX = struct('bitstart',2,'bitwidth',3,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','(32; 64)=0, (48; 112)=1, (80; 208)=2, (144; 400)=3, (272; 784)=4','unit','us','comment','filter = 64us*(1+Code)');
regmap.regs.CFG1_FILTERS_CYCLES.fields.TCELL_FILTER = struct('bitstart',0,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','0.8=0, 1.31=1, 4.38=2, 16.67=3','unit','ms','comment','');

% 0x03 - DEV_ADDR
regmap.regs.DEV_ADDR.addr = uint8(0x03);
regmap.regs.DEV_ADDR.fields = struct();
regmap.regs.DEV_ADDR.fields.UNUSED_B7 = struct('bitstart',7,'bitwidth',9,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.DEV_ADDR.fields.DEV_ADDR_ID = struct('bitstart',0,'bitwidth',7,'reset',uint16(hex2dec('49')),'access','RO','enc','VALUE','payload','$CODE$','unit','','comment','reset value is actually what was written into NVM at EWS');

% 0x04 - CFG2_ENABLES
regmap.regs.CFG2_ENABLES.addr = uint8(0x04);
regmap.regs.CFG2_ENABLES.fields = struct();
regmap.regs.CFG2_ENABLES.fields.SC_EN = struct('bitstart',15,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.OVC_EN = struct('bitstart',14,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.CC_ACC_EN = struct('bitstart',13,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.CSA_EN = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('1')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.NTC_EN = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('1')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VB_EN = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_10 = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_9 = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_8 = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_7 = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_6 = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_5 = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_4 = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_3 = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_2 = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');
regmap.regs.CFG2_ENABLES.fields.VCELL_EN_1 = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Enable=1, Disable=0','unit','','comment','');

% 0x05 - CSA_GAIN_FACTOR
regmap.regs.CSA_GAIN_FACTOR.addr = uint8(0x05);
regmap.regs.CSA_GAIN_FACTOR.fields = struct();
regmap.regs.CSA_GAIN_FACTOR.fields.CSA_GAIN_FACTOR = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('8000')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x06 - VCELL_OV_TH
regmap.regs.VCELL_OV_TH.addr = uint8(0x06);
regmap.regs.VCELL_OV_TH.fields = struct();
regmap.regs.VCELL_OV_TH.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL_OV_TH.fields.NCELL_OV_CNT_TH = struct('bitstart',8,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VCELL_OV_TH.fields.VCELL_OV_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*0.00122* %CODE%','unit','V','comment','');

% 0x07 - VCELL_UV_TH
regmap.regs.VCELL_UV_TH.addr = uint8(0x07);
regmap.regs.VCELL_UV_TH.fields = struct();
regmap.regs.VCELL_UV_TH.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL_UV_TH.fields.NCELL_UV_CNT_TH = struct('bitstart',8,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VCELL_UV_TH.fields.VCELL_UV_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*0.00122* %CODE%','unit','V','comment','');

% 0x08 - VCELL_SEVERE_DELTA_THRS
regmap.regs.VCELL_SEVERE_DELTA_THRS.addr = uint8(0x08);
regmap.regs.VCELL_SEVERE_DELTA_THRS.fields = struct();
regmap.regs.VCELL_SEVERE_DELTA_THRS.fields.VCELL_SEVERE_UV_DELTA_TH = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*0.00122*%CODE% ','unit','V','comment','');
regmap.regs.VCELL_SEVERE_DELTA_THRS.fields.VCELL_SEVERE_OV_DELTA_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*0.00122*%CODE% ','unit','V','comment','');

% 0x09 - VCELL_BAL_UV_DELTA_TH
regmap.regs.VCELL_BAL_UV_DELTA_TH.addr = uint8(0x09);
regmap.regs.VCELL_BAL_UV_DELTA_TH.fields = struct();
regmap.regs.VCELL_BAL_UV_DELTA_TH.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL_BAL_UV_DELTA_TH.fields.NCELL_BAL_UV_CNT_TH = struct('bitstart',8,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VCELL_BAL_UV_DELTA_TH.fields.VCELL_BAL_UV_DELTA_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*0.00122*%CODE%','unit','V','comment','');

% 0x0A - VB_OV_TH
regmap.regs.VB_OV_TH.addr = uint8(0x0A);
regmap.regs.VB_OV_TH.fields = struct();
regmap.regs.VB_OV_TH.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VB_OV_TH.fields.NVB_OV_CNT_TH = struct('bitstart',8,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VB_OV_TH.fields.VB_OV_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*.0122*%CODE%','unit','V','comment','');

% 0x0B - VB_UV_TH
regmap.regs.VB_UV_TH.addr = uint8(0x0B);
regmap.regs.VB_UV_TH.fields = struct();
regmap.regs.VB_UV_TH.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VB_UV_TH.fields.NVB_UV_CNT_TH = struct('bitstart',8,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VB_UV_TH.fields.VB_UV_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*.0122*%CODE%','unit','V','comment','');

% 0x0C - VB_SUM_MAX_DIFF_TH
regmap.regs.VB_SUM_MAX_DIFF_TH.addr = uint8(0x0C);
regmap.regs.VB_SUM_MAX_DIFF_TH.fields = struct();
regmap.regs.VB_SUM_MAX_DIFF_TH.fields.UNUSED_B8 = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VB_SUM_MAX_DIFF_TH.fields.VB_SUM_MAX_DIFF_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','16*0.0122*%CODE%','unit','V','comment','');

% 0x0D - VNTC_OT_TH
regmap.regs.VNTC_OT_TH.addr = uint8(0x0D);
regmap.regs.VNTC_OT_TH.fields = struct();
regmap.regs.VNTC_OT_TH.fields.NNTC_OT_CNT_TH = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VNTC_OT_TH.fields.NTC_OT_TH = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload',' 0.000806*%CODE%','unit','V','comment','');

% 0x0E - VNTC_UT_TH
regmap.regs.VNTC_UT_TH.addr = uint8(0x0E);
regmap.regs.VNTC_UT_TH.fields = struct();
regmap.regs.VNTC_UT_TH.fields.NNTC_UT_CNT_TH = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','VALUE','payload','$CODE$','unit',' Events','comment','');
regmap.regs.VNTC_UT_TH.fields.NTC_UT_TH = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload',' 0.000806*%CODE%','unit','V','comment','');

% 0x0F - VNTC_SEVERE_OT_DELTA_TH
regmap.regs.VNTC_SEVERE_OT_DELTA_TH.addr = uint8(0x0F);
regmap.regs.VNTC_SEVERE_OT_DELTA_TH.fields = struct();
regmap.regs.VNTC_SEVERE_OT_DELTA_TH.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VNTC_SEVERE_OT_DELTA_TH.fields.NTC_SEVERE_OT_DELTA_TH = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','0.000806*%CODE%','unit','V','comment','');

% 0x10 - OVC_THRESHOLDS
regmap.regs.OVC_THRESHOLDS.addr = uint8(0x10);
regmap.regs.OVC_THRESHOLDS.fields = struct();
regmap.regs.OVC_THRESHOLDS.fields.OVC_DCHG_TH = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','128*0.0091552734375*%CODE%','unit','mV','comment','range = 0 to FSR , fail for Curr > OVC_CHG_TH , resolution_CSA*128*Code');
regmap.regs.OVC_THRESHOLDS.fields.OVC_CHG_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','(-128*0.0091552734375*%CODE%)','unit','mV','comment','range = 0 to -FSR , fail for Curr < -OVC_CHG_TH , resolution_CSA*128*Code');

% 0x11 - PERSISTENT_OVC_THRESHOLDS
regmap.regs.PERSISTENT_OVC_THRESHOLDS.addr = uint8(0x11);
regmap.regs.PERSISTENT_OVC_THRESHOLDS.fields = struct();
regmap.regs.PERSISTENT_OVC_THRESHOLDS.fields.UNUSED_B8 = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.PERSISTENT_OVC_THRESHOLDS.fields.PERSIST_OVC_TH = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','0.0091552734375*%CODE%','unit','mV','comment','range = 0 to FSR , fail for Curr > PERSIST_OVC_TH , resolution_CSA*Code');

% 0x12 - SC_THRESHOLD
regmap.regs.SC_THRESHOLD.addr = uint8(0x12);
regmap.regs.SC_THRESHOLD.fields = struct();
regmap.regs.SC_THRESHOLD.fields.UNUSED_B8 = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.SC_THRESHOLD.fields.SC_PERSIST_TH = struct('bitstart',4,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','50+15*%CODE%','unit','mV','comment','range = 0 to FSR , fail for Curr > SC_TH (DCHG) , value=50mV+15mV*Code');
regmap.regs.SC_THRESHOLD.fields.SC_TH = struct('bitstart',0,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RW','enc','FORMULA','payload','50+15*%CODE%','unit','mV','comment','range = 0 to FSR , fail for Curr > SC_TH (DCHG) , value=50mV+15mV*Code');

% 0x13 - TO_PRDRV_BAL_MSK
regmap.regs.TO_PRDRV_BAL_MSK.addr = uint8(0x13);
regmap.regs.TO_PRDRV_BAL_MSK.fields = struct();
regmap.regs.TO_PRDRV_BAL_MSK.fields.UNUSED_B13 = struct('bitstart',13,'bitwidth',3,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.NTC_UT_DCHG_MSK = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.VB_SUM_CHECK_BAL_MSK = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.DIE_OT_PRDRV_MSK = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.NTC_SEVERE_OT_BAL_MSK = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.BAL_UV_BAL_MSK = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.NTC_UT_CHG_MSK = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.NTC_OT_PRDRV_MSK = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.VB_OV_PRDRV_MSK = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.VB_UV_PRDRV_MSK = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.CELL_SEVERE_OV_PRDRV_MSK = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.CELL_OV_PRDRV_MSK = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.CELL_SEVERE_UV_PRDRV_MSK = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_PRDRV_BAL_MSK.fields.CELL_UV_PRDRV_MSK = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');

% 0x14 - TO_FUSE_RST_MSK
regmap.regs.TO_FUSE_RST_MSK.addr = uint8(0x14);
regmap.regs.TO_FUSE_RST_MSK.fields = struct();
regmap.regs.TO_FUSE_RST_MSK.fields.UNUSED_B13 = struct('bitstart',13,'bitwidth',3,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.DIE_OT_DCHG_MSK = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.NTC_SEVERE_OT_DCHG_MSK = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.VB_SUM_CHECK_DCHG_MSK = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.DIE_OT_CHG_MSK = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.NTC_SEVERE_OT_CHG_MSK = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.VB_SUM_CHECK_CHG_MSK = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.VB_OV_RST_MSK = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.CELL_SEVERE_OV_RST_MSK = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.CELL_OV_RST_MSK = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.NTC_SEVERE_OT_FUSE_MSK = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.VB_SUM_CHECK_FUSE_MSK = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.CELL_SEVERE_OV_FUSE_MSK = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FUSE_RST_MSK.fields.CELL_SEVERE_UV_FUSE_MSK = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');

% 0x15 - TO_FAULTN_MSK
regmap.regs.TO_FAULTN_MSK.addr = uint8(0x15);
regmap.regs.TO_FAULTN_MSK.fields = struct();
regmap.regs.TO_FAULTN_MSK.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.DIE_OT_FAULTN_MSK = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.NTC_UT_FAULTN_MSK = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.NTC_SEVERE_OT_FAULTN_MSK = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.NTC_OT_FAULTN_MSK = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.VB_SUM_CHECK_FAULTN_MSK = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.VB_OV_FAULTN_MSK = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.VB_UV_FAULTN_MSK = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.BAL_UV_FAULTN_MSK = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.CELL_SEVERE_OV_FAULTN_MSK = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.CELL_OV_FAULTN_MSK = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.CELL_SEVERE_UV_FAULTN_MSK = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.TO_FAULTN_MSK.fields.CELL_UV_FAULTN_MSK = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');

% 0x16 - CURR_MSK
regmap.regs.CURR_MSK.addr = uint8(0x16);
regmap.regs.CURR_MSK.fields = struct();
regmap.regs.CURR_MSK.fields.UNUSED_B14 = struct('bitstart',14,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.CURR_MSK.fields.CHG_HS_LS = struct('bitstart',13,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','High Side=1, Low Side=0','unit','','comment','');
regmap.regs.CURR_MSK.fields.DCHG_HS_LS = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','High Side=1, Low Side=0','unit','','comment','');
regmap.regs.CURR_MSK.fields.PERSIST_OVC_DCHG_FAULTN_MSK = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.PERSIST_OVC_CHG_FAULTN_MSK = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.PERSIST_SC_DCHG_FAULTN_MSK = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.SC_DCHG_FAULTN_MSK = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.OVC_DCHG_FAULTN_MSK = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.OVC_CHG_FAULTN_MSK = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.PERSIST_SC_DCHG_FUSE_MSK = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.PERSIST_OVC_DCHG_FUSE_MSK = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.PERSIST_OVC_CHG_FUSE_MSK = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.SC_DCHG_PRDRV_MSK = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.OVC_DCHG_PRDRV_MSK = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');
regmap.regs.CURR_MSK.fields.OVC_CHG_PRDRV_MSK = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RW','enc','STATE','payload','Off=0, On=1','unit','','comment','');

% 0x17 - MANUFACTURER_NAME_MSB
regmap.regs.MANUFACTURER_NAME_MSB.addr = uint8(0x17);
regmap.regs.MANUFACTURER_NAME_MSB.fields = struct();
regmap.regs.MANUFACTURER_NAME_MSB.fields.MANUFACTURER_NAME_LSB = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x18 - MANUFACTURER_NAME_LSB
regmap.regs.MANUFACTURER_NAME_LSB.addr = uint8(0x18);
regmap.regs.MANUFACTURER_NAME_LSB.fields = struct();
regmap.regs.MANUFACTURER_NAME_LSB.fields.MANUFACTURER_NAME_MSB = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x19 - MANUFACTURING_DATE
regmap.regs.MANUFACTURING_DATE.addr = uint8(0x19);
regmap.regs.MANUFACTURING_DATE.fields = struct();
regmap.regs.MANUFACTURING_DATE.fields.MANUFACTURING_DATE = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x1A - FIRST_USAGE_DATE
regmap.regs.FIRST_USAGE_DATE.addr = uint8(0x1A);
regmap.regs.FIRST_USAGE_DATE.fields = struct();
regmap.regs.FIRST_USAGE_DATE.fields.FIRST_USAGE_DATE = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x1B - SERIAL_NUMBER_MSB
regmap.regs.SERIAL_NUMBER_MSB.addr = uint8(0x1B);
regmap.regs.SERIAL_NUMBER_MSB.fields = struct();
regmap.regs.SERIAL_NUMBER_MSB.fields.SERIAL_NUMBER_MSB = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x1C - SERIAL_NUMBER_LSB
regmap.regs.SERIAL_NUMBER_LSB.addr = uint8(0x1C);
regmap.regs.SERIAL_NUMBER_LSB.fields = struct();
regmap.regs.SERIAL_NUMBER_LSB.fields.SERIAL_NUMBER_LSB = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x1D - DEVICE_NAME_MSB
regmap.regs.DEVICE_NAME_MSB.addr = uint8(0x1D);
regmap.regs.DEVICE_NAME_MSB.fields = struct();
regmap.regs.DEVICE_NAME_MSB.fields.DEVICE_NAME_MSB = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x1E - DEVICE_NAME_LSB
regmap.regs.DEVICE_NAME_LSB.addr = uint8(0x1E);
regmap.regs.DEVICE_NAME_LSB.fields = struct();
regmap.regs.DEVICE_NAME_LSB.fields.DEVICE_NAME_LSB = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RW','enc','NA','payload','','unit','','comment','Range 0000-FFFF');

% 0x1F - NVM_1
regmap.regs.NVM_1.addr = uint8(0x1F);
regmap.regs.NVM_1.fields = struct();
regmap.regs.NVM_1.fields.UNUSED_B5 = struct('bitstart',5,'bitwidth',11,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.NVM_1.fields.NVM_UPLOADS_COUNT = struct('bitstart',0,'bitwidth',5,'reset',uint16(hex2dec('0')),'access','RO','enc','VALUE','payload','$CODE$','unit','','comment','equal to number of uploads already done (spec max = 16)');

% 0x20 - NVM_2
regmap.regs.NVM_2.addr = uint8(0x20);
regmap.regs.NVM_2.fields = struct();
regmap.regs.NVM_2.fields.NVM_WRITE_READ_CODE_CMD = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','WO','enc','STATE','payload','Download=0x5555,Upload=0xAAAA','unit','','comment','When written to 5555 it triggers the NVM download (the whole NVM content), when written to AAAA it triggers the upload from Offset sector to Offset sector + Num_write_sectors');

% 0x21 - VCELL1
regmap.regs.VCELL1.addr = uint8(0x21);
regmap.regs.VCELL1.fields = struct();
regmap.regs.VCELL1.fields.CRC_CFG_FAIL = struct('bitstart',15,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RO','enc','STATE','payload','OK=0, FAIL=1','unit','','comment','Error NVM CRC for sectors that contain configuration');
regmap.regs.VCELL1.fields.CRC_TRIM_CAL_FAIL = struct('bitstart',14,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RO','enc','STATE','payload','OK=0, FAIL=1','unit','','comment','Error NVM CRC for sectors that contain trimming and/or calibration');
regmap.regs.VCELL1.fields.GO2SHIP = struct('bitstart',12,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','WO','enc','VALUE','payload','$CODE$','unit','','comment','');
regmap.regs.VCELL1.fields.VCELL1_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x22 - VCELL2
regmap.regs.VCELL2.addr = uint8(0x22);
regmap.regs.VCELL2.fields = struct();
regmap.regs.VCELL2.fields.UNUSED_B14 = struct('bitstart',14,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL2.fields.GO2STBY = struct('bitstart',12,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','WO','enc','VALUE','payload','$CODE$','unit','','comment','');
regmap.regs.VCELL2.fields.VCELL2_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x23 - VCELL3
regmap.regs.VCELL3.addr = uint8(0x23);
regmap.regs.VCELL3.fields = struct();
regmap.regs.VCELL3.fields.UNUSED_B14 = struct('bitstart',14,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL3.fields.FUSE_TRIG_ARM = struct('bitstart',12,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','WO','enc','VALUE','payload','$CODE$','unit','','comment','');
regmap.regs.VCELL3.fields.VCELL3_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x24 - VCELL4
regmap.regs.VCELL4.addr = uint8(0x24);
regmap.regs.VCELL4.fields = struct();
regmap.regs.VCELL4.fields.UNUSED_B14 = struct('bitstart',14,'bitwidth',2,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL4.fields.FUSE_TRIG_FIRE = struct('bitstart',12,'bitwidth',2,'reset',uint16(hex2dec('1')),'access','RW','enc','VALUE','payload','$CODE$','unit','','comment','01: FUSE off, 10: FUSE on when FUSE_ARM=10 within FUSE timeout');
regmap.regs.VCELL4.fields.VCELL4_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x25 - VCELL5
regmap.regs.VCELL5.addr = uint8(0x25);
regmap.regs.VCELL5.fields = struct();
regmap.regs.VCELL5.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL5.fields.VCELL5_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x26 - VCELL6
regmap.regs.VCELL6.addr = uint8(0x26);
regmap.regs.VCELL6.fields = struct();
regmap.regs.VCELL6.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL6.fields.VCELL6_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x27 - VCELL7
regmap.regs.VCELL7.addr = uint8(0x27);
regmap.regs.VCELL7.fields = struct();
regmap.regs.VCELL7.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL7.fields.VCELL7_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x28 - VCELL8
regmap.regs.VCELL8.addr = uint8(0x28);
regmap.regs.VCELL8.fields = struct();
regmap.regs.VCELL8.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL8.fields.VCELL8_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x29 - VCELL9
regmap.regs.VCELL9.addr = uint8(0x29);
regmap.regs.VCELL9.fields = struct();
regmap.regs.VCELL9.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL9.fields.VCELL9_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x2A - VCELL10
regmap.regs.VCELL10.addr = uint8(0x2A);
regmap.regs.VCELL10.fields = struct();
regmap.regs.VCELL10.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VCELL10.fields.VCELL10_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x2B - VCELLSUM
regmap.regs.VCELLSUM.addr = uint8(0x2B);
regmap.regs.VCELLSUM.fields = struct();
regmap.regs.VCELLSUM.fields.VCELLSUM_MEAS = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *1.22','unit','mV','comment','');

% 0x2C - VB
regmap.regs.VB.addr = uint8(0x2C);
regmap.regs.VB.fields = struct();
regmap.regs.VB.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.VB.fields.VB_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','%CODE% *12.2','unit','mV','comment','');

% 0x2D - NTC_GPIO
regmap.regs.NTC_GPIO.addr = uint8(0x2D);
regmap.regs.NTC_GPIO.fields = struct();
regmap.regs.NTC_GPIO.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.NTC_GPIO.fields.NTC_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','0.806*%CODE%','unit','mV','comment','');

% 0x2E - DIE_TEMP
regmap.regs.DIE_TEMP.addr = uint8(0x2E);
regmap.regs.DIE_TEMP.fields = struct();
regmap.regs.DIE_TEMP.fields.UNUSED_B12 = struct('bitstart',12,'bitwidth',4,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.DIE_TEMP.fields.DIE_TEMP_MEAS = struct('bitstart',0,'bitwidth',12,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','343.165 - (%CODE%  * 0.196)','unit',' C','comment','');

% 0x2F - DIAG_OV_OT_UT
regmap.regs.DIAG_OV_OT_UT.addr = uint8(0x2F);
regmap.regs.DIAG_OV_OT_UT.fields = struct();
regmap.regs.DIAG_OV_OT_UT.fields.DIE_OT = struct('bitstart',15,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.NTC_UT = struct('bitstart',14,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.NTC_SEVERE_OT = struct('bitstart',13,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.NTC_OT = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.VB_SUM_CHECK_FAIL = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.V_SEVERE_CELL5_OV = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.V_SEVERE_CELL4_OV = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.V_SEVERE_CELL3_OV = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.V_SEVERE_CELL2_OV = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.V_SEVERE_CELL1_OV = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.VB_OV = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.CELL5_OV = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.CELL4_OV = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.CELL3_OV = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.CELL2_OV = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT.fields.CELL1_OV = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');

% 0x30 - DIAG_OV_OT_UT_C6_10
regmap.regs.DIAG_OV_OT_UT_C6_10.addr = uint8(0x30);
regmap.regs.DIAG_OV_OT_UT_C6_10.fields = struct();
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.UNUSED_B11 = struct('bitstart',11,'bitwidth',5,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.V_SEVERE_CELL10_OV = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.V_SEVERE_CELL9_OV = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.V_SEVERE_CELL8_OV = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.V_SEVERE_CELL7_OV = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.V_SEVERE_CELL6_OV = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.UNUSED_B5 = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.CELL10_OV = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.CELL9_OV = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.CELL8_OV = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.CELL7_OV = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_OV_OT_UT_C6_10.fields.CELL6_OV = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');

% 0x31 - DIAG_UV
regmap.regs.DIAG_UV.addr = uint8(0x31);
regmap.regs.DIAG_UV.fields = struct();
regmap.regs.DIAG_UV.fields.V_SEVERE_CELL5_UV = struct('bitstart',15,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.V_SEVERE_CELL4_UV = struct('bitstart',14,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.V_SEVERE_CELL3_UV = struct('bitstart',13,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.V_SEVERE_CELL2_UV = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.V_SEVERE_CELL1_UV = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.VB_UV = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.BAL5_UV = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.BAL4_UV = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.BAL3_UV = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.BAL2_UV = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.BAL1_UV = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.CELL5_UV = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.CELL4_UV = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.CELL3_UV = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.CELL2_UV = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV.fields.CELL1_UV = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');

% 0x32 - DIAG_UV_C6_C10
regmap.regs.DIAG_UV_C6_C10.addr = uint8(0x32);
regmap.regs.DIAG_UV_C6_C10.fields = struct();
regmap.regs.DIAG_UV_C6_C10.fields.V_SEVERE_CELL10_UV = struct('bitstart',15,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.V_SEVERE_CELL9_UV = struct('bitstart',14,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.V_SEVERE_CELL8_UV = struct('bitstart',13,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.V_SEVERE_CELL7_UV = struct('bitstart',12,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.V_SEVERE_CELL6_UV = struct('bitstart',11,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.VB_UVLO = struct('bitstart',10,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.BAL10_UV = struct('bitstart',9,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.BAL9_UV = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.BAL8_UV = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.BAL7_UV = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.BAL6_UV = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.CELL10_UV = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.CELL9_UV = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.CELL8_UV = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.CELL7_UV = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_UV_C6_C10.fields.CELL6_UV = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');

% 0x33 - CC_INST_MEAS
regmap.regs.CC_INST_MEAS.addr = uint8(0x33);
regmap.regs.CC_INST_MEAS.fields = struct();
regmap.regs.CC_INST_MEAS.fields.CC_CUR_INST_MEAS = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RO','enc','FORMULA','payload','(%CODE% * 0.000009155)/0.001','unit',' A','comment','');

% 0x34 - CC_ACC_MSB
regmap.regs.CC_ACC_MSB.addr = uint8(0x34);
regmap.regs.CC_ACC_MSB.fields = struct();
regmap.regs.CC_ACC_MSB.fields.CC_ACC_MSB_23_8 = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','RLW','enc','VALUE','payload','$CODE$','unit',' counts','comment','');

% 0x35 - CC_ACC_LSB_CNTR
regmap.regs.CC_ACC_LSB_CNTR.addr = uint8(0x35);
regmap.regs.CC_ACC_LSB_CNTR.fields = struct();
regmap.regs.CC_ACC_LSB_CNTR.fields.CC_ACC_LSB_7_0 = struct('bitstart',8,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RLW','enc','VALUE','payload','$CODE$','unit',' counts','comment','');
regmap.regs.CC_ACC_LSB_CNTR.fields.CC_SAMPLE_CNT = struct('bitstart',0,'bitwidth',8,'reset',uint16(hex2dec('0')),'access','RLW','enc','VALUE','payload','$CODE$','unit',' counts','comment','');

% 0x36 - DIAG_CURR
regmap.regs.DIAG_CURR.addr = uint8(0x36);
regmap.regs.DIAG_CURR.fields = struct();
regmap.regs.DIAG_CURR.fields.UNUSED_B9 = struct('bitstart',9,'bitwidth',7,'reset',uint16(hex2dec('0')),'access','RO','enc','NA','payload','','unit','','comment','');
regmap.regs.DIAG_CURR.fields.FAULTN_EXT = struct('bitstart',8,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.FUSE_EXT = struct('bitstart',7,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RO','enc','VALUE','payload','$CODE$','unit','','comment','');
regmap.regs.DIAG_CURR.fields.PERSIST_SC_DCHG = struct('bitstart',6,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.SC_DCHG = struct('bitstart',5,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.PERSIST_OVC_DCHG = struct('bitstart',4,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.PERSIST_OVC_CHG = struct('bitstart',3,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.OVC_DCHG = struct('bitstart',2,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.OVC_CHG = struct('bitstart',1,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RLW','enc','STATE','payload','No Fault=0, Fault=1','unit','','comment','');
regmap.regs.DIAG_CURR.fields.CC_SAT = struct('bitstart',0,'bitwidth',1,'reset',uint16(hex2dec('0')),'access','RO','enc','VALUE','payload','$CODE$','unit','','comment','');

% 0xFE - TM_REG
regmap.regs.TM_REG.addr = uint8(0xFE);
regmap.regs.TM_REG.fields = struct();
regmap.regs.TM_REG.fields.TM_REG = struct('bitstart',0,'bitwidth',16,'reset',uint16(hex2dec('0')),'access','WO','enc','NA','payload','','unit','','comment','');

end