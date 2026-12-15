# Lesson 0005 - Instruction Formats

**Concept:** the 32 bits of an instruction are divided into fields at fixed positions. The **opcode** (bits 0-6) tells the decoder which layout ("format") applies.

## The six RV32I formats

| format | used for | layout (bits 31 → 0) |
|--------|----------|----------------------|
| **R** | reg-reg arithmetic (`add`, `sub`, `and`, `xor`, shifts) | funct7 \| rs2 \| rs1 \| funct3 \| rd \| opcode |
| **I** | `addi`, loads (`lw`), `jalr`, `ecall` | imm[11:0] \| rs1 \| funct3 \| rd \| opcode |
| **S** | stores (`sw`) | imm[11:5] \| rs2 \| rs1 \| funct3 \| imm[4:0] \| opcode |
| **B** | branches | imm bits \| rs2 \| rs1 \| funct3 \| imm bits \| opcode |
| **U** | `lui`, `auipc` | imm[31:12] \| rd \| opcode |
| **J** | `jal` | imm bits \| rd \| opcode |

## Key ideas

- **The opcode selects the format.** Decode = read opcode → know layout → extract fields.
- **Register fields sit at fixed positions** (`rs1` always 19-15, `rs2` always 24-20). Reason: hardware simplicity and speed - the CPU can start reading the register file while the opcode is still being decoded, and the wiring never needs to shift register indices around.
- **An immediate is a constant stored inside the instruction** (not in a register): `addi x5, x6, 10` - the 10.
- Immediates are **sign-extended** when widened to 32 bits (lesson 0004). How the ALU uses them is the *execute* stage - parked for later.
- B and J have their immediate bits scrambled to keep register fields aligned: ugly for humans, cheap for hardware.

## Check passed

- `add` → R, `addi` → I, `lw` → I, `sw` → S, `beq` → B, `jal` → J - all correct.
- Explained why register fields are at fixed positions (parallel register read during decode).

## Parked

- ALU behavior with sign-extended immediates (e.g. `addi x5, x6, 0xFFF` adds -1) - belongs to the execute stage, will be its own concept.
