# Lesson 0007 - Memory Access: Loads and Stores

**Concept:** the only two instruction families that touch memory, and the one address formula they share.

## The address formula

```
address = value of rs1 + sign-extended immediate offset
```

`8(x6)` means "the address in x6, plus 8". The register is the **base**, the immediate is the **offset** - not wrapping, just displacement.

## Loads (I-type)

`lw rd, off(rs1)` - read 4 bytes at the address and write them into `rd`.

Width variants: `lb`/`lbu` (1 byte), `lh`/`lhu` (2 bytes). `lb` **sign-extends** the byte into 32 bits; `lbu` zero-extends. `lw` needs no extension.

A load **copies memory → register**: after `lw x5, 0(x6)`, `x5` changed; memory did not.

## Stores (S-type)

`sw rs2, off(rs1)` - write `rs2`'s 4 bytes into memory at the address.

No `rd` field: a store **consumes** a register value, it does not produce one. After `sw x7, 8(x6)`, memory at `x6 + 8` changed; neither register changed.

## Details

- Bytes are assembled/disassembled **little-endian** (lesson 0001).
- **Alignment:** a 4-byte access should start at a multiple of 4. Misaligned accesses can trap - hardware doesn't like splitting a word across boundaries.
- Loads and stores never change the pc beyond `+4`.

## Check passed

- `0x200 + 4 = 0x204` for `lw x5, 4(x6)`.
- Correctly distinguished: store writes memory, registers unchanged; load writes `rd`, memory unchanged.
- `lb` vs `lbu` = sign-extend vs zero-extend.
- Explained alignment: hardware prefers not to split words, may trap otherwise.
