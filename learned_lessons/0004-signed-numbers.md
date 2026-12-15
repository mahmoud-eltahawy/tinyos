# Lesson 0004 - Signed Numbers (Two's Complement)

**Concept:** how negative numbers are stored in binary, and the rules around them.

## Why

Bits are just bits - all positive weights give only 0..2ⁿ-1. To represent negatives, the standard trick is: **`-x` is stored as `2ⁿ - x`** (n = width). For 8 bits, `-5` = 256 - 5 = 251 = `11111011`.

## The algorithm

- **Negate:** flip all bits, add 1. (`5` = `00000101` → flip `11111010` → `+1` = `11111011` = `-5`)
- **Same bits, two readings:** unsigned (all weights positive) or signed (the **top bit weighs `-2ⁿ⁻¹`**).
- **Range** of signed n bits: `-2ⁿ⁻¹` to `2ⁿ⁻¹ - 1` (8 bits: -128..127).
- **Widen** (sign extension): copy the top bit into the new high bits. `-5` from 8 to 16 bits: `11111011` → `1111111111111011`. Padding with zeros instead would give +251.
- **Addition** is modulo 2ⁿ: the carry out of the top bit is **discarded**. That's why `-5 + 5` = `251 + 5` = 256 → `0`.

## Why it wins

Subtraction becomes addition, so the CPU needs one adder and no special sign logic. Almost every CPU uses it.

## Worked bits

- `-5` in 8 bits: `11111011`
- `0x80` in 8 bits: `10000000` = **-128** signed (128 unsigned)
- `-1` in 8 bits: `11111111`
- `0xFFF` in 12 bits: unsigned 4095, **signed -1** (4095 - 4096)
- Sign-extend 12-bit `0xFFF` → `0xFFFFFFFF` = -1

## Check passed

The student can state the five rules above: two readings, negation, range, sign extension, modular addition. Mental arithmetic is not the goal - the emulator will compute the values in code.
