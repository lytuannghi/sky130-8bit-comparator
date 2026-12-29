#!/usr/bin/env python3
"""
pex2sta.py - Chuyen ket qua extract cua Magic (co tu ky sinh) thanh
  (1) netlist Verilog muc cong, GIU PHAN CAP va TEN INSTANCE giong schematic
  (2) file SPEF (tu day tap trung cho moi net) de OpenSTA doc bang read_spef.

Magic 8.3 khong co lenh xuat SPEF, nen can buoc chuyen doi nay.

Cach dung (trong thu muc opensta/):
    python3 pex2sta.py ../magic/comp_8bit_pex.spice comp_8bit ../xschem/comp_8bit.v
Tao ra:
    comp_8bit_post.v   netlist lay tu LAYOUT (phan cap giong schematic, nen
                       file VCD cua iverilog gan duoc hoat dong cho moi chan)
    comp_8bit.spef     tong tu day (lumped C) cua tung net tin hieu

Mo hinh (ghi vao bao cao):
  * Chi lay tu day, khong lay dien tro day (day chi dai vai um).
  * Tu ghep giua hai net tin hieu duoc cong vao ca hai net (Miller = 1).
  * Khong cong tu ben trong standard cell (da co trong file .lib).
  * Gia tri am cua Magic la phan hieu chinh phan cap, duoc cong nguyen;
    tong cua mot net nho hon 0 thi lay bang 0.
"""
import re
import sys
from collections import defaultdict, OrderedDict

POWER = {"VDD", "GND", "VPWR", "VGND", "VPB", "VNB", "SUB", "VSUBS"}
OUT_PINS = {"Y", "X"}
LOGIC_PINS = {"A", "B", "C", "D", "A1", "A2", "A3", "B1", "B2", "B_N",
              "A_N", "C1", "Y", "X"}
SKIP = ("sky130_fd_sc_hd__tap", "sky130_fd_sc_hd__fill",
        "sky130_fd_sc_hd__decap", "sky130_fd_sc_hd__diode")


def si(v):
    m = re.fullmatch(r"(-?[0-9.eE+-]+)([a-zA-Z]*)", v)
    scale = {"": 1, "f": 1e-15, "a": 1e-18, "p": 1e-12, "n": 1e-9,
             "u": 1e-6, "m": 1e-3}
    return float(m.group(1)) * scale[m.group(2).lower()[:1]]


def read_spice(path):
    lines, cur = [], ""
    for raw in open(path):
        raw = raw.rstrip("\n")
        if raw.startswith("+"):
            cur += " " + raw[1:]
            continue
        if cur:
            lines.append(cur)
        cur = raw
    if cur:
        lines.append(cur)
    sub, name = OrderedDict(), None
    for ln in lines:
        t = ln.split()
        if not t or t[0].startswith("*"):
            continue
        k = t[0].lower()
        if k == ".subckt":
            name = t[1]
            sub[name] = {"ports": t[2:], "inst": [], "cap": []}
        elif k == ".ends":
            name = None
        elif name is None:
            continue
        elif k.startswith("x"):
            toks = [x for x in t[1:] if "=" not in x]
            sub[name]["inst"].append([t[0][1:], toks[:-1], toks[-1]])
        elif k.startswith("c"):
            sub[name]["cap"].append((t[1], t[2], si(t[3])))
    return sub


def leaf(cell):
    return cell.startswith("sky130_fd_sc_hd__")


def real_port(p):
    """Cong that cua khoi con (khong phai nut noi bo Magic xuat ra)."""
    return p not in POWER and "/" not in p and "#" not in p


def vid(n):
    if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", n):
        return n
    return "n_" + re.sub(r"[^A-Za-z0-9_]", "_", n)


def read_verilog_top(path, top):
    """{inst: (cell, {pin: net})} cua module top trong netlist schematic."""
    txt = open(path).read()
    m = re.search(r"module\s+%s\b(.*?)endmodule" % top, txt, re.S)
    body = re.sub(r"//.*", "", m.group(1))
    res = {}
    for cm in re.finditer(r"(\w+)\s+(\w+)\s*\((.*?)\)\s*;", body, re.S):
        cell, inst, conns = cm.groups()
        if cell in ("module", "input", "output", "wire"):
            continue
        pins = dict(re.findall(r"\.(\w+)\s*\(\s*([\w\[\]]+)\s*\)", conns))
        if pins:
            res[inst] = (cell, pins)
    return res


