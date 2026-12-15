# Lesson 0003 - Fetch, Decode, Execute

**Concept:** the CPU loop - fetch, decode, execute, advance - and what a taken branch does to the pc.

## The loop

1. **Fetch** - read the 32-bit word at `pc` from memory.
2. **Decode** - split the 32 bits into fields: an *opcode* (what operation), register names, constants. Decoding is a table lookup: bit pattern → meaning.
3. **Execute** - read the named registers, compute, write a result - or access memory, or change the pc.
4. **Advance** - `pc += 4`, unless the instruction overwrote the pc.

The CPU does not "understand" instructions; decode is mechanical pattern matching defined by the ISA spec.

## Branch targets

- **Taken** branch: `pc = pc + offset` (offset is encoded in the instruction, signed - can go backwards for loops).
- **Not taken**: `pc += 4`.

Example: taken `beq` at `0x2000` with offset `0xC` → next fetch at `0x200C`; not taken → `0x2004`.

## Fetch is a 32-bit load

In RV32I every instruction is exactly 32 bits = 4 bytes. Memory is byte-addressed, so fetch reads 4 bytes at `pc` and reassembles them **little-endian** (lesson 0001). Wrong byte order → the decoder sees a different instruction.

## Check passed

- Described all three phases correctly.
- Instruction comes from memory at the address in the pc.
- The opcode identifies the operation.
- Branch target arithmetic: `0x2000 + 0xC = 0x200C` taken; `0x2004` not taken.
