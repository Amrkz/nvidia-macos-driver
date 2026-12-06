#!/usr/bin/python3 -I
"""Rewrites the flat-namespace weak imports of a Mach-O dylib to look only in the dylib itself.

 Mesa's entry-point tables reference every driver entry point as a weak undefined symbol (nvk_*, vk_common_*, wsi_*).
 On macOS these are linked as dynamic lookups, so at every dlopen dyld searches every loaded image for each one
 (2,964 names in libvulkan_nouveau.dylib of Driver 3.2) and finds nothing: about 0.2 s in each process that creates
 a Metal device. Nothing defines these names, so the result of the lookup is always "null". Looking in the dylib
 itself gives the same null without walking the other images.

   flat_weak_to_self.py check  <dylib> [other images...]   report only; exit 1 if any name is defined somewhere
   flat_weak_to_self.py patch  <in.dylib> <out.dylib>      write the rewritten copy (re-sign it afterwards)

 Only LC_DYLD_INFO(_ONLY) x86_64 thin files. A bind is rewritten only when it is weak-import AND flat-lookup AND the
 name is not defined in the dylib. One byte per ordinal opcode changes (0x3E -> 0x10); sizes and offsets stay."""
import struct, subprocess, sys
LC_DYLD_INFO, LC_DYLD_INFO_ONLY = 0x22, 0x80000022
def uleb(b, i):
    r = s = 0
    while True:
        c = b[i]; i += 1; r |= (c & 0x7f) << s; s += 7
        if not c & 0x80: return r, i
def parse(data):
    magic, cpu, _, ftype, ncmds, szcmds, flags, _ = struct.unpack_from("<IiiIIIII", data, 0)
    if magic != 0xfeedfacf: sys.exit("STOP: not a thin 64-bit Mach-O")
    off = 32
    for _ in range(ncmds):
        cmd, size = struct.unpack_from("<II", data, off)
        if cmd in (LC_DYLD_INFO, LC_DYLD_INFO_ONLY):
            f = struct.unpack_from("<10I", data, off + 8)   # rebase, bind, weak_bind, lazy_bind, export (off,size each)
            return f[2], f[3]
        off += size
    sys.exit("STOP: no LC_DYLD_INFO (chained fixups are not handled)")
def walk(data, boff, bsize):
    """yields (ordinal_opcode_offset, ordinal, symbol, flags, count) for each bind run"""
    i, end = boff, boff + bsize; ordop = None; ordinal = 0; sym = None; fl = 0; out = []
    def hit(n=1): out.append((ordop, ordinal, sym, fl, n))
    while i < end:
        b = data[i]; op, imm = b & 0xf0, b & 0x0f; at = i; i += 1
        if op == 0x00: break                                   # DONE
        elif op == 0x10: ordop, ordinal = at, imm              # SET_DYLIB_ORDINAL_IMM
        elif op == 0x20: ordop = at; ordinal, i = uleb(data, i)  # SET_DYLIB_ORDINAL_ULEB
        elif op == 0x30: ordop, ordinal = at, (0 if imm == 0 else imm - 16)   # SET_DYLIB_SPECIAL_IMM
        elif op == 0x40:                                       # SET_SYMBOL_TRAILING_FLAGS_IMM
            fl = imm; j = data.index(b"\0", i); sym = data[i:j].decode(); i = j + 1
        elif op == 0x50: pass                                  # SET_TYPE_IMM
        elif op == 0x60: _, i = uleb(data, i)                  # SET_ADDEND_SLEB (same length rule)
        elif op == 0x70: _, i = uleb(data, i)                  # SET_SEGMENT_AND_OFFSET_ULEB
        elif op == 0x80: _, i = uleb(data, i)                  # ADD_ADDR_ULEB
        elif op == 0x90: hit()                                 # DO_BIND
        elif op == 0xa0: hit(); _, i = uleb(data, i)           # DO_BIND_ADD_ADDR_ULEB
        elif op == 0xb0: hit()                                 # DO_BIND_ADD_ADDR_IMM_SCALED
        elif op == 0xc0: n, i = uleb(data, i); _, i = uleb(data, i); hit(n)   # DO_BIND_ULEB_TIMES_SKIPPING_ULEB
        else: sys.exit("STOP: bind opcode 0x%02x at %d is not handled" % (b, at))
    return out
def defined(path, exported_only):
    out = subprocess.run(["nm", "-gU" if exported_only else "-U", path], capture_output=True, text=True).stdout
    return {l.split()[-1] for l in out.splitlines() if l.strip()}
def plan(path):
    data = bytearray(open(path, "rb").read()); boff, bsize = parse(data); runs = walk(data, boff, bsize)
    mine = defined(path, False)
    byop = {}
    for ordop, ordinal, sym, fl, n in runs: byop.setdefault(ordop, []).append((ordinal, sym, fl, n))
    change, names, kept = [], set(), 0
    for ordop, rs in byop.items():
        if rs[0][0] != -2: continue
        ok = all((fl & 1) and sym not in mine for _, sym, fl, _ in rs)
        if not ok: kept += len(rs); continue
        if data[ordop] != 0x3e: sys.exit("STOP: ordinal opcode at %d is 0x%02x, expected 0x3e" % (ordop, data[ordop]))
        change.append(ordop); names.update(s for _, s, _, _ in rs)
    return data, change, names, kept, sum(1 for r in runs if r[1] == -2)
mode = sys.argv[1]
data, change, names, kept, flat = plan(sys.argv[2])
print("flat-lookup bind runs: %d; rewritable (weak import, not defined here): %d opcodes, %d names; left alone: %d" % (flat, len(change), len(names), kept))
if mode == "check":
    bad = 0
    for other in sys.argv[3:]:
        both = names & defined(other, True); bad += len(both)
        print("%s exports %d of them%s" % (other, len(both), (": " + " ".join(sorted(both)[:5])) if both else ""))
    sys.exit(1 if bad else 0)
elif mode == "patch":
    for o in change: data[o] = 0x10
    open(sys.argv[3], "wb").write(data); print("wrote %s (%d bytes changed)" % (sys.argv[3], len(change)))
