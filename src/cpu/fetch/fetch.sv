// instruction fetch and program counter
module fetch (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [15:0] PCNEXT,
    input  logic        CPEN,
    input  logic [15:0] MEMDATA,
    output logic [15:0] INS,
    output logic [15:0] PCV,
    output logic [15:0] RETADR,
    output logic [15:0] MEMADDR
);
    assign RETADR = PCV + 16'd1; // ADD1 block
    assign INS = MEMDATA;

    // Program Counter Logic

    always_comb begin
        if (!rst_n) MEMADDR = '0; // reset MEMADDR
        else if (CPEN) MEMADDR = PCNEXT;
        else MEMADDR = PCV;
    end

    always_ff @(posedge clk) begin //update on rising edge only
        if (!rst_n) PCV <= '0; // reset PC
        else if (CPEN) PCV <= PCNEXT; // gets the next addr
    end
endmodule

// note* this has a long combinational path so may be slow at high clockspeeds
// relies on SRAM's read enable to be on