# Glossary

Every term and abbreviation met so far, with its meaning and pronunciation. New terms are appended as they appear.

| Term | What it means | Say it |
|------|---------------|--------|
| ABI | Application Binary Interface - the calling/register conventions programs agree on | A-B-I |
| ABI register names | `ra` return address, `sp` stack pointer, `a0-a7` arguments/return, `t0-t6` temporaries, `s0-s11` saved, `gp` global pointer, `tp` thread pointer (see lesson 0008) | "R-A", "S-P", "T-zero", ... |
| ALU | Arithmetic Logic Unit - the part of the CPU that computes | A-L-U |
| auipc | add upper immediate to pc | A-U-I-P-C |
| backing integer | the integer a `packed struct` is built on | "backing integer" |
| beq | branch if equal | B-E-Q ("beak") |
| big-endian | most significant byte at the lowest address | "big end-ee-an" |
| bit | one binary digit, 0 or 1 | "bit" |
| bitcast (`@bitCast`) | reinterpret a value's bits as another type of the same size | "bit-cast" |
| branch | conditional jump in the instruction stream | "branch" |
| byte | 8 bits | "bite" |
| CPU | Central Processing Unit | C-P-U |
| CSR | Control and Status Register - CPU configuration/status registers | C-S-R |
| decode | second phase: split the instruction into fields | "dee-code" |
| devlog | the numbered progress notes in `devlog/` | "dev-log" |
| ebreak | environment break (debug trap) | E-break |
| ecall | environment call (request to the OS) | E-call |
| emulator | a program that imitates a machine | "em-you-lay-tor" |
| endianness | byte order of a value in memory | "end-ee-an-ness" |
| execute | third phase: the ALU does the operation | "ex-e-cute" |
| fetch | first phase: read the instruction at pc | "fetch" |
| funct3 / funct7 | function fields that refine the opcode | "funct three" / "funct seven" |
| guest | the emulated machine | "guest" |
| halfword | 16 bits | "half-word" |
| hex | hexadecimal, base 16 | "heks" |
| host | the real machine running the emulator | "host" |
| I-type | instruction format with a 12-bit immediate | "I-type" |
| imm | immediate: a constant stored inside the instruction | "imm" (short for "im-MEE-dee-it") |
| interrupt | a trap initiated by hardware (e.g. the timer) | "in-ter-rupt" |
| ISA | Instruction Set Architecture - the contract between software and CPU | eye-ess-ay |
| jal / jalr | jump and link / jump and link register | "jal" (rhymes with pal) / "jal-R" |
| J-type | jump format with a 20-bit immediate | "J-type" |
| little-endian | least significant byte at the lowest address (RISC-V) | "little end-ee-an" |
| LSB / MSB | least / most significant bit (or byte) | L-S-B / M-S-B |
| lui | load upper immediate | L-U-I (letters) or "LOO-ee" |
| lw / sw | load word / store word | "L-W" / "S-W" |
| MMIO | memory-mapped I/O - devices reachable through addresses | M-M-I-O |
| nop | no operation | "nop" |
| offset | displacement added to a base address | "off-set" |
| opcode | operation code - the field identifying the instruction | "op-code" |
| packed struct | a struct with no padding, laid out as its backing integer | "packed struct" |
| pc | program counter - address of the next instruction | P-C |
| pseudoinstruction | an instruction the assembler fakes from real ones (`mv`, `li`, `nop`) | "soo-doe in-struction" |
| QEMU | a widely used machine emulator | KAY-moo |
| R-type | register-register instruction format | "R-type" |
| rd | destination register field | R-D |
| register file | the CPU's 32 named 32-bit registers | "register file" |
| RISC-V | the open instruction set architecture | "risk-five" |
| rs1 / rs2 | source register fields | R-S-one / R-S-two |
| RV32I | RISC-V, 32-bit, base Integer instruction set | R-V thirty-two eye |
| S-type | store format | "S-type" |
| sign extension | widening a signed number by copying its top bit | "sign extension" |
| step() | one full cycle of the emulator: fetch, decode, execute, advance | "step" |
| trap | transfer of control caused by an exception or interrupt | "trap" |
| two's complement | the standard binary encoding of signed numbers | "two's complement" |
| U-type | upper-immediate format (`lui`, `auipc`) | "U-type" |
| UART | Universal Asynchronous Receiver-Transmitter - the serial port device | YOU-art |
| word | 32 bits in RISC-V (16 in x86 - beware) | "word" |
| x0-x31 | the integer registers (x0 is hardwired zero) | "ex-zero" ... "ex-thirty-one" |
| Zig | the language we write this in | "zig" |
