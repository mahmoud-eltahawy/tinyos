# Devlog 0004 - execute addi

Feature 1: the emulator executes its first instruction.

## Built

- `src/format_view.zig`: `IFormat.execute(cpu)` - sign-extends `imm` (`u12` → `i12` bitcast → widen to `i32` → bitcast to `u32`) and writes `registers[rs1] +% imm` into `registers[rd]`. `fromFields` is `pub`.
- `src/cpu.zig`: `pub fn execute(cpu: *Cpu, format: anytype)` - central dispatch: skips when `rd == 0`, else calls `format.execute(cpu)`.
- `src/execute.zig` deleted (logic moved into the format view).

## Verified

- `zig test src/cpu.zig` → 4 tests OK, including:
  - `addi x1, x0, 5` → `x1 == 5` (`0x00500093`)
  - `addi x1, x0, -1` → `x1 == 0xFFFFFFFF` (`0xFFF00093`) - proves the sign extension.

## Decisions

- Each format owns its `execute`; `Cpu.execute` dispatches via `anytype` (duck typing: needs `.rd` and `.execute`).
- `rd == 0` guard lives in the dispatcher. To revisit: stores/branches have no `rd` (S-type reuses those bits for `imm`), so dispatch must key on opcode before guarding.

## Gotchas met

- `@bitCast` requires equal bit size: `i12 → i32` must be a plain widening assignment (which sign-extends), not a bitcast. Bitcast is only for same-size reinterpretation (`i32 ↔ u32`).
- `u12 → i32` does not sign-extend - `0xFFF` would become 4095.
- Mixed signedness (`i32 + u5`) does not compile; the machine's arithmetic is `u32` wrapping (`+%`).
- `i.rs1` is a register *index*; the ALU needs `registers[i.rs1]`.
- Nesting order: `fromFields(decode(word))`, and the callee must be `pub` across files.

## Next

- `add` (R-type), then `step()`: fetch → decode → dispatch → advance pc.
