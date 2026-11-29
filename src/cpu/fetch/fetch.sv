// instruction fetch and program counter
module fetch (
    input  logic        clk,
    input  logic        rst_n,     // active-low reset (not in schematic)
    input  logic        CPEN,      // controlpath enable: gates PC and flag registers
    input  logic        NZEN,      // control decode: update N and Z flags this cycle
    input  logic        CVEN,      // control decode: update C and V flags this cycle
    input  logic        ND,        // flag results from datapath
    input  logic        ZD,
    input  logic        CD,
    input  logic        VD,
    input  logic [15:0] RA,        // return address from datapath (RAOUT)
    input  logic [15:0] MEMDATA,   // instruction word from code memory
    input  logic        JMP,       // control decode: instruction is a jump
    input  logic [3:0]  JMPCOND,   // control decode: condition select
    input  logic [15:0] OFFSET,    // control decode: jump offset (IMMEXT)
    output logic [15:0] MEMADDR,   // PC, address to code memory
    output logic [15:0] RETADR,    // PC + 1
    output logic [15:0] INS,       // instruction word to control decode
    output logic        FLAGC      // carry flag to datapath
);

    logic [15:0] PC, PCNEXT, sum;
    logic        flag_n, flag_z, flag_v;
    logic        jump, ret;
    logic        jmp_taken, ret_taken;

    // Condition logic (cond.sv)
    cond u_cond (
        .FLAGN   (flag_n),
        .FLAGZ   (flag_z),
        .FLAGC   (FLAGC),
        .FLAGV   (flag_v),
        .JMPCOND (JMPCOND),
        .JUMP    (jump),
        .RET     (ret)
    );

    assign jmp_taken = JMP & jump;   // G1
    assign ret_taken = JMP & ret;    // G2

    // NEXT: relative jump adds OFFSET to PC, otherwise PC + 1; return loads RA
    assign sum     = PC + (jmp_taken ? OFFSET : 16'd1);
    assign PCNEXT  = ret_taken ? RA : sum;

    assign MEMADDR = PC;
    assign RETADR  = PC + 16'd1;
    assign INS     = MEMDATA;

    always_ff @(posedge clk) begin
        if (!rst_n)
            PC <= '0;
        else if (CPEN)
            PC <= PCNEXT;
    end

    // Flag registers (FFN, FFZ, FFC, FFV)
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            flag_n <= 1'b0;
            flag_z <= 1'b0;
            FLAGC  <= 1'b0;
            flag_v <= 1'b0;
        end else begin
            if (CPEN & NZEN) begin
                flag_n <= ND;
                flag_z <= ZD;
            end
            if (CPEN & CVEN) begin
                FLAGC  <= CD;
                flag_v <= VD;
            end
        end
    end

endmodule
