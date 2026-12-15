const std = @import("std");
const Io = std.Io;

const learn_cool_stuff = @import("learn_cool_stuff");

pub fn main(_: std.process.Init) !void {
    std.debug.print("hello {}\n", .{"tinyos"});
}
