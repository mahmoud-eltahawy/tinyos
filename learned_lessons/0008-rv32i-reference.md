# Lesson 0008 - RV32I Quick Reference

Reference table, not a concept check. Bit 0 = least significant bit.

## Registers (x → ABI name)

| x | name | role | x | name | role |
|---|------|------|---|------|------|
| 0 | zero | always 0 | 16 | a6 | argument |
| 1 | ra | return address | 17 | a7 | argument |
| 2 | sp | stack pointer | 18-27 | s2-s11 | saved |
| 3 | gp | global pointer | 28-31 | t3-t6 | temporaries |
| 4 | tp | thread pointer | 10-11 | a0-a1 | return value |
| 5-7 | t0-t2 | temporaries | 12-17 | a2-a7 | arguments |
| 8 | s0/fp | frame pointer | 9 | s1 | saved |

## Opcodes (bits 6-0)

| opcode | instruction | format |
|--------|-------------|--------|
| `0x37` | `lui` | U |
| `0x17` | `auipc` | U |
| `0x6F` | `jal` | J |
| `0x67` | `jalr` | I |
| `0x63` | branches (`beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu`) | B |
| `0x03` | loads (`lb`, `lh`, `lw`, `lbu`, `lhu`) | I |
| `0x23` | stores (`sb`, `sh`, `sw`) | S |
| `0x13` | ALU immediate (`addi`, `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`) | I |
| `0x33` | ALU register (`add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and`) | R |
| `0x73` | system (`ecall`, `ebreak`, CSR ops) | I |

## funct3 / funct7

| group | funct3 | variant |
|-------|--------|---------|
| `0x33` OP | 000 | `add` (funct7 0) / `sub` (funct7 `0x20`) |
| | 001 | `sll` |
| | 010 | `slt` |
| | 011 | `sltu` |
| | 100 | `xor` |
| | 101 | `srl` (f7 0) / `sra` (f7 `0x20`) |
| | 110 | `or` |
| | 111 | `and` |
| `0x13` OP-IMM | 000 | `addi` |
| | 001 | `slli` (funct7 = shift amount) |
| | 010 / 011 | `slti` / `sltiu` |
| | 100 | `xori` |
| | 101 | `srli` (f7 0) / `srai` (f7 `0x20`) |
| | 110 / 111 | `ori` / `andi` |
| `0x63` BRANCH | 000 / 001 | `beq` / `bne` |
| | 100 / 101 | `blt` / `bge` |
| | 110 / 111 | `bltu` / `bgeu` |
| `0x03` LOAD | 000 / 001 / 010 | `lb` / `lh` / `lw` |
| | 100 / 101 | `lbu` / `lhu` |
| `0x23` STORE | 000 / 001 / 010 | `sb` / `sh` / `sw` |

## Formats (bit ranges)

| format | 31..25 | 24..20 | 19..15 | 14..12 | 11..7 | 6..0 |
|--------|--------|--------|--------|--------|-------|------|
| R | funct7 | rs2 | rs1 | funct3 | rd | opcode |
| I | imm[11:0] (31..20) | | rs1 | funct3 | rd | opcode |
| S | imm[11:5] | rs2 | rs1 | funct3 | imm[4:0] | opcode |
| B | imm[12\|10:5] | rs2 | rs1 | funct3 | imm[4:1\|11] | opcode |
| U | imm[31:12] | | | | rd | opcode |
| J | imm[20\|10:1\|11\|19:12] | | | | rd | opcode |

B and J immediates are deliberately scrambled to keep register fields aligned - handle them when branches are implemented.
