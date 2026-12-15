# Devlog 0001 - fetch

Project: RISC-V emulator in Zig. Feature 1: CPU skeleton.

## Built

- `src/cpu.zig`: `Cpu` as a file-struct (`pub const Cpu = @This()`), with `registers: [32]u32`, `pc: u32`, `memory: [1 << 16]u8` (all zero-initialized).
- `fetch`: reads the 4 bytes at `pc` with `std.mem.readInt(u32, self.memory[self.pc..][0..4], .little)`, advances `pc` by `PointerByteWidth` (`@sizeOf(u32)`), returns the instruction word.

## Verified

- Test passes: memory `0x78 0x56 0x34 0x12` at address 0 → fetched `0x12345678` (little-endian, lesson 0001).
- `zig test src/cpu.zig` → 1 test OK.

## Decisions

- Memory is a fixed 64 KiB array for now - no allocator friction in the first slice.
- `pc += 4` happens inside `fetch` - flagged for revisit when branches arrive (a taken branch must override it).

## Gotchas met

- `readInt` needs `*const [4]u8`; two-step slicing `mem[pc..][0..4]` produces it (a runtime slice alone does not coerce).
- `@bitCast` on the byte array was tried, but it uses the **host's** endianness - the guest is little-endian by spec. `readInt(..., .little)` is host-independent, so we went back to it.
- Zig analyzes lazily: `zig build test` does not collect tests from `cpu.zig` even when imported from `root.zig`; run `zig test src/cpu.zig` until the build is wired differently.
- In 0.17.1, fields at file scope are legal - a file really is a struct.

## Next

- Decode fields (shifts and masks), execute `addi` and `add`, `step()`, then a hand-assembled program test.
