module alu16 (
    input  [15:0] a,
    input  [15:0] b,
    input  [3:0]  op,
    output reg [15:0] result,
    output zero,
    output negative,
    output reg carry,
    output reg overflow
);

localparam OP_ADD = 4'b0000;
localparam OP_SUB = 4'b0001;
localparam OP_AND = 4'b0010;
localparam OP_OR  = 4'b0011;
localparam OP_XOR = 4'b0100;
localparam OP_NOT = 4'b0101;
localparam OP_SHL = 4'b0110;
localparam OP_SHR = 4'b0111;

reg [16:0] wide;   // one extra bit to catch carry / borrow

always @(*) begin
    // defaults: every output gets a value on every path
    result   = 16'd0;
    carry    = 1'b0;
    overflow = 1'b0;
    wide     = 17'd0;

    case (op)

        OP_ADD: begin
            wide     = {1'b0, a} + {1'b0, b};
            result   = wide[15:0];
            carry    = wide[16];
            overflow = (a[15] == b[15]) && (result[15] != a[15]);
        end

        OP_SUB: begin
            wide     = {1'b0, a} - {1'b0, b};
            result   = wide[15:0];
            carry    = wide[16];                       // 1 means borrow (a < b unsigned)
            overflow = (a[15] != b[15]) && (result[15] != a[15]);
        end

        OP_AND: result = a & b;
        OP_OR:  result = a | b;
        OP_XOR: result = a ^ b;
        OP_NOT: result = ~a;

        OP_SHL: begin
            result = a << 1;
            carry  = a[15];                            // bit shifted out
        end

        OP_SHR: begin
            result = a >> 1;
            carry  = a[0];                             // bit shifted out
        end

        default: result = 16'd0;

    endcase
end

assign zero     = (result == 16'd0);
assign negative = result[15];

endmodule

