`default_nettype none
`timescale 1ns / 1ps

/* This testbench just instantiates the module and makes some convenient wires
   that can be driven / tested by the cocotb test.py.
*/

module tb;

    // Señales de control
    reg clk;
    reg rst_n;
    reg ena;

    // Entradas digitales
    reg [7:0] ui_in;
    reg [7:0] uio_in;

    // Salidas digitales
    wire [7:0] uo_out;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;

    // Alimentacion para simulacion Gate Level
`ifdef GL_TEST
    supply1 VPWR;
    supply0 VGND;
`endif

    // Generacion del archivo de formas de onda
    initial begin
        $dumpfile("tb.fst");
        $dumpvars(0, tb);
    end

    // Instancia del chip integrado
    tt_um_tecnm_multi_ctrl user_project (

`ifdef GL_TEST
        .VPWR(VPWR),
        .VGND(VGND),
`endif

        .clk(clk),
        .rst_n(rst_n),
        .ena(ena),

        .ui_in(ui_in),
        .uo_out(uo_out),

        .uio_in(uio_in),
        .uio_out(uio_out),
        .uio_oe(uio_oe)
    );

endmodule

`default_nettype wire
