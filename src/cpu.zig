const std = @import("std");

const PointerByteWidth = @sizeOf(u32);

registers: [32]u32 = @splat(0),
pc: u32 = 0,
memory: [1 << 16]u8 = @splat(0),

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
    const ptr = cpu.fetch();
    try std.testing.expectEqual(0x12345678, ptr);
}
