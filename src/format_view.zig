const std = @import("std");
const expectEqual = std.testing.expectEqual;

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
        switch (format.opcode) {
            .AluRegister => {
                execute_alu_register(format, cpu);
            },
            else => unreachable,
        }
    }
    pub fn execute_alu_register(format: R, cpu: *Cpu) void {
        const Funct3 = codes.getFunct3(.AluRegister);
        const funct3: Funct3 = @bitCast(format.funct3);

        if (funct3 != .AddOrSub) {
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

pub fn from_instrution(comptime f: type, fields: u32) f {
    const result: f = @bitCast(fields);
    return result;
}

pub fn into_instrution(fields: anytype) u32 {
    const result: u32 = @bitCast(fields);
    return result;
}

test "from instrution and into it" {
    const expected: I = .{
        .opcode = .AluImmediate,
        .rd = 1,
        .funct3 = 0,
        .rs1 = 0,
        .imm = 5,
    };
    {
        const format = from_instrution(I, 0x00500093);
        try expectEqual(expected, format);
    }
    {
        const format = into_instrution(expected);
        try expectEqual(0x00500093, format);
    }
}
