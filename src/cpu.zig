const std = @import("std");

const PointerByteWidth = @sizeOf(u32);

registers: [32]u32 = @splat(0),
pc: u32 = 0,
memory: [1 << 16]u8 = @splat(0),

pub fn execute(cpu: *Cpu, format: anytype) void {
    if (format.rd == 0) {
        return;
    }
    format.execute(cpu);
}

pub const Cpu = @This();

pub fn fetch(self: *Cpu) u32 {
    const result = std.mem.readInt(u32, self.memory[self.pc..][0..PointerByteWidth], .little);
    self.pc += PointerByteWidth;
    return result;
}

test fetch {
    var cpu: Cpu = .{};
    cpu.memory[0] = 0x78;
    cpu.memory[1] = 0x56;
    cpu.memory[2] = 0x34;
    cpu.memory[3] = 0x12;
    const instruction = cpu.fetch();
    try std.testing.expectEqual(0x12345678, instruction);
}

test execute {
    const fields = @import("decoded_fields.zig");
    const formats = @import("format_view.zig");

    var cpu: Cpu = .{};
    cpu.memory[0] = 0x93;
    cpu.memory[1] = 0x00;
    cpu.memory[2] = 0x50;
    cpu.memory[3] = 0x00;
    cpu.memory[4] = 0x93;
    cpu.memory[5] = 0x00;
    cpu.memory[6] = 0xF0;
    cpu.memory[7] = 0xFF;

    cpu.execute(formats.fromFields(formats.I, fields.decode(cpu.fetch())));
    try std.testing.expectEqual(5, cpu.registers[1]);

    cpu.execute(formats.fromFields(formats.I, fields.decode(cpu.fetch())));
    try std.testing.expectEqual(0xFFFFFFFF, cpu.registers[1]);
}
