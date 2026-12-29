`timescale 1ns / 1ps

// Testbench cac truong hop bien cua comp_8bit (12 cap gia tri dai dien)
// Moi vector giu 10 ns; xem dang song: gtkwave comp_8bit_corner.vcd
module comp_8bit_corner_tb();

    wire GT, LT, EQ;
    reg  signed [7:0] A, B;
    integer errors = 0;
    integer k;

    supply1 VPWR;
    supply0 VGND;

    comp_8bit dut (
        .EQ(EQ), .LT(LT), .GT(GT),
        .VDD(VPWR), .GND(VGND),
        .A0(A[0]), .B0(B[0]), .A1(A[1]), .B1(B[1]),
        .A2(A[2]), .B2(B[2]), .A3(A[3]), .B3(B[3]),
        .A4(A[4]), .B4(B[4]), .A5(A[5]), .B5(B[5]),
        .A6(A[6]), .B6(B[6]), .A7(A[7]), .B7(B[7])
    );

    reg signed [7:0] va [0:11];
    reg signed [7:0] vb [0:11];

    initial begin
        va[0] = -128; vb[0] =  127;   // nho nhat vs lon nhat   -> LT
        va[1] =  127; vb[1] = -128;   // lon nhat vs nho nhat   -> GT
        va[2] =    0; vb[2] =    1;   //                         -> LT
        va[3] =    1; vb[3] =    0;   //                         -> GT
        va[4] =   -1; vb[4] =   -1;   // bang nhau, so am        -> EQ
        va[5] =    0; vb[5] =    0;   // bang nhau               -> EQ
        va[6] =   -1; vb[6] =    0;   // khac dau                -> LT
        va[7] =    0; vb[7] =   -1;   // khac dau                -> GT
        va[8] = -128; vb[8] = -128;   // bang nhau, bit dau = 1  -> EQ
        va[9] =  127; vb[9] =  127;   // bang nhau, bit dau = 0  -> EQ
        va[10] =  -3; vb[10] =  -1;   // cung dau am             -> LT
        va[11] =   5; vb[11] =   3;   // cung dau duong          -> GT
    end

    initial begin
        $dumpfile("comp_8bit_corner.vcd");
        $dumpvars(0, comp_8bit_corner_tb);
        $display("   A     B  | GT LT EQ | ket qua");
        for (k = 0; k < 12; k = k + 1) begin
            A = va[k];
            B = vb[k];
            #10;
            if ((GT !== (A > B)) || (LT !== (A < B)) || (EQ !== (A == B))) begin
                errors = errors + 1;
                $display("%5d %5d |  %b  %b  %b | SAI", A, B, GT, LT, EQ);
            end else
                $display("%5d %5d |  %b  %b  %b | dung", A, B, GT, LT, EQ);
        end
        if (errors == 0) $display("CORNER TEST PASSED: 12/12 cases");
        else             $display("CORNER TEST FAILED: %0d errors", errors);
        $finish;
    end

endmodule
