# STMicroelectronics L9962/L9961 (L996x) BMS support in MathWorks STM32 Microcontroller Blockset

[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=MWSaipraveen/Support-for-L996x-BMS-in-STM32-Blockset)

This repository contains a Simulink example for reading telemetry from an
STMicroelectronics L996x battery management system (BMS) evaluation board with
an STM32 NUCLEO-G071RB board. The example is currently scoped to L9962 and the
EVL9962 evaluation board.

Using STM32™ Microcontroller Blockset with this example helps you move BMS
bring-up into a Simulink workflow. You can configure the STM32 target, deploy
generated code, read L9962 registers over I2C, convert raw register values to
engineering units, and monitor live telemetry with External Mode. This avoids
starting from low-level STM32 firmware, register decoding, and custom dashboard
code when you need to validate L9962 cell voltages, pack measurements, current
measurements, temperature channels, and fault indicators on hardware.

![L9962 telemetry model and External Mode dashboard](images/ModelImage.png)

## Requirements

### Required products and add-ons

- MATLAB&reg; R2026a
- Simulink&reg;
- Simulink&reg; Coder&trade;
- Embedded Coder&reg;
- STM32 Microcontroller Blockset

### Required hardware and software

- STMicroelectronics NUCLEO-G071RB development board
- STMicroelectronics EVL9962 L9962 evaluation board
- USB cable for ST-LINK programming, power, and serial External Mode
- EVL9962-compatible cell emulator or safe bench setup for BMS telemetry testing
- STM32CubeMX installation compatible with STM32 Microcontroller Blockset

(Before connecting a live battery pack, validate the example with the EVL9962
evaluation setup and follow the safety guidance from STMicroelectronics.)

## Getting Started

1. Open MATLAB R2026a and navigate to the folder with the contents of this repository.

2. Connect the NUCLEO-G071RB board to the EVL9962 board through the Morpho
   headers. Keep the default EVL9962 jumpers for I2C, WAKEUP, NSHIP, RDY,
   FAULTN, and FAULTN_SAFE routing.

3. Connect the NUCLEO-G071RB board to the host computer over USB.

4. The I2C ping model reads the L9962 `CHIPID` register at 7-bit I2C address
   `0x49`. A zero I2C status indicates a successful read. 

5. Use the Hardware tab in the the telemetry Simulink model to deploy the model and monitor live signals
   with External Mode. The dashboard shows cell voltages, pack voltage, pack
   current, die temperature, NTC measurements, coulomb-counter values, and L9962
   fault flags.

## License

The license is available in the License.txt file in this GitHub repository.
