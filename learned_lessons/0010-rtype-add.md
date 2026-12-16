# Lesson 0010 - R-type and add

**Concept:** register-register instructions: one format, many instructions, selected by funct3/funct7.

## Layout

```
opcode u7 | rd u5 | funct3 u3 | rs1 u5 | rs2 u5 | funct7 u7   = 32 bits
```

No immediate - the bits that I-type spends on `imm[11:0]` go to a **second register source** (`rs2`) and `funct7`. R-type operates on two register values.

## One format, many instructions

Opcode `0x33` = "register-register ALU". It is a two-level menu:

- `funct3` = which family (`000` = add/sub, `111` = and, ...)
- `funct7` = which one exactly (`0` = add, `0x20` = sub)

| instruction | opcode | funct3 | funct7 | meaning |
|-------------|--------|--------|--------|---------|
| `add` | `0x33` | 000 | 0 | `rd = rs1 + rs2` |
| `sub` | `0x33` | 000 | `0x20` | `rd = rs1 - rs2` |

The mnemonic `add x5, x6, x7` hides funct3/funct7 - the assembler fills them in. The CPU never sees "add", only bits, and the decoder's table maps the combination to the operation.

## Executing

- `rd = from7to11`, `rs1 = from15to19`, `rs2 = from20to24`.
- `registers[rd] = registers[rs1] +% registers[rs2]` - wrapping, like all RV32 arithmetic.
- `rd == 0` guard applies here too: `x0` ignores writes for every instruction that names `rd`.

Test vector: `0x007302B3` = `add x5, x6, x7`.

## Check passed

- Distinguished `add` from `sub` via opcode group + funct3 + funct7.
- Explained why R-type can afford `rs2` and `funct7` (no immediate needed - both operands are registers).
- Identified `rs1`/`rs2` as sources and `rd` as destination in `0x007302B3`.
