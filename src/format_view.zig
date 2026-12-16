const expectEqual = @import("std").testing.expectEqual;
const decoded = @import("decoded_fields.zig");
const Fields = decoded.Fields;

/// | I | imm[11:0] (31..20) | | rs1 | funct3 | rd | opcode |
const IFormat = packed struct(u32) {
    opcode: u7,
    rd: u5,
    funct3: u3,
    rs1: u5,
    imm: u12,
};

fn fromFields(fields: Fields) IFormat {
    return @bitCast(fields);
}

test fromFields {
    const fields = decoded.decode(0x00500093);
    const format = fromFields(fields);
    try expectEqual(0x13, format.opcode);
    try expectEqual(1, format.rd);
    try expectEqual(0, format.funct3);
    try expectEqual(0, format.rs1);
    try expectEqual(5, format.imm);
}
