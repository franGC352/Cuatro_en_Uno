/*
 * Copyright (c) 2026 Carlos, Ever, Francisco, Jean
 * Cuatro en Uno (Flujo, Nivel y Velocidad de Agua, Pantografo)
 */
`default_nettype none
// Integrated design based on the four team repositories (see docs/info.md).
module tt_um_tecnm_multi_ctrl (
    input wire [7:0] ui_in,
    output reg [7:0] uo_out,
    input wire [7:0] uio_in,
    output reg [7:0] uio_out,
    output reg [7:0] uio_oe,
    input wire ena, clk, rst_n
);
    wire [1:0] mode = uio_in[7:6];
    wire active = ena & rst_n;
    wire run_p = active & (mode == 2'b01);
    wire run_v = active & (mode == 2'b10);
    wire run_a = active & (mode == 2'b11);
    wire [3:0] hyd;
    wire [7:0] pant, vel;
    wire [1:0] vel_alarm;
    wire [4:0] aqua;

    hydraulic_fault h (.x(ui_in[3:0]), .y(hyd));
    pantografo p (.clk(clk), .rst_n(run_p), .x(ui_in), .y(pant));
    medidor_velocidad v (.clk(clk), .rst_n(run_v), .x(ui_in),
                         .y(vel), .alarm(vel_alarm));
    aqua_ctrl a (.clk(clk), .rst_n(run_a), .ena(run_a),
                 .x(ui_in[4:0]), .y(aqua));

    // UIO 6 and 7 are always inputs. Only UIO 0/1 may drive outputs.
    always @* begin
        uo_out = 8'b0;
        uio_out = 8'b0;
        uio_oe = 8'b0;
        if (active) begin
            case (mode)
                2'b00: uo_out = {4'b0, hyd};
                2'b01: uo_out = pant;
                2'b10: begin
                    uo_out = vel;
                    uio_out = {6'b0, vel_alarm};
                    uio_oe = 8'b00000011;
                end
                2'b11: uo_out = {3'b0, aqua};
                default: begin end
            endcase
        end
    end
    wire _unused = &{uio_in[5:0], 1'b0};
endmodule

// 00: Hydraulic fault detector, combinational.
module hydraulic_fault(input wire [3:0] x, output wire [3:0] y);
    wire error_input = (x[0] & x[1]) | (x[2] & x[3]);
    assign y[0] = x[0] & x[3] & ~error_input;
    assign y[1] = x[1] & x[2] & ~error_input;
    assign y[2] = x[0] & ~error_input;
    assign y[3] = (|y[2:0]) | error_input;
endmodule

// 01: X-Y mechanical blockage and travel limit detector.
module pantografo #(parameter integer TIMEOUT = 1000000)(
    input wire clk, rst_n,
    input wire [7:0] x,
    output wire [7:0] y
);
    localparam integer WIDTH = (TIMEOUT > 1) ? $clog2(TIMEOUT) : 1;
    localparam [31:0] LIMIT32 = TIMEOUT - 32'd1;
    localparam [WIDTH-1:0] LIMIT = LIMIT32[WIDTH-1:0];
    reg [7:0] sync1, sync2;
    reg old_x, old_y;
    reg [WIDTH-1:0] count_x, count_y;
    reg block_x, block_y;
    reg fxp, fxn, fyp, fyn;
    wire pulse_x = sync2[2] ^ old_x;
    wire pulse_y = sync2[3] ^ old_y;
    always @(posedge clk) begin
        if (!rst_n) begin
            sync1 <= 0; sync2 <= 0;
            old_x <= 0; old_y <= 0;
            count_x <= 0; count_y <= 0;
            block_x <= 0; block_y <= 0;
            fxp <= 0; fxn <= 0; fyp <= 0; fyn <= 0;
        end else begin
            sync1 <= x; sync2 <= sync1;
            old_x <= sync2[2]; old_y <= sync2[3];
            if (!sync2[0] || pulse_x) count_x <= 0;
            else if (!block_x) begin
                if (count_x == LIMIT) block_x <= 1'b1;
                else count_x <= count_x + 1'b1;
            end
            if (!sync2[1] || pulse_y) count_y <= 0;
            else if (!block_y) begin
                if (count_y == LIMIT) block_y <= 1'b1;
                else count_y <= count_y + 1'b1;
            end
            if (sync2[0] && sync2[4]) fxp <= 1'b1;
            if (sync2[0] && sync2[5]) fxn <= 1'b1;
            if (sync2[1] && sync2[6]) fyp <= 1'b1;
            if (sync2[1] && sync2[7]) fyn <= 1'b1;
        end
    end
    wire alarm = block_x | block_y | fxp | fxn | fyp | fyn;
    assign y = {alarm, alarm, fyn, fyp, fxn, fxp, block_y, block_x};
endmodule

// 10: Registers an externally measured velocity, in cm/s.
module medidor_velocidad(input wire clk, rst_n,
    input wire [7:0] x, output reg [7:0] y, output reg [1:0] alarm);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin y <= 0; alarm <= 0; end
        else begin
            y <= x;
            alarm[0] <= (x < 8'd20);
            alarm[1] <= (x > 8'd150);
        end
    end
endmodule

// 11: Tank controller with hysteresis and latched sensor fault.
module aqua_ctrl(input wire clk, rst_n, ena,
    input wire [4:0] x, output wire [4:0] y);
    wire min_level = x[0];
    wire max_level = x[1];
    wire water = x[2];
    wire enabled = x[3];
    wire reset_alarm = x[4];
    reg pump, alarm;
    wire sensor_fault = max_level && !min_level;
    wire blocked = !water || !enabled || alarm || sensor_fault || !ena;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin pump <= 0; alarm <= 0; end
        else begin
            if (sensor_fault) alarm <= 1'b1;
            else if (reset_alarm) alarm <= 1'b0;
            if (blocked || max_level) pump <= 1'b0;
            else if (!min_level) pump <= 1'b1;
        end
    end
    assign y[0] = pump && !blocked && !max_level && rst_n;
    assign y[1] = !min_level && !sensor_fault;
    assign y[2] = max_level && !sensor_fault;
    assign y[3] = alarm || sensor_fault;
    assign y[4] = blocked || !rst_n;
endmodule
`default_nettype wire

