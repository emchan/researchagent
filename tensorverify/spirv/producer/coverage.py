#!/usr/bin/env python3
"""Per-opcode coverage of real ggml flash-attention SPIR-V modules against
TensorLean's Spirv `Op` inductive (lean/PtxSem/Spirv/Syntax.lean).

Usage: coverage.py <file.spv> [<file.spv> ...]
Emits a markdown report to stdout.

Classes:
  modelled  - an `Op` constructor exists (possibly with a recorded
              restriction, noted inline)
  decl      - structural/declarative instruction a decoder must skip or
              table (no proof obligation)
  gap       - semantic instruction with no `Op` constructor (proof gap)
"""
import json, struct, sys, os
from collections import defaultdict

GRAMMAR = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                       "grammar/spirv.core.grammar.json")
GLSL450 = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                       "grammar/extinst.glsl.std.450.grammar.json")

# --- opcode name -> model Op constructor (curated against Syntax.lean) -----
MODELLED = {
    # types the subset models
    "OpTypeVoid": "typeVoid", "OpTypeBool": "typeBool", "OpTypeInt": "typeInt",
    "OpTypeFloat": "typeFloat", "OpTypePointer": "typePointer",
    "OpTypeVector": "typeVector", "OpTypeArray": "typeArray",
    "OpTypeMatrix": "typeMatrix",
    # constants / variables / memory
    "OpConstant": "constantInt/constantFloat", "OpVariable": "variable",
    "OpLoad": "load", "OpStore": "store",
    # integer arithmetic (via ibin / dedicated)
    "OpIAdd": "ibin.add", "OpISub": "ibin.sub", "OpIMul": "ibin.mul",
    "OpSDiv": "ibin.sdiv", "OpUDiv": "ibin.udiv", "OpSRem": "ibin.smod",
    "OpUMod": "ibin.umod", "OpIAnd": "ibin.and", "OpIOr": "ibin.or",
    "OpIXor": "ibin.xor",
    "OpBitwiseAnd": "ibin.and",
    "OpReturnValue": "return",
    "OpFunctionCall": "function",
    "OpVectorShuffle": "shuffle",
    "OpPhi": "phi",
    "OpSwitch": "switch",
    "OpBitwiseOr": "ibin.or",
    "OpBitwiseXor": "ibin.xor",
    "OpCooperativeMatrixPerElementOpEXT": "cooperativeMatrixPerElementEXT",
    "OpUnreachable": "unreachable",
    "OpTensorLayoutSliceNV": "tensorLayoutSliceNV",
    "OpCooperativeMatrixLoadTensorNV": "cooperativeMatrixLoadTensorNV",
    "OpCreateTensorLayoutNV": "createTensorLayoutNV",
    "OpTensorLayoutSetDimensionNV": "tensorLayoutSetDimensionNV",
    "OpCooperativeMatrixReduceEXT": "cooperativeMatrixReduceEXT",
    "OpTensorLayoutSetStrideNV": "tensorLayoutSetStrideNV",
    "OpAll": "all",
    "OpCooperativeMatrixMulAddKHR": "cooperativeMatrixMulAddKHR",
    "OpCooperativeMatrixLengthKHR": "cooperativeMatrixLengthKHR",
    "OpFDot2MixAcc32VALVE": "fDot2MixAcc32VALVE",
    "OpCreateTensorViewNV": "createTensorViewNV",
    "OpTensorLayoutSetBlockSizeNV": "tensorLayoutSetBlockSizeNV",
    "OpVectorExtractDynamic": "vectorExtractDynamic",
    "OpGroupNonUniformFMax": "groupNonUniformFMax",
    "OpConvertFToS": "convertFToS",
    "OpGroupNonUniformFAdd": "groupNonUniformFAdd",
    "OpMatrixTimesScalar": "matrixTimesScalar",
    "OpTensorLayoutSetClampValueNV": "tensorLayoutSetClampValueNV",
    "OpCooperativeMatrixStoreTensorNV": "cooperativeMatrixStoreTensorNV",
    "OpGroupNonUniformShuffleXor": "groupShuffleXor",
    "OpShiftLeftLogical": "shl",
    "OpShiftRightLogical": "ibin.shr (subset: one shr convention)",
    "OpShiftRightArithmetic": "ibin.shr (subset: one shr convention)",
    "OpSNegate": "ineg",
    # logic / comparisons / select
    "OpLogicalAnd": "logicalAnd", "OpLogicalOr": "logicalOr",
    "OpLogicalNot": "logicalNot",
    "OpLogicalEqual": "icmp.eq", "OpLogicalNotEqual": "icmp.ne",
    "OpIEqual": "icmp.eq", "OpINotEqual": "icmp.ne",
    "OpUGreaterThan": "icmp.ugt", "OpUGreaterThanEqual": "icmp.uge",
    "OpULessThan": "icmp.ult", "OpULessThanEqual": "icmp.ule",
    "OpSGreaterThan": "icmp.sgt", "OpSGreaterThanEqual": "icmp.sge",
    "OpSLessThan": "icmp.slt", "OpSLessThanEqual": "icmp.sle",
    "OpSelect": "select",
    # conversions the subset models
    "OpUConvert": "uconvert", "OpSConvert": "sconvert", "OpBitcast": "bitcast",
    # composites
    "OpCompositeConstruct": "compositeConstruct",
    "OpCompositeExtract": "compositeExtract",
    "OpCompositeInsert": "compositeInsert",
    "OpCopyObject": "copy", "OpAccessChain": "accessChain",
    # float arithmetic
    "OpFAdd": "fbin.add", "OpFSub": "fbin.sub", "OpFMul": "fbin.mul",
    "OpFDiv": "fbin.div",
    # float family (increment #7): conversions with front-end-resolved wd,
    # comparisons as 0/1 at the operand width, sign-bit negation
    "OpFConvert": "fconvert (vector via Val.mapFcvt)",
    "OpConvertUToF": "ufconvert (vector via Val.mapFcvt)",
    "OpConvertSToF": "sfconvert (vector via Val.mapFcvt)",
    "OpFNegate": "fneg",
    "OpFOrdEqual": "fcmp.oeq (scalar; vector compares report wrong — recorded)",
    "OpFOrdNotEqual": "fcmp.one (scalar; recorded)",
    "OpFOrdLessThan": "fcmp.olt (scalar; recorded)",
    "OpFOrdLessThanEqual": "fcmp.ole (scalar; recorded)",
    "OpFOrdGreaterThan": "fcmp.ogt (scalar; recorded)",
    "OpFOrdGreaterThanEqual": "fcmp.oge (scalar; recorded)",
    "OpFUnordNotEqual": "fcmp.une (scalar; recorded)",
    # extended instructions (checked per instruction number)
    "OpExtInst": "extInst (27/21/4/1, scalar+vector) / fclamp (43, scalar+vector)",
    # vector float multiplication by scalar (increment #10)
    "OpVectorTimesScalar": "scalar float mul (vector via Val.mapFScale)",
    # integer dot
    "OpUDot": "udot", "OpSDot": "sdot",
    # subgroup collectives
    "OpGroupNonUniformShuffle": "groupShuffle",
    "OpGroupNonUniformShuffleUp": "groupShuffleUp",
    "OpGroupNonUniformShuffleDown": "groupShuffleDown",
    "OpGroupNonUniformBroadcast": "groupBroadcast",
    "OpGroupNonUniformAll": "groupAll", "OpGroupNonUniformAny": "groupAny",
    "OpGroupNonUniformIAdd": "groupReduce (gop=Reduce modelled; scans/clustered rejected)",
    # control flow
    "OpLabel": "label", "OpBranch": "branch",
    "OpBranchConditional": "branchConditional",
    "OpLoopMerge": "loopMerge", "OpSelectionMerge": "selectionMerge",
    "OpReturn": "return",
    # barriers
    "OpBarrier": "barrier", "OpControlBarrier": "controlBarrier",
    "OpMemoryBarrier": "memoryBarrier",
    # atomics
    "OpAtomicIAdd": "atom.iadd", "OpAtomicISub": "atom.isub",
    "OpAtomicUMin": "atom.umin", "OpAtomicUMax": "atom.umax",
    "OpAtomicSMin": "atom.smin", "OpAtomicSMax": "atom.smax",
    "OpAtomicAnd": "atom.and", "OpAtomicOr": "atom.or",
    "OpAtomicXor": "atom.xor", "OpAtomicIExchange": "atom.exchange",
    "OpAtomicCompareExchange": "atom.compareExchange",
    "OpAtomicCompareExchangeWeak": "atom.compareExchange",
}

