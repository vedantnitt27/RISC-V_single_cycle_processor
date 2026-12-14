// alu.v - ALU module

module alu #(parameter WIDTH = 32) (
    input       [WIDTH-1:0] a, b,       // operands
    input       [2:0] alu_ctrl,         // ALU control
    input       funct7b5,               // bit 30 of the Instr
    input       [2:0] funct3,           // bits 14 to 12 of the Instr
    output reg  [WIDTH-1:0] alu_out,    // ALU output
    output      zero                    // zero flag
);

reg compare_unsigned;

wire [4:0] shamt = b[4:0];  // default for R-type

always @(*) begin
    case (alu_ctrl)
        3'b000:  alu_out = a + b;       // ADD
        3'b001:  alu_out = a + ~b + 1;  // SUB
        3'b010:  alu_out = a & b;       // AND
        3'b011:  alu_out = a | b;       // OR
        3'b100:  alu_out = a ^ b;       // XOR
        3'b101:  alu_out = ($signed(a) < $signed(b)) ? 32'b1 : 32'b0; // SLT / SLTI (signed)
        3'b110:  alu_out = (a < b) ? 32'b1 : 32'b0;                   // SLTU / SLTIU (unsigned)

        3'b111: begin
            case (funct3)
                3'b001: alu_out = a << shamt;                        // SLL / SLLI
                3'b101: begin
                    if (funct7b5)
                        alu_out = $signed(a) >>> shamt;              // SRA / SRAI
                    else
                        alu_out = a >> shamt;                        // SRL / SRLI
                end
                default: alu_out = 32'b0;
            endcase
        end

        default: alu_out = 0;
    endcase
end

assign zero = (alu_out == 0);

endmodule