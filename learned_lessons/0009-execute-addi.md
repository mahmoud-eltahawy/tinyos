# Lesson 0009 - Executing addi

**Concept:** running one real instruction: reconstruct the I-immediate, sign-extend it, add, write safely.

## The I-immediate

I-type immediate = `imm[11:0]` at bits **31:20** - the top 12 bits, not the low ones:

```
imm12 = (from25to31 << 5) | from20to24
```

(`from25to31` = imm[11:5], `from20to24` = imm[4:0].) For `0x00500093`: `(0 << 5) | 5` = 5.

## Sign extension (12 → 32 bits)

Copy bit 11 into all new high bits:

- `0xFFF` (top bit 1) → `0xFFFFFFFF` = -1
- `0x7FF` (top bit 0) → `0x000007FF` = 2047

That's why `addi x5, x6, -1` is encoded with `imm = 0xFFF` - the 12-bit field can't hold `0xFFFFFFFF`, so the sign extension restores it at use time.

Zig-idiomatic: `@bitCast` the `u12` to `i12`, then widen to `i32` - widening a signed integer sign-extends automatically.

## Executing

```
rd  = from7to11
rs1 = registers[from15to19]
registers[rd] = rs1 +% signExtend(imm12)
```

Two rules:

- **`+%` (wrapping add), not `+`**: Zig's `+` panics on overflow in safe builds; RV32 defines overflow as wrapping modulo 2³². `+%` states the ISA's semantics.
- **`x0` is hardwired zero**: reads always return 0, writes are discarded. Simplest: write only when `rd != 0`. Without the guard, `addi x0, x1, 1` corrupts the zero register.

## Check passed

- Reconstructed the immediate (5) from the two field pieces.
- Sign extension: `0xFFF` → -1, `0x7FF` → 2047.
- Explained why wrapping arithmetic matches the CPU (`+%`).
- Stated the `x0` rule: always read 0, ignore writes.
