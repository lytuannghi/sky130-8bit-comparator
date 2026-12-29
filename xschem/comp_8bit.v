// sch_path: sky130_comp_8bit/xschem/comp_8bit.sch
module comp_8bit
(
  output wire EQ,
  output wire LT,
  output wire GT,
  input wire B0,
  input wire A0,
  input wire B2,
  input wire A2,
  input wire B1,
  input wire A1,
  input wire B6,
  input wire A6,
  input wire B7,
  input wire A7,
  input wire B4,
  input wire A4,
  input wire B5,
  input wire A5,
  input wire B3,
  input wire A3,
  input wire VDD,
  input wire GND
);
wire net10 ;
wire net11 ;
wire net12 ;
wire net13 ;
wire net1 ;
wire net2 ;
wire net3 ;
wire net4 ;
wire net5 ;
wire net6 ;
wire net7 ;
wire net8 ;
wire net9 ;

sky130_fd_sc_hd__o21ai_1
x10 ( 
 .A1( net4 ),
 .A2( net2 ),
 .B1( net1 ),
 .Y( GT )
);


sky130_fd_sc_hd__nor2_1
x11 ( 
 .A( net3 ),
 .B( GT ),
 .Y( LT )
);


sky130_fd_sc_hd__nor2_1
x39 ( 
 .A( net4 ),
 .B( net5 ),
 .Y( net3 )
);


sky130_fd_sc_hd__nor2b_1
x40 ( 
 .A( GT ),
 .B_N( net3 ),
 .Y( EQ )
);


comp_2bit
x1 ( 
 .GND( GND ),
 .VDD( VDD ),
 .A1( B7 ),
 .G( net6 ),
 .B1( A7 ),
 .A0( A6 ),
 .P( net7 ),
 .B0( B6 )
);


comp_2bit
x2 ( 
 .GND( GND ),
 .VDD( VDD ),
 .A1( A5 ),
 .G( net10 ),
 .B1( B5 ),
 .A0( A4 ),
 .P( net11 ),
 .B0( B4 )
);


comp_2bit
x4 ( 
 .GND( GND ),
 .VDD( VDD ),
 .A1( A3 ),
 .G( net9 ),
 .B1( B3 ),
 .A0( A2 ),
 .P( net8 ),
 .B0( B2 )
);


comp_2bit
x6 ( 
 .GND( GND ),
 .VDD( VDD ),
 .A1( A1 ),
 .G( net12 ),
 .B1( B1 ),
 .A0( A0 ),
 .P( net13 ),
 .B0( B0 )
);


sky130_fd_sc_hd__a21oi_1
x9 ( 
 .A1( net10 ),
 .A2( net7 ),
 .B1( net6 ),
 .Y( net1 )
);


sky130_fd_sc_hd__nand2_1
x20 ( 
 .A( net7 ),
 .B( net11 ),
 .Y( net4 )
);


sky130_fd_sc_hd__a21oi_1
x3 ( 
 .A1( net12 ),
 .A2( net8 ),
 .B1( net9 ),
 .Y( net2 )
);


sky130_fd_sc_hd__nand2_1
x5 ( 
 .A( net8 ),
 .B( net13 ),
 .Y( net5 )
);

endmodule

// expanding   symbol:  comp_2bit.sym # of pins=8
// sym_path: sky130_comp_8bit/xschem/comp_2bit.sym
// sch_path: sky130_comp_8bit/xschem/comp_2bit.sch
module comp_2bit
(
  input wire GND,
  input wire VDD,
  input wire A1,
  output wire G,
  input wire B1,
  input wire A0,
  output wire P,
  input wire B0
);
wire net1 ;
wire net2 ;
wire net3 ;
wire net4 ;
wire net5 ;
wire net6 ;


sky130_fd_sc_hd__nand2_1
x2 ( 
 .A( net5 ),
 .B( A1 ),
 .Y( net2 )
);


sky130_fd_sc_hd__nor2_1
x3 ( 
 .A( A1 ),
 .B( net5 ),
 .Y( net1 )
);


sky130_fd_sc_hd__o21ai_1
x4 ( 
 .A1( net3 ),
 .A2( net1 ),
 .B1( net2 ),
 .Y( G )
);


sky130_fd_sc_hd__inv_1
x5 ( 
 .A( B0 ),
 .Y( net4 )
);


sky130_fd_sc_hd__nand2_1
x6 ( 
 .A( net4 ),
 .B( A0 ),
 .Y( net3 )
);


sky130_fd_sc_hd__nor2_1
x7 ( 
 .A( A0 ),
 .B( net4 ),
 .Y( net6 )
);


sky130_fd_sc_hd__nor2_1
x8 ( 
 .A( net6 ),
 .B( net1 ),
 .Y( P )
);


sky130_fd_sc_hd__inv_1
x41 ( 
 .A( B1 ),
 .Y( net5 )
);

endmodule
