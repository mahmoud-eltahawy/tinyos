/// | opcode | instruction | format |
/// |--------|-------------|--------|
/// | `0x37` | `lui` | U |
/// | `0x17` | `auipc` | U |
/// | `0x6F` | `jal` | J |
/// | `0x67` | `jalr` | I |
/// | `0x63` | branches (`beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu`) | B |
/// | `0x03` | loads (`lb`, `lh`, `lw`, `lbu`, `lhu`) | I |
/// | `0x23` | stores (`sb`, `sh`, `sw`) | S |
/// | `0x13` | ALU immediate (`addi`, `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`) | I |
/// | `0x33` | ALU register (`add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and`) | R |
/// | `0x73` | system (`ecall`, `ebreak`, CSR ops) | I |
pub const OpCode = enum(u7) {
    Lui = 0x37,
    Auipc = 0x17,
    Jal = 0x6F,
    Jalr = 0x67,
    Branches = 0x63,
    Loads = 0x03,
    Stores = 0x23,
    AluImmediate = 0x13,
    AluRegister = 0x33,
    System = 0x73,
};
