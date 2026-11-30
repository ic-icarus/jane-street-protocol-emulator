// general-purpose cpu registers
// 8 x 16-bit register file: 1 synchronous write port, 2 combinational read ports.
//
//   DM1  : demux, routes WEN1 to the EN of register AD1
//   REGn : 16-bit register, loads DIN1 on posedge clk when its EN is high
//   MUX1 : DOUT2 = register selected by AD2
//   MUX2 : DOUT3 = register selected by AD3

`default_nettype none

module register_file (
    input  logic        clk,
    input  logic        WEN1,   // write enable
    input  logic [2:0]  AD1,    // write address
    input  logic [15:0] DIN1,   // write data
    input  logic [2:0]  AD2,    // read address, port 1
    input  logic [2:0]  AD3,    // read address, port 2
    output logic [15:0] DOUT2,  // read data, port 1
    output logic [15:0] DOUT3   // read data, port 2
);

    // REG0 .. REG7
    logic [15:0] regs [0:7];

    // DM1: one-hot register enables
    logic [7:0] en;

    always_comb begin
        en      = '0;
        en[AD1] = WEN1;
    end

    // REG0 .. REG7: load DIN1 when enabled, otherwise hold
    always_ff @(posedge clk) begin
        for (int i = 0; i < 8; i++) begin
            if (en[i]) regs[i] <= DIN1;
        end
    end

    // MUX1 / MUX2: combinational reads
    assign DOUT2 = regs[AD2];
    assign DOUT3 = regs[AD3];

endmodule

`default_nettype wire
