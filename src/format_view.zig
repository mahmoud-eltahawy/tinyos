const std = @import("std");
const expectEqual = std.testing.expectEqual;

const codes = @import("code.zig");
const Cpu = @import("cpu.zig");

pub const Format = packed struct(u32) {
    opcode: codes.OpCode,
    _: u25,

    pub fn execute(self: Format, cpu: *Cpu) void {
        switch (self.opcode) {
            .AluImmediate, .System, .Loads, .Jalr => {
                const format: I = @bitCast(self);
                if (format.rd == 0) {
                    return;
                }
                format.execute(cpu);
            },
            .AluRegister => {
                const format: R = @bitCast(self);
                if (format.rd == 0) {
                    return;
                }
                format.execute(cpu);
            },
            .Jal => {
                const format: J = @bitCast(self);
                if (format.rd == 0) {
                    return;
                }
                format.execute(cpu);
            },
            .Auipc, .Lui => {
                const format: U = @bitCast(self);
                if (format.rd == 0) {
                    return;
                }
                format.execute(cpu);
            },
            .Stores => {
                const format: S = @bitCast(self);
                format.execute(cpu);
            },
            .Branches => {
                const format: B = @bitCast(self);
                format.execute(cpu);
            },
        }
    }

    pub fn from_instrution(fields: u32) Format {
        const result: Format = @bitCast(fields);
        return result;
    }
};

///  format │ 31..20                │ 19..15 │ 14..12 │ 11..7 │ 6
/// ────────┼───────────────────────┼────────┼────────┼───────┼───
///  I      │ imm[11:0] (31..20)    │ rs1    │ funct3 │ rd    │ o
const I = packed struct(u32) {
    opcode: codes.OpCode,
    rd: u5,
    funct3: u3,
    rs1: u5,
    imm: u12,

    fn execute(format: I, cpu: *Cpu) void {
        const immi12: i12 = @bitCast(format.imm);
        const immi32: i32 = immi12;
        const immu32: u32 = @bitCast(immi32);
        const result = cpu.registers[format.rs1] +% immu32;
        cpu.registers[format.rd] = result;
    }
};

///  format │ 31..25 │ 24..20 │ 19..15 │ 14..12 │ 11..7       │ 6
/// ────────┼────────┼────────┼────────┼────────┼─────────────┼──
///  R      │ funct7 │ rs2    │ rs1    │ funct3 │ rd          │ o
const R = packed struct(u32) {
    opcode: codes.OpCode,
    rd: u5,
    funct3: u3,
    rs1: u5,
    rs2: u5,
    funct7: u7,

    fn execute(format: R, cpu: *Cpu) void {
        switch (format.opcode) {
            .AluRegister => {
                execute_alu_register(format, cpu);
            },
            else => unreachable,
        }
    }
    fn execute_alu_register(format: R, cpu: *Cpu) void {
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

///  format │ 31..12                │ 11..7 │ 6
/// ────────┼───────────────────────┼────────
///  J      │ imm[20|10:1|11|19:12] │ rd    │ o
const J = packed struct(u32) {
    opcode: codes.OpCode,
    rd: u5,
    imm: u20,
    fn execute(_: J, _: *Cpu) void {}
};

/// format │ 31..12      │ 11..7 │ 6
/// ───────┼─────────────┼───────┼──
/// U      │ imm[31:12]  │ rd    │ o
const U = packed struct(u32) {
    opcode: codes.OpCode,
    rd: u5,
    imm: u20,
    fn execute(_: U, _: *Cpu) void {}
};

/// format │ 31..25     │ 24..20 │ 19..15 │ 14..12 │ 11..7       │ 6
/// ───────┼────────────┼────────┼────────┼────────┼─────────────┼──
/// S      │ imm[11:5]  │ rs2    │ rs1    │ funct3 │ imm[4:0]    │ o
const S = packed struct(u32) {
    opcode: codes.OpCode,
    imm1: u5,
    funct3: u3,
    rs1: u5,
    rs2: u5,
    imm2: u7,
    fn execute(_: S, _: *Cpu) void {}
};

/// format │ 31..25       │ 24..20 │ 19..15 │ 14..12 │ 11..7       │ 6
/// ───────┼──────────────┼────────┼────────┼────────┼─────────────┼──
/// B      │ imm[12|10:5] │ rs2    │ rs1    │ funct3 │ imm[4:1|11] │ o
const B = packed struct(u32) {
    opcode: codes.OpCode,
    imm1: u5,
    funct3: u3,
    rs1: u5,
    rs2: u5,
    imm2: u7,
    fn execute(_: B, _: *Cpu) void {}
};

fn into_instrution(fields: anytype) u32 {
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
        const format: Format = .from_instrution(0x00500093);
        const fmt: I = @bitCast(format);
        try expectEqual(expected, fmt);
    }
    {
        const format = into_instrution(expected);
        try expectEqual(0x00500093, format);
    }
}

test "I format execute" {
    const formats = @import("format_view.zig");

    var cpu: Cpu = .{};
    //I data
    std.mem.writeInt(u32, cpu.memory[0..4], 0x00500093, .little);
    std.mem.writeInt(u32, cpu.memory[4..8], 0xFFF00093, .little);

    {
        const fmt = formats.Format.from_instrution(cpu.fetch());
        fmt.execute(&cpu);
        const f: formats.I = @bitCast(fmt);
        try std.testing.expectEqual(5, cpu.registers[f.rd]);
    }

    {
        const format: Format = .from_instrution(cpu.fetch());
        format.execute(&cpu);
        const fmt: formats.I = @bitCast(format);
        try std.testing.expectEqual(0xFFFFFFFF, cpu.registers[fmt.rd]);
    }
}

// test "r format execute" {
//     const formats = @import("format_view.zig");

//     var cpu: Cpu = .{};
//     const format = formats.R{
//         .opcode = .AluRegister,
//         .funct3 = 0,
//         .funct7 = 0,
//         .rd = 5,
//         .rs1 = 6,
//         .rs2 = 7,
//     };

//     std.mem.writeInt(u32, cpu.memory[0..4], @bitCast(format), .little);

//     cpu.registers[format.rs1] = 1;
//     cpu.registers[format.rs1] = 2;

//     {
//         const cpu_format = formats.frominstrution(formats.R, cpu.fetch());

//         try std.testing.expectEqual(format, cpu_format);

//         cpu.execute(format);
//         cpu.registers[format.rs1] = 1;
//         cpu.registers[format.rs2] = 2;
//         std.log.info("{any} \n", .{format});
//         try std.testing.expectEqual(3, cpu.registers[format.rd]);
//     }
// }