def main():
    pex, top = sys.argv[1], sys.argv[2]
    sch = sys.argv[3] if len(sys.argv) > 3 else None
    sub = read_spice(pex)

    # ---------- doi ten cell roi o top cho giong schematic ---------------
    if sch:
        S = read_verilog_top(sch, top)
        L = {i: (c, dict(zip(sub[c]["ports"], n))) for i, n, c in sub[top]["inst"]}
        eq = {}                                   # net layout -> net schematic
        for p in sub[top]["ports"]:
            eq[p] = p
        rename = {}
        for _ in range(10):
            for li, (lc, lp) in L.items():
                cand = [si_ for si_, (sc, sp) in S.items() if sc == lc]
                if li in S:
                    cand = [li]
                for si_ in cand:
                    sc, sp = S[si_]
                    if si_ in rename.values() and rename.get(li) != si_:
                        continue
                    ok = all(eq.get(lp[p], sp[p]) == sp[p] for p in sp if p in lp)
                    known = sum(lp[p] in eq for p in sp if p in lp)
                    if ok and (li == si_ or known >= 2):
                        rename[li] = si_
                        for p in sp:
                            if p in lp:
                                eq[lp[p]] = sp[p]
                        break
        for ins in sub[top]["inst"]:
            ins[0] = rename.get(ins[0], ins[0])
        missing = set(S) - set(rename.values())
        if missing:
            print("Canh bao: khong ghep duoc instance schematic:", missing)

    # ---------- lam phang de cong tu, giu ten phan cap -------------------
    leaves = []          # (inst_path, cell, {pin: flat_net})
    caps = []

    def walk(cell, prefix, portmap):
        alias = {}
        for iname, nodes, child in sub[cell]["inst"]:
            if not leaf(child):
                for p, n in zip(sub[child]["ports"], nodes):
                    if not real_port(p) and p not in POWER:
                        alias[n] = prefix + iname + "/" + p

        def g(n):
            if n in portmap:
                return portmap[n]
            if n in alias:
                return alias[n]
            return prefix + n
        for a, b, c in sub[cell]["cap"]:
            caps.append((g(a), g(b), c))
        for iname, nodes, child in sub[cell]["inst"]:
            if leaf(child):
                if child.startswith(SKIP):
                    continue
                pins = {p: g(n) for p, n in zip(sub[child]["ports"], nodes)}
                leaves.append((prefix + iname, child, pins))
            else:
                cmap = {p: g(n) for p, n in zip(sub[child]["ports"], nodes)
                        if real_port(p) or p in POWER}
                walk(child, prefix + iname + "/", cmap)

    walk(top, "", {p: p for p in sub[top]["ports"]})

    conn = defaultdict(list)
    for inst, cell, pins in leaves:
        for p, n in pins.items():
            if p in LOGIC_PINS:
                conn[n].append((inst, p))
    ports = [p for p in sub[top]["ports"] if p not in POWER]
    drv = {n for n, l in conn.items() if any(p in OUT_PINS for _, p in l)}
    outputs = [p for p in ports if p in drv]
    inputs = [p for p in ports if p not in drv]

    ctot = defaultdict(float)
    for a, b, c in caps:
        for n in (a, b):
            if n in conn:
                ctot[n] += c

    # ten phan cap cua net trong SPEF: net noi bo khoi con -> "x1/n_..."
    hiers = {i for i, n, c in sub[top]["inst"] if not leaf(c)}

    def spef_name(n):
        insts = {i.split("/")[0] for i, _ in conn[n]}
        h = n.split("/")[0]
        if "/" in n and h in hiers and insts == {h} and not any(
                n == pn for pn in top_nets):
            return h + "/" + vid(n[len(h) + 1:])
        return vid(n)

    top_nets = set(ports)
    for iname, nodes, child in sub[top]["inst"]:
        for p, nd in zip(sub[child]["ports"], nodes):
            if leaf(child) or real_port(p):
                top_nets.add(nd)

    # ---------- Verilog phan cap ----------------------------------------
    out = []
    for cname, sc in sub.items():
        if cname == top or leaf(cname):
            continue
        rp = [p for p in sc["ports"] if real_port(p)]
        outs = set()
        for iname, nodes, child in sc["inst"]:
            for p, n in zip(sub[child]["ports"], nodes):
                if p in OUT_PINS and n in rp:
                    outs.add(n)
        out.append(f"module {cname} (")
        out.append(",\n".join(f"  {'output' if p in outs else 'input'} wire {p}"
                              for p in rp) + "\n);")
        wires = set()
        body = []
        for iname, nodes, child in sc["inst"]:
            if child.startswith(SKIP):
                continue
            pins = dict(zip(sub[child]["ports"], nodes))
            ps = []
            for p, n in pins.items():
                if p in LOGIC_PINS:
                    if n not in rp:
                        wires.add(vid(n))
                    ps.append(f".{p}({vid(n)})")
            body.append(f"{child} {iname} ( {', '.join(ps)} );")
        out += [f"wire {w};" for w in sorted(wires)] + body + ["endmodule", ""]

    out.append(f"module {top} (")
    out.append(",\n".join([f"  input wire {p}" for p in inputs] +
                          [f"  output wire {p}" for p in outputs]) + "\n);")
    wires, body = set(), []
    for iname, nodes, child in sub[top]["inst"]:
        if child.startswith(SKIP):
            continue
        pins = dict(zip(sub[child]["ports"], nodes))
        ps = []
        for p, n in pins.items():
            if (leaf(child) and p in LOGIC_PINS) or (not leaf(child) and real_port(p)):
                if n not in ports:
                    wires.add(vid(n))
                ps.append(f".{p}({vid(n)})")
        body.append(f"{child} {iname} ( {', '.join(ps)} );")
    out += [f"wire {w};" for w in sorted(wires)] + body + ["endmodule", ""]
    open(f"{top}_post.v", "w").write("// Netlist tao tu layout (pex2sta.py)\n" +
                                      "\n".join(out))

    # ---------- SPEF -----------------------------------------------------
    with open(f"{top}.spef", "w") as f:
        f.write('*SPEF "IEEE 1481-1998"\n')
        f.write(f'*DESIGN "{top}"\n*DATE "-"\n*VENDOR "magic + pex2sta.py"\n')
        f.write('*PROGRAM "pex2sta.py"\n*VERSION "2.0"\n')
        f.write('*DESIGN_FLOW "LUMPED_C"\n*DIVIDER /\n*DELIMITER :\n')
        f.write('*BUS_DELIMITER [ ]\n*T_UNIT 1 NS\n*C_UNIT 1 FF\n')
        f.write('*R_UNIT 1 OHM\n*L_UNIT 1 HENRY\n\n*PORTS\n')
        for p in inputs:
            f.write(f"{p} I\n")
        for p in outputs:
            f.write(f"{p} O\n")
        f.write("\n")
        for n in sorted(conn):
            c = max(ctot[n], 0.0) * 1e15
            sn = spef_name(n)
            f.write(f"*D_NET {sn} {c:.5f}\n*CONN\n")
            nodes = []
            if n in ports:
                f.write(f"*P {n} {'I' if n in inputs else 'O'}\n")
                nodes.append(n)
            for inst, pin in conn[n]:
                f.write(f"*I {inst}:{pin} {'O' if pin in OUT_PINS else 'I'}\n")
                nodes.append(f"{inst}:{pin}")
            f.write(f"*CAP\n1 {sn}:1 {c:.5f}\n*RES\n")
            for i, nd in enumerate(nodes, 1):
                f.write(f"{i} {sn}:1 {nd} 0.001\n")
            f.write("*END\n\n")

    print(f"leaf cells: {len(leaves)}   signal nets: {len(conn)}")
    print(f"total signal-net wire C: {sum(max(v, 0) for v in ctot.values())*1e15:.2f} fF")
    for n in sorted(conn, key=lambda k: -ctot[k])[:6]:
        print(f"  {n:20s} {ctot[n]*1e15:7.3f} fF")
    print(f"wrote {top}_post.v and {top}.spef")


if __name__ == "__main__":
    main()
