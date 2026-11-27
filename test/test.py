# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0
import os
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer

@cocotb.test()
async def four_modes(dut):
    dut.clk.value = 0
    dut.ena.value = 0
    dut.rst_n.value = 0
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())

    async def wait(cycles=5):
        await Timer(cycles * 100, unit="ns")
        await Timer(10, unit="ns")

    async def select(mode, data=0):
        dut.rst_n.value = 0
        dut.ena.value = 1
        dut.uio_in.value = mode << 6
        dut.ui_in.value = data
        await wait()
        assert int(dut.uo_out.value) == 0
        assert int(dut.uio_oe.value) == 0
        dut.rst_n.value = 1
        await wait()

    async def drive(data):
        dut.ui_in.value = data
        await wait()

    def check(out, aux=0, oe=0):
        assert int(dut.uo_out.value) == out, f"UO expected {out:#04x}, got {dut.uo_out.value}"
        assert int(dut.uio_out.value) == aux
        assert int(dut.uio_oe.value) == oe

    # Hydraulic: exhaustive truth table of all 16 input combinations.
    await select(0)
    for x in range(16):
        pl, ph, fl, fh = [(x >> i) & 1 for i in range(4)]
        invalid = (pl and ph) or (fl and fh)
        leak = pl and fh and not invalid
        obstruction = ph and fl and not invalid
        low = pl and not invalid
        alarm = leak or obstruction or low or invalid
        await drive(x)
        check(int(leak) | int(obstruction)<<1 | int(low)<<2 | int(alarm)<<3)

    # Pantograph: all four limits, latched alarms, reset and encoder movement.
    for data, expected in [(0x11,0xc4),(0x21,0xc8),(0x42,0xd0),(0x82,0xe0)]:
        await select(1)
        check(0)
        await drive(data)
        check(expected)
        await drive(0)
        check(expected)
    await select(1)
    for data in [3,15,3,15,3]:
        await drive(data)
        check(0)
    # Optional full 100 ms timeout, useful in RTL (slow in gate simulation).
    if os.getenv('RUN_LONG_TESTS') == '1':
        for data, expected in [(1,0xc1),(2,0xc2),(3,0xc3)]:
            await select(1)
            dut.ui_in.value = data
            await wait(999990)
            check(0)
            await wait(20)
            check(expected)
            await drive(0)
            check(expected)

    # Velocity: threshold boundaries and full 8-bit range.
    await select(2)
    for x in [0,19,20,21,100,149,150,151,255]:
        await drive(x)
        check(x, int(x < 20) | (int(x > 150)<<1), 3)

    # Tank: filling, hysteresis, full, dry-run, invalid sensors, reset.
    await select(3, 0x0c)
    check(3)
    await drive(0x0d); check(1)
    await drive(0x0f); check(4)
    await drive(0x0d); check(0)
    await drive(0x0c); check(3)
    await drive(0x08); check(18)
    await drive(0x0e); check(24)
    await drive(0x0c); check(26)
    await drive(0x1c); check(3)
    await drive(0x04); check(18)
    dut.ena.value = 0
    await wait(); check(0)

    # Re-entering a previously used mode clears its state.
    await select(1); check(0)
    await select(2, 150); check(150, 0, 3)
    await select(0); check(0)
