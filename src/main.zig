const std = @import("std");
const solution = @import("solution");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const args = try init.minimal.args.toSlice(allocator);
    if (args.len != 2) {
        std.log.err("usage: aoc <input-file>", .{});
        return error.InvalidArguments;
    }

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], allocator, .unlimited);
    const answers = try solution.solve(allocator, input);

    var buffer: [1024]u8 = undefined;
    var stdout: std.Io.File.Writer = .init(.stdout(), init.io, &buffer);
    try stdout.interface.print("Part 1: {any}\nPart 2: {any}\n", .{ answers.part1, answers.part2 });
    try stdout.interface.flush();
}
