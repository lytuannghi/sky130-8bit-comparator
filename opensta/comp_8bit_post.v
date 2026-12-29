// Netlist tao tu layout (pex2sta.py)
module comp_2bit (
  input wire B1,
  input wire A1,
  output wire G,
  output wire P,
  input wire B0,
  input wire A0
);
wire n_x2_Y;
wire n_x3_B;
wire n_x6_Y;
wire n_x7_B;
wire n_x8_A;
wire n_x8_B;
sky130_fd_sc_hd__nand2_1 x2 ( .A(n_x3_B), .B(A1), .Y(n_x2_Y) );
sky130_fd_sc_hd__nor2_1 x3 ( .A(A1), .B(n_x3_B), .Y(n_x8_B) );
sky130_fd_sc_hd__o21ai_1 x4 ( .A1(n_x6_Y), .A2(n_x8_B), .B1(n_x2_Y), .Y(G) );
sky130_fd_sc_hd__inv_1 x5 ( .A(B0), .Y(n_x7_B) );
sky130_fd_sc_hd__nand2_1 x6 ( .A(n_x7_B), .B(A0), .Y(n_x6_Y) );
sky130_fd_sc_hd__nor2_1 x7 ( .A(A0), .B(n_x7_B), .Y(n_x8_A) );
sky130_fd_sc_hd__nor2_1 x8 ( .A(n_x8_A), .B(n_x8_B), .Y(P) );
sky130_fd_sc_hd__inv_1 x41 ( .A(B1), .Y(n_x3_B) );
endmodule

module comp_8bit (
  input wire A0,
  input wire B0,
  input wire A2,
  input wire A3,
  input wire B3,
  input wire A1,
  input wire A5,
  input wire A4,
  input wire B4,
  input wire B5,
  input wire B6,
  input wire A6,
  input wire B2,
  input wire B1,
  input wire B7,
  input wire A7,
  output wire LT,
  output wire EQ,
  output wire GT
);
wire n_x10_A2;
wire n_x10_B1;
wire n_x1_G;
wire n_x1_P;
wire n_x2_G;
wire n_x2_P;
wire n_x39_A;
wire n_x39_B;
wire n_x39_Y;
wire n_x4_G;
wire n_x4_P;
wire n_x6_G;
wire n_x6_P;
comp_2bit x1 ( .B1(A7), .A1(B7), .G(n_x1_G), .P(n_x1_P), .B0(B6), .A0(A6) );
comp_2bit x2 ( .B1(B5), .A1(A5), .G(n_x2_G), .P(n_x2_P), .B0(B4), .A0(A4) );
comp_2bit x4 ( .B1(B3), .A1(A3), .G(n_x4_G), .P(n_x4_P), .B0(B2), .A0(A2) );
comp_2bit x6 ( .B1(B1), .A1(A1), .G(n_x6_G), .P(n_x6_P), .B0(B0), .A0(A0) );
sky130_fd_sc_hd__nor2b_1 x40 ( .A(GT), .B_N(n_x39_Y), .Y(EQ) );
sky130_fd_sc_hd__a21oi_1 x9 ( .A1(n_x2_G), .A2(n_x1_P), .B1(n_x1_G), .Y(n_x10_B1) );
sky130_fd_sc_hd__a21oi_1 x3 ( .A1(n_x6_G), .A2(n_x4_P), .B1(n_x4_G), .Y(n_x10_A2) );
sky130_fd_sc_hd__o21ai_1 x10 ( .A1(n_x39_A), .A2(n_x10_A2), .B1(n_x10_B1), .Y(GT) );
sky130_fd_sc_hd__nor2_1 x11 ( .A(n_x39_Y), .B(GT), .Y(LT) );
sky130_fd_sc_hd__nand2_1 x20 ( .A(n_x1_P), .B(n_x2_P), .Y(n_x39_A) );
sky130_fd_sc_hd__nand2_1 x5 ( .A(n_x4_P), .B(n_x6_P), .Y(n_x39_B) );
sky130_fd_sc_hd__nor2_1 x39 ( .A(n_x39_A), .B(n_x39_B), .Y(n_x39_Y) );
endmodule
