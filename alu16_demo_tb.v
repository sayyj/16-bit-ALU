module alu16_demo_tb;
reg  [15:0] a, b;
reg  [3:0]  op;
wire [15:0] result;
wire zero, negative, carry, overflow;

alu16 DUT (.a(a), .b(b), .op(op), .result(result),
           .zero(zero), .negative(negative), .carry(carry), .overflow(overflow));

task apply;
    input [15:0] ta, tb;
    input [3:0]  top;
    begin
        a = ta; b = tb; op = top;
        #10;
        $display("op=%b a=%h b=%h -> result=%h zero=%b neg=%b carry=%b ovf=%b",
                 top, ta, tb, result, zero, negative, carry, overflow);
    end
endtask

initial begin
    $dumpfile("alu_demo.vcd"); $dumpvars;
    apply(16'd1000, 16'd234,  4'b0000);  // ADD  1000 + 234
    apply(16'd1000, 16'd234,  4'b0001);  // SUB  1000 - 234
    apply(16'hF0F0, 16'h0FF0, 4'b0010);  // AND
    apply(16'hF0F0, 16'h0FF0, 4'b0011);  // OR
    apply(16'hF0F0, 16'h0FF0, 4'b0100);  // XOR
    apply(16'h00FF, 16'h0000, 4'b0101);  // NOT
    apply(16'h4001, 16'h0000, 4'b0110);  // SHL
    apply(16'h4001, 16'h0000, 4'b0111);  // SHR
    apply(16'h7FFF, 16'h0001, 4'b0000);  // ADD signed overflow
    apply(16'hFFFF, 16'h0001, 4'b0000);  // ADD carry, result zero
    apply(16'd5,    16'd9,    4'b0001);  // SUB borrow, negative
    #10 $finish;
end
endmodule
