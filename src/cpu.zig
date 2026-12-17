const std = @import("std");
const format = @import("format_view.zig");
const codes = @import("code.zig");

pub const Cpu = @This();

registers: [32]u32 = @splat(0),
pc: u32 = 0,
memory: [1 << 16]u8 = @splat(0),

pub fn fetch(self: *Cpu) u32 {
    return std.mem.readInt(u32, self.memory[self.pc..][0..@sizeOf(u32)], .little);
}

pub fn step(self: *Cpu) void {
    const instruction = self.fetch();
    const fmt = format.Format.from_instruction(instruction);
    const delta = fmt.execute(self);
    self.pc +%= @bitCast(delta);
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

test step {
    var cpu: Cpu = .{};
    const addi: codes.Funct3AluImmediate = .Addi;
    const fmt1: format.I = .{
        .opcode = .AluImmediate,
        .funct3 = @bitCast(addi),
        .rd = 0x1,
        .rs1 = 0x0,
        .imm = 5,
    };
    const fmt2: format.I = .{
        .opcode = .AluImmediate,
        .funct3 = @bitCast(addi),
        .rd = 0x2,
        .rs1 = 0x1,
        .imm = 1,
    };
    std.mem.writeInt(u32, cpu.memory[0..4], @bitCast(fmt1), .little);
    std.mem.writeInt(u32, cpu.memory[4..8], @bitCast(fmt2), .little);
    cpu.step();
    cpu.step();

    try std.testing.expectEqual(5, cpu.registers[fmt1.rd]);
    try std.testing.expectEqual(6, cpu.registers[fmt2.rd]);
    try std.testing.expectEqual(8, cpu.pc);
}
