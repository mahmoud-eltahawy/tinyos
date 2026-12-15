# Lesson 0006 - The Execute Stage: ALU Operations and Immediates

**Concept:** execute is the ALU doing the actual computation with the values decode provided.

## The shape of it

For every arithmetic instruction:

- **Two inputs** - either `rs1` and `rs2` values, or `rs1` plus a **sign-extended immediate**.
- **One operation selector** - from opcode + funct3 + funct7.
- **One 32-bit result** - written to `rd`.

## The RV32I ALU operations

`add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra` (arithmetic shift keeps the sign bit), `slt` (signed less-than), `sltu` (unsigned less-than).

## Three facts

- **`sub` is `add` in disguise:** invert `rs2`, feed carry-in 1 - one adder serves both (payoff of lesson 0004).
- **Overflow wraps silently:** results are modulo 2³²; `0x7FFFFFFF + 1 = 0x80000000`, no trap.
- **Signedness only matters for comparisons and shifts** - add/and/or/xor give identical bits either way.

## Immediates

- `addi rd, rs1, imm`: **sign-extend `imm`** to 32 bits, then add to `rs1`, write to `rd`.
- Only the immediate is widened - `rs1` is already a full 32-bit value. The immediate is widened so both operands match in width for the adder.
- Example: `addi x5, x6, 0xFFF` with `x6 = 0x100` → imm = -1 → `x5 = 0xFF`.

## slt vs sltu

Same bits, different readings (lesson 0004):

- `slt`: interpret both signed, compare, write 1 or 0 to `rd`.
- `sltu`: same with unsigned interpretation.

Example: `x1 = 0xFFFFFFFF`, `x2 = 2` → `slt`: -1 < 2 → 1; `sltu`: 4294967295 < 2 → 0.

## Check passed

The student can state the algorithms: `addi` sign-extends only the immediate (to match `rs1`'s width), adds, writes `rd`; `slt` compares signed, `sltu` unsigned, writing 0/1. Mental arithmetic is explicitly not the goal - the emulator computes values.
