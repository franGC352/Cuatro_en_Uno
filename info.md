# How it works
Four independent digital designs share the Tiny Tapeout interface. UIO7:UIO6 select 00 hydraulic fault, 01 XY pantograph, 10 velocity monitor, or 11 tank controller. Only the selected mode drives the dedicated outputs. Other sequential blocks are held in reset. Clock: 10 MHz. Tile request: 1x1 GF180MCU; physical fit not yet verified.

## How to test
Keep actuators disconnected or externally inhibited during mode changes. Assert rst_n=0, set UIO7:UIO6 and the input signals, assert ena=1, provide at least five clock cycles, release rst_n and wait five cycles. Do not change the selector during operation. Repeat the reset procedure to change mode. Outputs are zero during reset or when ena=0; UIO output drivers are disabled. Do not interpret these zeroes as safety certification. Use independent safety interlocks for real pumps and machinery.

| Pin | 00 Hydraulic | 01 Pantograph | 10 Velocity | 11 Tank |
| --- | --- | --- | --- | --- |
| UI0 | pressure low | move X | bit 0 | min level reached |
| UI1 | pressure high | move Y | bit 1 | max level reached |
| UI2 | flow low | encoder X | bit 2 | water available |
| UI3 | flow high | encoder Y | bit 3 | enable pump control |
| UI4 | unused | limit X+ | bit 4 | alarm reset |
| UI5 | unused | limit X- | bit 5 | unused |
| UI6 | unused | limit Y+ | bit 6 | unused |
| UI7 | unused | limit Y- | bit 7 | unused |
| UO0 | leak | block X | bit 0 | pump |
| UO1 | obstruction | block Y | bit 1 | low level |
| UO2 | low pressure | fault X+ | bit 2 | full |
| UO3 | alarm | fault X- | bit 3 | alarm |
| UO4 | 0 | fault Y+ | bit 4 | blocked |
| UO5 | 0 | fault Y- | bit 5 | 0 |
| UO6 | 0 | alarm | bit 6 | 0 |
| UO7 | 0 | alarm/stop | bit 7 | 0 |
| UIO0 | input unused | input unused | low velocity alarm output | input unused |
| UIO1 | input unused | input unused | high velocity alarm output | input unused |

UIO2–5 are unused inputs; UIO6–7 are selector inputs in all modes. In velocity mode leave UIO0/1 externally undriven. Velocity is a digital value in cm/s, not a direct sensor measurement. Thresholds are strictly below 20 and above 150. Pantograph blockage timeout is 1,000,000 clock cycles after synchronized movement without encoder transitions; faults latch until reset. Tank sensors are active high when water reaches the respective levels; inconsistent sensors latch an alarm.

## External hardware
Digital input conditioning, clock source, selector switches or digital controller, and output indicators. Sensors and actuators require suitable external interfaces. Do not drive motors or pumps directly from chip pins.

## Original projects
- https://github.com/Rvg-H/Hydraulic_Fault_Detector
- https://github.com/jeand1-droid/pantografo-cnc (pantograph source identifies Apache-2.0)
- https://github.com/franGC352/Med_Velocidad_Agua
- https://github.com/Omar-Morfin/aqua-ctrl

Confirm contributor credits and original repository licenses before publishing or submitting the integrated design.
