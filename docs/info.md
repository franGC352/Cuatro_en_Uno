<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->
*ENGLISH
========

HOW IT WORKS
============
Four independent digital designs share the Tiny Tapeout interface. UIO7:UIO6 select 00 hydraulic fault, 01 XY pantograph, 10 velocity monitor, or 11 tank controller. Only the selected mode drives the dedicated outputs. Other sequential blocks are held in reset. Clock: 10 MHz. Tile request: 1x1 GF180MCU; physical fit not yet verified.

HOW TO TEST
===========
Keep actuators disconnected or externally inhibited during mode changes. Assert rst_n=0, set UIO7:UIO6 and the input signals, assert ena=1, provide at least five clock cycles, release rst_n and wait five cycles. Do not change the selector during operation. Repeat the reset procedure to change mode. Outputs are zero during reset or when ena=0; UIO output drivers are disabled. Do not interpret these zeroes as safety certification. Use independent safety interlocks for real pumps and machinery.

PIN ASSIGNMENT
Pin   00 Hydraulic   01 Pantograph  10 Velocity                 11 Tank
----  -------------  -------------  --------------------------  -------------------
UI0   pressure low   move X         bit 0                       min level reached
UI1   pressure high  move Y         bit 1                       max level reached
UI2   flow low       encoder X      bit 2                       water available
UI3   flow high      encoder Y      bit 3                       enable pump control
UI4   unused         limit X+       bit 4                       alarm reset
UI5   unused         limit X-       bit 5                       unused
UI6   unused         limit Y+       bit 6                       unused
UI7   unused         limit Y-       bit 7                       unused
UO0   leak           block X        bit 0                       pump
UO1   obstruction    block Y        bit 1                       low level
UO2   low pressure   fault X+       bit 2                       full
UO3   alarm          fault X-       bit 3                       alarm
UO4   0              fault Y+       bit 4                       blocked
UO5   0              fault Y-       bit 5                       0
UO6   0              alarm          bit 6                       0
UO7   0              alarm/stop     bit 7                       0
UIO0  input unused   input unused   low velocity alarm output   input unused
UIO1  input unused   input unused   high velocity alarm output  input unused

UIO2–5 are unused inputs; UIO6–7 are selector inputs in all modes. In velocity mode leave UIO0/1 externally undriven. Velocity is a digital value in cm/s, not a direct sensor measurement. Thresholds are strictly below 20 and above 150. Pantograph blockage timeout is 1,000,000 clock cycles after synchronized movement without encoder transitions; faults latch until reset. Tank sensors are active high when water reaches the respective levels; inconsistent sensors latch an alarm.

EXTERNAL HARDWARE
=================
Digital input conditioning, clock source, selector switches or digital controller, and output indicators. Sensors and actuators require suitable external interfaces. Do not drive motors or pumps directly from chip pins.

ORIGINAL PROJECTS
=================
- https://github.com/Rvg-H/Hydraulic_Fault_Detector
- https://github.com/jeand1-droid/pantografo-cnc (pantograph source identifies Apache-2.0)
- https://github.com/franGC352/Med_Velocidad_Agua
- https://github.com/Omar-Morfin/aqua-ctrl

*ESPAÑOL
========

CÓMO FUNCIONA
=============
Cuatro diseños digitales independientes comparten la interfaz de Tiny Tapeout. UIO7:UIO6 seleccionan el modo 00 (fallas hidráulicas), 01 (pantógrafo XY), 10 (monitor de velocidad) o 11 (controlador de tanque). Solo el modo seleccionado controla las salidas dedicadas. Los demás bloques secuenciales se mantienen en reinicio. Reloj: 10 MHz. Tile solicitado: 1x1 GF180MCU; aún no se ha verificado que el diseño quepa físicamente.

CÓMO REALIZAR LAS PRUEBAS
========================
Mantenga los actuadores desconectados o inhibidos externamente durante los cambios de modo. Establezca rst_n=0, configure UIO7:UIO6 y las señales de entrada, establezca ena=1, proporcione al menos cinco ciclos de reloj, libere rst_n y espere cinco ciclos. No cambie el selector durante el funcionamiento. Repita el procedimiento de reinicio para cambiar de modo. Las salidas son cero durante el reinicio o cuando ena=0; los controladores de salida UIO están deshabilitados. No interprete estos ceros como una certificación de seguridad. Utilice enclavamientos de seguridad independientes para bombas y maquinaria reales.

ASIGNACIÓN DE PINES
===================
Pin   00 Hidráulico    01 Pantógrafo    10 Velocidad                        11 Tanque
----  ---------------  ---------------  ----------------------------------  --------------------------
UI0   presión baja     movimiento X     bit 0                               nivel mínimo alcanzado
UI1   presión alta     movimiento Y     bit 1                               nivel máximo alcanzado
UI2   caudal bajo      encoder X        bit 2                               agua disponible
UI3   caudal alto      encoder Y        bit 3                               habilitar control de bomba
UI4   sin uso          límite X+        bit 4                               reinicio de alarma
UI5   sin uso          límite X-        bit 5                               sin uso
UI6   sin uso          límite Y+        bit 6                               sin uso
UI7   sin uso          límite Y-        bit 7                               sin uso
UO0   fuga             bloqueo X        bit 0                               bomba
UO1   obstrucción      bloqueo Y        bit 1                               nivel bajo
UO2   presión baja     falla X+         bit 2                               lleno
UO3   alarma           falla X-         bit 3                               alarma
UO4   0                falla Y+         bit 4                               bloqueado
UO5   0                falla Y-         bit 5                               0
UO6   0                alarma           bit 6                               0
UO7   0                alarma/paro      bit 7                               0
UIO0  entrada sin uso  entrada sin uso  salida de alarma de velocidad baja  entrada sin uso
UIO1  entrada sin uso  entrada sin uso  salida de alarma de velocidad alta  entrada sin uso

UIO2–5 son entradas sin uso; UIO6–7 son entradas de selección en todos los modos. En el modo de velocidad, no aplique señales externas a UIO0/1. La velocidad es un valor digital en cm/s, no una medición directa de un sensor. Los umbrales son estrictamente inferiores a 20 y superiores a 150. El tiempo de espera para detectar un bloqueo del pantógrafo es de 1 000 000 de ciclos de reloj tras un movimiento sincronizado sin transiciones del encoder; las fallas permanecen enclavadas hasta el reinicio. Los sensores del tanque son activos en nivel alto cuando el agua alcanza los niveles respectivos; las señales incoherentes de los sensores activan una alarma enclavada.

HARDWARE EXTERNO
================
Acondicionamiento de entradas digitales, fuente de reloj, interruptores de selección o controlador digital, e indicadores de salida. Los sensores y actuadores requieren interfaces externas adecuadas. No accione motores ni bombas directamente desde los pines del chip.

PROYECTOS ORIGINALES
===================
- https://github.com/Rvg-H/Hydraulic_Fault_Detector
- https://github.com/jeand1-droid/pantografo-cnc (el código fuente del pantógrafo identifica la licencia Apache-2.0)
- https://github.com/franGC352/Med_Velocidad_Agua
- https://github.com/Omar-Morfin/aqua-ctrl
