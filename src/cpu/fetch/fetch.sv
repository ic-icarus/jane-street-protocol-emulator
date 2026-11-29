// instruction fetch and program counter
module fetch (
    input  logic        clk // clock input
    input  logic        rst_n // reset input
    input  logic [15:0] PCNEXT
    input  logic        CPEN
    input  logic [15:0] MEMDATA
    output logic [15:0] INS
    output logic [15:0] PCV
    output logic [15:0] RETADR
    output logic [15:0] MEMADDR
);
    // C1 can be removed and 16'd1 be used directly for efficiency
    localparam logic C1 = 16'd1;
    assign RETADR = PCV + C1 // ADD1 block
    assign MEMADDR = PCV
    // does the fetch stage also get the instruction from memaddr into memdata
    assign INS = MEMDATA

    // Program Counter Logic
    always_ff @(posedge clk) begin
        if (!rst_n) PCV <= '0; // reset sets PC to 0
        else if (CPEN) PCV <= PCNEXT; // gets the next addr from NEXT
        // if not reset and not rising edge then value is held
    end
endmodule