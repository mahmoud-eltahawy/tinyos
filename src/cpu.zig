const std = @import("std");

pub const Cpu = @This();

registers: [32]u32 = @splat(0),
pc: u32 = 0,
memory: [1 << 16]u8 = @splat(0),

pub fn fetch(self: *Cpu) u32 {
    const SIZE = @sizeOf(u32);
    const result = std.mem.readInt(u32, self.memory[self.pc..][0..SIZE], .little);
    self.pc += SIZE;
    return result;
}

pub fn execute(cpu: *Cpu, format: anytype) void {
    if (format.rd == 0) {
        //FIX : not all instructions have to do this
        return;
    }
    format.execute(cpu);
}

test fetch {
    var cpu: Cpu = .{};
    std.mem.writeInt(u32, cpu.memory[0..4], 0x12345678, .little);
    const instruction = cpu.fetch();
    try std.testing.expectEqual(0x12345678, instruction);
}

test "I format execute" {
    const formats = @import("format_view.zig");

    var cpu: Cpu = .{};
    //I data
    std.mem.writeInt(u32, cpu.memory[0..4], 0x00500093, .little);
    std.mem.writeInt(u32, cpu.memory[4..8], 0xFFF00093, .little);

    {
        const format = formats.from_instrution(formats.I, cpu.fetch());
        cpu.execute(format);
        try std.testing.expectEqual(5, cpu.registers[format.rd]);
    }

    {
        const format = formats.from_instrution(formats.I, cpu.fetch());
        cpu.execute(format);
        try std.testing.expectEqual(0xFFFFFFFF, cpu.registers[format.rd]);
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
