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

    var buffer: [1024]u8 = undefined;
    var stdout: std.Io.File.Writer = .init(.stdout(), init.io, &buffer);
    try printPart(&stdout.interface, 1, solution.part1(allocator, input));
    try printPart(&stdout.interface, 2, solution.part2(allocator, input));
    try stdout.interface.flush();
}

fn printPart(writer: *std.Io.Writer, part: u8, answer: anyerror!u64) !void {
    const value = answer catch |err| return writer.print("Part {d}: {s}\n", .{ part, @errorName(err) });
    try writer.print("Part {d}: {d}\n", .{ part, value });
}
