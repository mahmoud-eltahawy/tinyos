/// | opcode | instruction | format |
/// |--------|-------------|--------|
/// | `0x37` | `lui` | U |
/// | `0x17` | `auipc` | U |
/// | `0x6F` | `jal` | J |
/// | `0x67` | `jalr` | I |
/// | `0x63` | branches (`beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu`) | B |
/// | `0x03` | loads (`lb`, `lh`, `lw`, `lbu`, `lhu`) | I |
/// | `0x23` | stores (`sb`, `sh`, `sw`) | S |
/// | `0x13` | ALU immediate (`addi`, `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`) |I|
/// | `0x33` | ALU register (`add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and`) |R|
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

pub fn getFunct3(comptime op: OpCode) type {
    return switch (op) {
        .Branches => Funct3Branch,
        .Loads => Funct3Load,
        .Stores => Funct3Store,
        .AluImmediate => Funct3AluImmediate,
        .AluRegister => Funct3AluRegister,
        .System => Funct3System,
        //TODO : idw what to do in this case yet.
        else => unreachable,
    };
}

/// ## funct3 / funct7 `0x33 (AluRegister) OP`
/// |funct3 | variant |
/// |-------|---------|
/// | 000 | `add`|
/// | 001 | `sll` |
/// | 010 | `slt` |
/// | 011 | `sltu` |
/// | 100 | `xor` |
/// | 101 | `srl`|
/// | 110 | `or` |
/// | 111 | `and` |
pub const Funct3AluRegister = enum(u3) {
    /// (funct7  0    ) => `add`
    /// (funct7 `0x20`) => `sub`
    AddOrSub = 0b000,
    Sll = 0b001,
    Slt = 0b010,
    Sltu = 0b011,
    Xor = 0b100,
    /// (f7 = 0) => `srl`
    /// (f7 = `0x20`) => `sra`
    SrlOrSra = 0b101,
    Or = 0b110,
    And = 0b111,
};

/// ## funct3 / funct7 for `0x13 (AluImmediate) OP-IMM`
/// |  000 | `addi` |
/// |  001 | `slli` |
/// |  010 |`slti`  |
/// |  011 | `sltiu`|
/// |  100 | `xori` |
/// |  101 | `srli` |
/// |  110 | `ori`  |
/// |  111 | `andi` |
pub const Funct3AluImmediate = enum(u3) {
    Addi = 0b000,
    /// (funct7 = shift amount)
    Slli = 0b001,
    Slti = 0b010,
    Sltiu = 0b011,
    Xori = 0b100,
    /// (f7 = 0) => `srai`
    /// (f7 = `0x20`) => `srli`
    SrliOrSrai = 0b101,
    Ori = 0b110,
    Andi = 0b111,
};

/// ## funct3 / funct7 for `0x63` (AluImmediate) BRANCH`
/// | 000 | `beq` |
/// | 001 | `bne` |
/// | 100 | `blt` |
/// | 101 | `bge` |
/// | 110 | `bltu`|
/// | 111 | `bgeu`|
pub const Funct3Branch = enum(u3) {
    Beq = 0b000,
    Bne = 0b001,
    Blt = 0b100,
    Bge = 0b101,
    Bltu = 0b110,
    Bgeu = 0b111,
};

/// ## funct3 / funct7 for `0x03` LOAD `
/// | 000 | `lb` |
/// | 001 | `lh` |
/// | 010 | `lw` |
/// | 100 | `lbu`|
/// | 101 | `lhu`|
pub const Funct3Load = enum(u3) {
    Lb = 0b000,
    Lh = 0b001,
    Lw = 0b010,
    Lbu = 0b100,
    Lhu = 0b101,
};

/// ## funct3 / funct7 for `0x23` STORE `
/// | 000 | `sb` |
/// | 001 | `sh` |
/// | 010 | `sw` |
pub const Funct3Store = enum(u3) {
    Sb = 0b000,
    Sh = 0b001,
    Sw = 0b010,
};

/// ## funct3 / funct7 for `0x73` System `
///  (`ecall`, `ebreak`, CSR ops)
pub const Funct3System = enum(u3) { ECall, EBreak, CSROps };