# --- structural / declarative (decoder bookkeeping, no proof obligation) ---
DECL_EXPLICIT = {
    "OpNop", "OpName", "OpMemberName", "OpString", "OpSource",
    "OpSourceExtension", "OpSourceContinued", "OpExtension",
    "OpExtInstImport", "OpMemoryModel", "OpEntryPoint", "OpExecutionMode",
    "OpExecutionModeId", "OpCapability", "OpDecorate", "OpMemberDecorate",
    "OpDecorationGroup", "OpGroupDecorate", "OpGroupMemberDecorate",
    "OpUndef", "OpFunction", "OpFunctionParameter", "OpFunctionEnd",
    "OpTypeStruct", "OpTypeFunction", "OpTypeImage", "OpTypeSampler",
    "OpTypeSampledImage", "OpTypeRuntimeArray", "OpTypeForwardPointer",
    "OpTypeOpaque", "OpTypeEvent", "OpTypeDeviceEvent", "OpTypeQueue",
    "OpTypePipe", "OpTypePipeStorage",
}

def classify(name):
    if name in MODELLED:
        return "modelled", MODELLED[name]
    if name in DECL_EXPLICIT or name.startswith("OpType") \
       or name.startswith("OpConstant") or name.startswith("OpSpecConstant"):
        return "decl", "-"
    return "gap", ""

