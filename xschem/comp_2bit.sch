v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -60 -100 120 -100 {lab=#net1}
N -40 -140 120 -140 {lab=#net2}
N -40 -240 -40 -140 {lab=#net2}
N -100 -240 -40 -240 {lab=#net2}
N -100 70 100 70 {lab=#net3}
N 100 -60 100 70 {lab=#net3}
N 100 -60 120 -60 {lab=#net3}
N -410 90 -220 90 {lab=A0}
N -460 90 -450 90 {lab=A0}
N -240 160 -160 160 {lab=A0}
N -240 200 -160 200 {lab=#net4}
N -470 200 -370 200 {lab=B0}
N 280 -100 500 -100 {lab=G}
N 240 150 500 150 {lab=P}
N -460 90 -450 90 {lab=A0}
N -440 -260 -390 -260 {lab=B1}
N -310 -260 -260 -260 {lab=#net5}
N -410 -220 -400 -220 {lab=A1}
N -400 -220 -320 -220 {lab=A1}
N -40 130 -40 180 {lab=#net6}
N -40 130 -30 130 {lab=#net6}
N 40 170 120 170 {lab=#net1}
N -30 130 120 130 {lab=#net6}
N 40 -100 40 170 {lab=#net1}
N -240 90 -240 160 {lab=A0}
N -290 200 -240 200 {lab=#net4}
N -260 50 -260 200 {lab=#net4}
N -260 50 -220 50 {lab=#net4}
N -450 90 -410 90 {lab=A0}
N -320 -220 -280 -220 {lab=A1}
N -280 -220 -220 -220 {lab=A1}
N -260 -260 -220 -260 {lab=#net5}
N -220 -80 -180 -80 {lab=#net5}
N -240 -120 -180 -120 {lab=A1}
N -280 -120 -240 -120 {lab=A1}
N -280 -220 -280 -120 {lab=A1}
N -260 -260 -260 -80 {lab=#net5}
N -260 -80 -220 -80 {lab=#net5}
C {sky130_stdcells/nand2_1.sym} -160 -240 0 0 {name=x2 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} -120 -100 0 0 {name=x3 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/o21ai_1.sym} 200 -100 2 1 {name=x4 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} -330 200 0 0 {name=x5 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nand2_1.sym} -160 70 0 0 {name=x6 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} -100 180 0 0 {name=x7 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} 180 150 0 0 {name=x8 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {ipin.sym} -470 200 0 0 {name=p10 lab=B0}
C {ipin.sym} -460 90 0 0 {name=p11 lab=A0}
C {ipin.sym} -440 -260 0 0 {name=p12 lab=B1}
C {ipin.sym} -410 -220 0 0 {name=p13 lab=A1}
C {sky130_stdcells/inv_1.sym} -350 -260 0 0 {name=x41 VGND=GND VNB=GND VPB=VDD VPWR=VDD prefix=sky130_fd_sc_hd__ }
C {opin.sym} 500 -100 0 0 {name=p1 lab=G}
C {opin.sym} 500 150 0 0 {name=p2 lab=P}
C {ipin.sym} 250 -300 0 0 {name=p3 lab=GND}
C {ipin.sym} 250 -250 0 0 {name=p4 lab=VDD}
