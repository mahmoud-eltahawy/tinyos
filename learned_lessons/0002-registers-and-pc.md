# Lesson 0002 - Registers and the pc

**Concept:** the CPU's state - a small set of named 32-bit registers plus the program counter. (Target ISA: RV32I, the RISC-V 32-bit integer base instruction set.)

## The register file

- 32 registers, `x0`-`x31`, each 32 bits, living **inside** the CPU.
- An instruction refers to a register by **name**, encoded as a 5-bit field: 2⁵ = 32 possible names.
- Registers are not memory: there is no address space around them. You cannot take the address of `x5`.

## x0 - the zero register

`x0` is hardwired to zero: reads always return 0, writes are discarded. The assembler uses it to fake instructions that the hardware doesn't have:

- `mv rd, rs` → `addi rd, rs, 0` (copy: add nothing)
- `li rd, 5` → `addi rd, x0, 5` (zero + constant)
- `beqz rs, target` → `beq rs, x0, target` (compare against permanent zero)
- `nop` → `addi x0, x0, 0` (result thrown away)

In the emulator: reads of register 0 return 0; writes to it are ignored.

## The pc

- Not a general-purpose register: it cannot be used as an arithmetic operand.
- Holds the **32-bit address of the next instruction**.
- In RV32I every instruction is 4 bytes, so a normal instruction does `pc += 4` - plain hex addition.
- Branches and jumps **overwrite** the pc with a target address instead.

## Hex addition drill (pc arithmetic)

Add digit by digit from the right; a digit that reaches 16 (`0x10`) becomes `0` with a carry of 1.

- `0x2FFC + 4 = 0x3000`
- `0x0FFC + 4 = 0x1000`
- `0x2A98 + 4 = 0x2A9C`
- `0x3FFF + 4 = 0x4003`

## Check passed

- 5 bits name 32 registers (2⁵).
- `x0` enables pseudo-instructions.
- The pc is not a general register; it holds the next instruction's address.
- pc advances by 4 per RV32I instruction; branches overwrite it.
- Registers are referred to by name, memory by address - never confused.
