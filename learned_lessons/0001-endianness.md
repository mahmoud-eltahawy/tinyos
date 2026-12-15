# Lesson 0001 - Endianness

**Concept:** when a multi-byte value is stored in byte-addressed memory, the bytes need an order. Endianness is that order.

## The idea

Memory is a flat array of bytes. A 32-bit value occupies 4 consecutive bytes, so someone must decide which byte goes at the lowest address:

- **Big-endian:** the most significant byte first (lowest address). Memory reads like we write the number.
- **Little-endian:** the least significant byte first.

RISC-V (like x86) is little-endian. Network protocols traditionally use big-endian ("network byte order").

## Worked example

`0x12345678` stored at `0x1000`:

| address | big-endian | little-endian |
|---------|-----------|---------------|
| 0x1000  | 0x12 (MSB) | 0x78 (LSB)   |
| 0x1001  | 0x34       | 0x56         |
| 0x1002  | 0x56       | 0x34         |
| 0x1003  | 0x78 (LSB) | 0x12 (MSB)   |

## Loading

A 32-bit load reads 4 bytes starting at an address and reassembles them **by weight**: on a little-endian machine, the byte at the lowest address is the least significant.

## Address vs value

The address is only the location - like a house number. Moving the same four bytes to another address does not change their value. Endianness is about the order *within* the group of bytes, not where the group lives.

(The address can matter for **alignment** - a 4-byte load at an address not divisible by 4 may fault on some machines. Separate concept, saved for later.)

## Check passed

- `0x0A0B0C0D`: big-endian `0A 0B 0C 0D`, little-endian `0D 0C 0B 0A`.
- Memory `11 22 33 44`: little-endian reads `0x44332211`, big-endian reads `0x11223344`.
- Little-endian bytes `05 00 00 00` = `5` - the `05` is the least significant byte.

## Why it matters for the project

Every instruction fetch is a 32-bit load from memory. Every store writes 4 bytes. The OS image is a file of bytes loaded into memory. Get the order wrong and the CPU decodes garbage.
