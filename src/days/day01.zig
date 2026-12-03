const std = @import("std");

pub fn solve(_: std.mem.Allocator, _: []const u8) !struct { part1: u64, part2: u64 } {
    return error.NotImplemented;
}

test "example" {
    const input = "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n";
    const answers = try solve(std.testing.allocator, input);
    try std.testing.expectEqual(186276, answers.part1);
}
