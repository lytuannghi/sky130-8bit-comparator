`timescale 1ns / 1ps

module comp_8bit_tb();

    wire GT;
    wire LT;
    wire EQ;
    reg [7:0] A;
    reg [7:0] B;

    supply1 VPWR;
    supply0 VGND;

    // Khớp đúng tên module comp_8bit, tên instance dut và các chân rời từ Xschem
    comp_8bit dut (
        .EQ(EQ),
        .LT(LT),
        .GT(GT),
        .VDD(VPWR),
        .GND(VGND),
        .A0(A[0]), .B0(B[0]),
        .A1(A[1]), .B1(B[1]),
        .A2(A[2]), .B2(B[2]),
        .A3(A[3]), .B3(B[3]),
        .A4(A[4]), .B4(B[4]),
        .A5(A[5]), .B5(B[5]),
        .A6(A[6]), .B6(B[6]),
        .A7(A[7]), .B7(B[7])
    );

    reg exp_GT, exp_LT, exp_EQ;
    integer i, j;
    integer error_count = 0;

    initial begin
        $dumpfile("comp_8bit.vcd");
        $dumpvars(0, dut);

        // Quét toàn bộ 256 x 256 = 65536 cặp số có dấu (-128 .. 127), 10 ns/vector (100 MHz)
        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                A = i[7:0];
                B = j[7:0];
                #10;

                exp_GT = ($signed(A) >  $signed(B));
                exp_LT = ($signed(A) <  $signed(B));
                exp_EQ = ($signed(A) == $signed(B));

                if ((GT !== exp_GT) || (LT !== exp_LT) || (EQ !== exp_EQ)) begin
                    $display("ERROR: A=%4d B=%4d | Expected LT=%b EQ=%b GT=%b  Got LT=%b EQ=%b GT=%b",
                             $signed(A), $signed(B), exp_LT, exp_EQ, exp_GT, LT, EQ, GT);
                    error_count = error_count + 1;
                end
            end
        end

        if (error_count == 0) begin
            $display("---------------------------------------");
            $display("TEST PASSED: All 65536 cases successful!");
            $display("---------------------------------------");
        end else begin
            $display("---------------------------------------");
            $display("TEST FAILED: %0d errors found.", error_count);
            $display("---------------------------------------");
        end

        $finish;
    end

endmodule