# Devlog 0005 - format dispatch and decode tables

Since devlog 0004 (execute addi): the format layer was restructured around a single opcode dispatch and the decode tables moved into `code.zig`.

## Built

- `src/code.zig`:
  - `OpCode = enum(u7)` covering all RV32I opcode groups (`Lui`, `Auipc`, `Jal`, `Jalr`, `Branches`, `Loads`, `Stores`, `AluImmediate`, `AluRegister`, `System`).
  - per-group funct3 enums: `Funct3AluRegister`, `Funct3AluImmediate`, `Funct3Branch`, `Funct3Load`, `Funct3Store`, `Funct3System`.
  - `getFunct3(comptime op: OpCode) type` - maps an opcode group to its funct3 enum type at comptime.
- `src/format_view.zig`:
  - `Format` = `packed struct(u32) { opcode: OpCode, _: u25 }` with `execute()` dispatching per opcode to the `I`, `R`, `J`, `U`, `S`, `B` views.
  - `I`: `addi` implemented (sign-extend `imm`, add, write); loud placeholders for system/loads/jalr.
  - `R`: `add`/`sub` implemented via funct3/funct7 switches.
  - `J`, `U`, `S`, `B`: layout views, `execute` bodies still empty placeholders.
  - `from_instrution(u32) Format`, `into_instrution(anytype) u32`.
  - Tests: round-trip `0x00500093` ↔ `I`; I execute with `5` and `-1` vectors; R execute through the dispatcher (`x6=1`, `x7=2` → `x5=3`).
- `src/cpu.zig`:
  - `update_rd_register(rd, value)` - writes only when `rd != 0`.
  - fetch test now uses `std.mem.writeInt` instead of manual byte writes.

## Verified

- `zig test src/format_view.zig` → 4/4 pass.
- `zig test src/cpu.zig` → 1/1 pass.

## Decisions

- **The `rd == 0` guard lives at the write site**, not in dispatch: `jalr` must still jump when the link register is discarded, and `ecall` has `rd` bits = 0 by definition.
- **One opcode dispatch** in `Format.execute`; inner switches handle only funct3/funct7.
- **Enums as decode tables**: exact bit patterns for opcode groups and funct3 variants, one source of truth in `code.zig`.

## Gotchas met

- Skipping the whole instruction on `rd == 0` changes semantics (see jalr/system).
- A `switch` on an integer/enum needs exhaustive coverage or an `else` prong.
- Empty `execute` bodies silently do nothing - placeholders should be loud (`unreachable`/TODO).
- `Funct3System` encodes the wrong model: `ecall`/`ebreak` share funct3 `000` (the immediate distinguishes them); CSR ops use `001`-`011` and `101`-`111`.
- Lazy analysis: a file's tests and function bodies are only checked when something references them.

## Open

- Typos: `execute_alu_immediete`, `from_instrution` / `into_instrution`.
- Missing test for the `rd == 0` path (`addi x0, ...` leaves `x0` at 0).
- `step()` loop: still to come; pc-advance ownership to be revisited with branches.
