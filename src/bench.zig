const std = @import("std");
const solution = @import("solution");

const runs = 10_000;

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len != 2) {
        std.log.err("usage: bench <input-file>", .{});
        return error.InvalidArguments;
    }

    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, args[1], allocator, .unlimited);
    defer allocator.free(input);

    var buffer: [1024]u8 = undefined;
    var stdout: std.Io.File.Writer = .init(.stdout(), init.io, &buffer);
    try benchPart(init.io, &stdout.interface, 1, solution.part1, allocator, input);
    try benchPart(init.io, &stdout.interface, 2, solution.part2, allocator, input);
    try stdout.interface.flush();
}

fn benchPart(
    io: std.Io,
    writer: *std.Io.Writer,
    part: u8,
    comptime solve: anytype,
    allocator: std.mem.Allocator,
    input: []const u8,
) !void {
    _ = solve(allocator, input) catch |err| return writer.print("Part {d}: {s}\n", .{ part, @errorName(err) });

    const start = std.Io.Timestamp.now(io, .awake);
    for (0..runs) |_| {
        var data = input;
        std.mem.doNotOptimizeAway(&data);
        std.mem.doNotOptimizeAway(try solve(allocator, data));
    }
    const elapsed = start.untilNow(io, .awake);
    try writer.print("Part {d}: {d} ns/run over {d} runs\n", .{ part, @divTrunc(elapsed.nanoseconds, runs), runs });
}
