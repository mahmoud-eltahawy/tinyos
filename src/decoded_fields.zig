const expectEqual = @import("std").testing.expectEqual;
const builtin = @import("builtin");
const endian = builtin.cpu.arch.endian();

fn FieldType() type {
    if (endian == .little) {
        return packed struct(u32) {
            from0to6: u7,
            from7to11: u5,
            from12to14: u3,
            from15to19: u5,
            from20to24: u5,
            from25to31: u7,
        };
    } else {
        return packed struct(u32) {
            from25to31: u7,
            from20to24: u5,
            from15to19: u5,
            from12to14: u3,
            from7to11: u5,
            from0to6: u7,
        };
    }
}

pub const Fields = FieldType();

pub fn decode(word: u32) Fields {
    return @bitCast(word);
}

test decode {
    const fields = decode(0x00500093);
    try expectEqual(0x13, fields.from0to6);
    try expectEqual(1, fields.from7to11);
    try expectEqual(0, fields.from25to31);
    try expectEqual(5, fields.from20to24);
    try expectEqual(0, fields.from15to19);
    try expectEqual(0, fields.from12to14);
}
