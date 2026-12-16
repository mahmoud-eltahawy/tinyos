# Devlog 0003 - I-format view

Feature 1 continues: a format-specific view over the decoded instruction word.

## Built

- `src/decoded_fields.zig`: `Fields` simplified to a single `packed struct(u32)` - the endian-dependent branch was removed.
- `src/format_view.zig`: `IFormat` = `packed struct(u32)` with `opcode u7 | rd u5 | funct3 u3 | rs1 u5 | imm u12` - bit-for-bit the same layout as `Fields`, so `fromFields` is a plain `@bitCast` and `imm` becomes one 12-bit field reassembled from `from20to24` + `from25to31`.
- `src/cpu.zig`: `fetch` uses `PointerByteWidth` (`@sizeOf(u32)`) consistently in the slice.

## Verified

- `zig test src/format_view.zig`: `fromFields(decode(0x00500093))` → opcode `0x13`, rd 1, funct3 0, rs1 0, imm 5 - all fields asserted.
- `zig test src/decoded_fields.zig` and `zig test src/cpu.zig` also green (1 test each).

## Decisions

- One `Fields` declaration, no endian branch: evidence (langref docs commit 3746b3d, issue #20647) says a packed struct has the same ABI as its backing integer and field access is bitshifts on it - so `@bitCast` between `u32` and a packed struct is a value reinterpretation, independent of host endianness. Endianness matters only for the byte/address mapping in memory (which is `fetch`'s job, with `readInt(.little)`).
- Format views (`IFormat`, later `SFormat`, `BFormat`, ...) keep `Fields` purely positional.

## Gotchas met

- A field's bit range must be exact: a `u7` at offset 0 covers bits 0..6, not 0..7.
- `rs1` is 5 bits; forgetting `funct3` leaves the total at 31 bits, and 7+5+3+5+12 = 32 is the invariant to check.
- Struct-to-struct `@bitCast` works only when both layouts are total-32-bit with matching order.
- Tests are collected from analyzed files: importing a file alone does not run its tests, referencing its decls does.
- Leftover unused `builtin`/`endian` consts in `decoded_fields.zig` (harmless, should be removed).

## Next

- Execute `addi` using `IFormat.imm` (sign-extend to 32 bits, add to `rs1`, write `rd` unless `rd == 0`, wrapping `+%`), then `add`, then the `step()` loop.
