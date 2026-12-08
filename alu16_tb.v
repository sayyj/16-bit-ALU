module alu16_tb;
reg  [15:0] a, b;
reg  [3:0]  op;
wire [15:0] result;
wire zero, negative, carry, overflow;

alu16 DUT (.a(a), .b(b), .op(op), .result(result),
           .zero(zero), .negative(negative), .carry(carry), .overflow(overflow));

// expected values, computed independently of the DUT
reg [15:0] exp_result;
reg exp_carry, exp_overflow;
reg [16:0] t;
integer pass_count = 0, fail_count = 0;

task check;
    input [15:0] ta, tb;
    input [3:0]  top;
    begin
        a = ta; b = tb; op = top;
        #1;
        exp_carry = 0; exp_overflow = 0;
        case (top)
            4'b0000: begin t = ta + tb; exp_result = t[15:0]; exp_carry = t[16];
                           exp_overflow = ((ta[15]==tb[15]) && (t[15]!=ta[15])); end
            4'b0001: begin t = ta - tb; exp_result = t[15:0]; exp_carry = t[16];
                           exp_overflow = ((ta[15]!=tb[15]) && (t[15]!=ta[15])); end
            4'b0010: exp_result = ta & tb;
            4'b0011: exp_result = ta | tb;
            4'b0100: exp_result = ta ^ tb;
            4'b0101: exp_result = ~ta;
            4'b0110: begin exp_result = {ta[14:0],1'b0}; exp_carry = ta[15]; end
            4'b0111: begin exp_result = {1'b0,ta[15:1]}; exp_carry = ta[0]; end
            default: exp_result = 16'd0;
        endcase
        if (result === exp_result && carry === exp_carry && overflow === exp_overflow &&
            zero === (exp_result == 0) && negative === exp_result[15])
            pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("FAIL op=%b a=%h b=%h : got res=%h c=%b v=%b z=%b n=%b | expected res=%h c=%b v=%b",
                     top, ta, tb, result, carry, overflow, zero, negative,
                     exp_result, exp_carry, exp_overflow);
        end
    end
endtask

integer i, j;
reg [15:0] corner [0:5];

initial begin
    $dumpfile("alu16.vcd"); $dumpvars;
    corner[0] = 16'h0000; corner[1] = 16'hFFFF; corner[2] = 16'h7FFF;
    corner[3] = 16'h8000; corner[4] = 16'h0001; corner[5] = 16'hAAAA;

    // every operation on every pair of corner values
    for (i = 0; i < 8; i = i + 1)
        for (j = 0; j < 6; j = j + 1) begin
            check(corner[j], corner[(j+1)%6], i[3:0]);
            check(corner[j], corner[j], i[3:0]);
        end

    // a few readable examples
    check(16'd1000, 16'd234,  4'b0000);
    check(16'd1000, 16'd234,  4'b0001);
    check(16'd5,    16'd9,    4'b0001);

    // 2000 random tests
    for (i = 0; i < 2000; i = i + 1)
        check($random, $random, {$random} % 8);

    $display("passed = %0d, failed = %0d", pass_count, fail_count);
    if (fail_count == 0) $display("ALL TESTS PASSED");
    else                 $display("SOME TESTS FAILED");
    $finish;
end
endmodule
