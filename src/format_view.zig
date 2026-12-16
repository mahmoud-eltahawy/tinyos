const expectEqual = @import("std").testing.expectEqual;
const codes = @import("code.zig");

const Cpu = @import("cpu.zig");

pub const I = packed struct(u32) {
    opcode: codes.OpCode,
    rd: u5,
    funct3: u3,
    rs1: u5,
    imm: u12,

    pub fn execute(format: I, cpu: *Cpu) void {
        const immi12: i12 = @bitCast(format.imm);
        const immi32: i32 = immi12;
        const immu32: u32 = @bitCast(immi32);
        const result = cpu.registers[format.rs1] +% immu32;
        cpu.registers[format.rd] = result;
    }
};

pub const R = packed struct(u32) {
    opcode: codes.OpCode,
    rd: u5,
    funct3: u3,
    rs1: u5,
    rs2: u5,
    funct7: u7,

    pub fn execute(format: R, cpu: *Cpu) void {
        if (format.opcode != .AluRegister) {
            // now we handle add opcode only
            unreachable;
        }
        if (format.funct3 != 0) {
            // now we handle add opcode only
            unreachable;
        }
        const rsv1 = cpu.registers[format.rs1];
        const rsv2 = cpu.registers[format.rs2];
        switch (format.funct7) {
            0 => {
                //add
                cpu.registers[format.rd] = rsv1 +% rsv2;
            },
            0x20 => {
                //sub
                cpu.registers[format.rd] = rsv1 -% rsv2;
            },
            else => unreachable,
        }
    }
};

pub fn frominstrution(comptime f: type, fields: u32) f {
    const result: f = @bitCast(fields);
    return result;
}

test frominstrution {
    const format = frominstrution(I, 0x00500093);
    try expectEqual(codes.OpCode.AluImmediate, format.opcode);
    try expectEqual(1, format.rd);
    try expectEqual(0, format.funct3);
    try expectEqual(0, format.rs1);
    try expectEqual(5, format.imm);
}
