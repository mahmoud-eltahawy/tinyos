const std = @import("std");
const format = @import("format_view.zig");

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

pub fn update_rd_register(self: *Cpu, rd: u5, value: u32) void {
    if (rd != 0) {
        self.registers[rd] = value;
    }
}

test fetch {
    var cpu: Cpu = .{};
    std.mem.writeInt(u32, cpu.memory[0..4], 0x12345678, .little);
    const instruction = cpu.fetch();
    try std.testing.expectEqual(0x12345678, instruction);
}