def load_grammar():
    g = json.load(open(os.path.expanduser(GRAMMAR)))
    op2name = {i["opcode"]: i["opname"] for i in g["instructions"]}
    name2op = {i["opname"]: i for i in g["instructions"]}
    cap = {}
    ext = {}
    for k in g["operand_kinds"]:
        if k["kind"] == "Capability":
            cap = {int(e["value"]): e["enumerant"] for e in k["enumerants"]}
        if k["kind"] == "GroupOperation":
            grp = {int(e["value"]): e["enumerant"] for e in k["enumerants"]}
    glsl = json.load(open(os.path.expanduser(GLSL450)))
    inst450 = {int(e["opcode"]): e["opname"]
               for e in glsl["instructions"]}
    return op2name, name2op, cap, grp, inst450

def parse_spv(path, op2name, name2op, cap, grp, inst450):
    data = open(path, "rb").read()
    words = list(struct.unpack("<%dI" % (len(data) // 4), data))
    if words[0] != 0x07230203:
        raise ValueError("bad magic in %s" % path)
    version = "%d.%d" % ((words[1] >> 16) & 0xFF, (words[1] >> 8) & 0xFF)
    bound = words[3]
    counts = defaultdict(int)          # opcode number -> count
    notes = defaultdict(lambda: defaultdict(int))  # opcode -> detail -> count
    caps, exts = set(), set()
    i = 5
    while i < len(words):
        wc, opc = words[i] >> 16, words[i] & 0xFFFF
        if wc == 0:
            raise ValueError("zero wordcount at word %d" % i)
        ops = words[i + 1:i + wc]
        counts[opc] += 1
        name = op2name.get(opc, "Op#%d" % opc)
        if name == "OpCapability" and ops:
            caps.add(cap.get(ops[0], str(ops[0])))
        elif name == "OpExtension" and ops:
            raw = b"".join(struct.pack("<I", w) for w in ops)
            exts.add(raw.split(b"\0")[0].decode("ascii", "replace"))
        elif name == "OpExtInst" and len(ops) >= 4:
            n = ops[3]
            notes["OpExtInst"][inst450.get(n, "inst#%d" % n)] += 1
        elif name == "OpGroupNonUniformIAdd" and len(ops) >= 4:
            notes["OpGroupNonUniformIAdd"][grp.get(ops[3], str(ops[3]))] += 1
        i += wc
    return dict(version=version, bound=bound, counts=counts, notes=notes,
                caps=caps, exts=exts, total=sum(counts.values()))

def main():
    op2name, name2op, cap, grp, inst450 = load_grammar()
    rows = []
    for p in sys.argv[1:]:
        rows.append((os.path.basename(p), parse_spv(
            p, op2name, name2op, cap, grp, inst450)))

    print("# ggml flash-attention SPIR-V coverage vs TensorLean `Op`")
    print()
    print("Produced by `%s`." % os.path.basename(__file__))
    print()
    print("| module | SPIR-V | bound | instructions | modelled | decl | gap |")
    print("|---|---|---|---|---|---|---|")
    union = defaultdict(int)
    union_notes = defaultdict(lambda: defaultdict(int))
    union_caps, union_exts = set(), set()
    gap_by_mod = defaultdict(lambda: defaultdict(int))
    model_by_mod = defaultdict(lambda: defaultdict(int))
    for name, r in rows:
        cls_total = defaultdict(int)
        for opc, n in r["counts"].items():
            oname = op2name.get(opc, "Op#%d" % opc)
            c, _ = classify(oname)
            cls_total[c] += n
            union[opc] += n
            if c == "gap":
                gap_by_mod[name][oname] += n
            if c == "modelled":
                model_by_mod[name][oname] += n
        for k, d in r["notes"].items():
            for kk, v in d.items():
                union_notes[k][kk] += v
        union_caps |= r["caps"]
        union_exts |= r["exts"]
        print("| %s | %s | %d | %d | %d | %d | %d |" % (
            name, r["version"], r["bound"], r["total"],
            cls_total["modelled"], cls_total["decl"], cls_total["gap"]))

    print()
    print("## Union: opcodes by class")
    print()
    by_cls = defaultdict(list)
    for opc, n in sorted(union.items(), key=lambda x: -x[1]):
        oname = op2name.get(opc, "Op#%d" % opc)
        c, note = classify(oname)
        by_cls[c].append((oname, n, note))
    for cls, title in (("modelled", "Modelled (Op constructor exists)"),
                       ("decl", "Declarative / structural (decoder skip)"),
                       ("gap", "GAPS (semantic, no Op constructor)")):
        print("### %s" % title)
        print()
        print("| opcode | total | note |")
        print("|---|---|---|")
        for oname, n, note in by_cls[cls]:
            print("| %s | %d | %s |" % (oname, n, note))
        print()

    if union_notes:
        print("## Operand-level detail")
        print()
        for k, d in union_notes.items():
            print("- `%s`: %s" % (k, ", ".join(
                "`%s` ×%d" % (kk, v) for kk, v in sorted(d.items()))))
        print()
    print("## Capabilities / extensions demanded")
    print()
    print("- capabilities: %s" % ", ".join("`%s`" % c for c in sorted(union_caps)))
    if union_exts:
        print("- extensions: %s" % ", ".join("`%s`" % e for e in sorted(union_exts)))
    print()
    print("## Capabilities / extensions demanded (per module)")
    print()
    for name, r in rows:
        print("- **%s**: caps %s%s" % (
            name,
            ", ".join("`%s`" % c for c in sorted(r["caps"])),
            ("; ext " + ", ".join("`%s`" % e for e in sorted(r["exts"])))
            if r["exts"] else ""))
    print()
    print("## Gap detail per module")
    print()
    for name, _ in rows:
        g = gap_by_mod[name]
        if g:
            print("- **%s**: %s" % (name, ", ".join(
                "`%s` ×%d" % (k, v) for k, v in sorted(g.items(), key=lambda x: -x[1]))))
        else:
            print("- **%s**: none" % name)

if __name__ == "__main__":
    main()
