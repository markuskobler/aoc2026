const std = @import("std");

/// Inputs are 3-digit values, so every value is 0...999
const Counts = [1000]u32;

pub fn part1(_: std.mem.Allocator, input: []const u8) !u64 {
    var counts = std.mem.zeroes(Counts);
    var lines = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (lines.next()) |line| {
        const value = try std.fmt.parseInt(u16, line, 10);
        if (value >= counts.len) return error.InvalidValue;
        counts[value] += 1;
    }

    const top = topN(3, &counts);
    var product: u64 = 1;
    for (top) |value| product *= value;
    return product;
}

pub fn part2(_: std.mem.Allocator, _: []const u8) !u64 {
    return error.NotImplemented;
}

fn topN(comptime n: usize, counts: *const Counts) [n]u16 {
    comptime std.debug.assert(n > 0);
    var best: [n]u16 = undefined;
    var best_counts: [n]u32 = @splat(0);

    for (counts, 0..) |count, value| {
        var slot: usize = 0;
        while (slot < n and count <= best_counts[slot]) slot += 1;
        if (slot == n) continue;

        var j: usize = n - 1;
        while (j > slot) : (j -= 1) {
            best[j] = best[j - 1];
            best_counts[j] = best_counts[j - 1];
        }
        best[slot] = @intCast(value);
        best_counts[slot] = count;
    }

    std.debug.assert(best_counts[n - 1] > 0);
    return best;
}

test "example" {
    const input = "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n";
    try std.testing.expectEqual(186276, try part1(std.testing.allocator, input));
}
