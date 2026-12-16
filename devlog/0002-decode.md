# Devlog 0002 - decode

Feature 1 continues: decoding the instruction word into fields.

## Built

- `src/decoded_fields.zig`:
  - `Fields` = `packed struct(u32)` with one field per RV32I bit range: `from0to6` (opcode), `from7to11` (rd / imm low), `from12to14` (funct3), `from15to19` (rs1), `from20to24` (rs2 / imm mid), `from25to31` (funct7 / imm high).
  - Field order is reversed on big-endian hosts (`builtin.cpu.arch.endian()`), since packed struct fields fill from MSB on big-endian - this keeps the mapping to bit ranges correct on any host.
  - `decode(word: u32) Fields` = `@bitCast`.

## Verified

- Test vector `0x00500093` (`addi x1, x0, 5`): opcode `0x13`, rd 1, imm[4:0] 5 (in `from20to24`), all others 0.
- `zig test src/decoded_fields.zig` → 1 test OK.

## Decisions

- Positional field names instead of format-specific ones (`rs2OrNon` etc.) - the packed struct is a *layout* view, not a semantic one.
- Consequence: format semantics must live in accessor functions (`iImm`, later `sImm`, `bImm`, `jImm`) - still to be written.
- Backing integer `packed struct(u32)` - the 32-bit size is part of the type, no comptime size check needed.

## Gotchas met

- Bit-range labels must be exact: `from0to7` for a `u7` at offset 0 is wrong - it covers bits 0..6. Inclusive exact ranges are the convention now.
- Same bits, several meanings: for I-type, the `rs2`/`funct7` positions are `imm[4:0]`/`imm[11:5]`.
- Host endianness (packed struct layout) is a different concern from guest endianness (fetch's `.little`).
- `@sizeOf(u32)` beats a literal `4` for `PointerByteWidth`.

## Next

- Execute `addi` (I-immediate extraction + sign extension), then `add` (R-type), then the `step()` loop that ties fetch → decode → execute → advance.
