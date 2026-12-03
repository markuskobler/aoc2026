const std = @import("std");

/// Inputs are 3-digit values, so every value is 0...999
const Counts = [1000]u32;

pub fn part1(_: std.mem.Allocator, input: []const u8) !u64 {
    return product(&pickIds(.most, 3, try countIds(input)));
}

pub fn part2(_: std.mem.Allocator, input: []const u8) !u64 {
    return product(&pickIds(.least, 3, try countIds(input)));
}

fn countIds(input: []const u8) !Counts {
    if (isFixedWidth(input)) return countFixedWidth(input);
    return countAnyWidth(input);
}

fn isFixedWidth(input: []const u8) bool {
    if (input.len % 4 != 0) return false;
    for (0..input.len / 4) |r| {
        const record = input[r * 4 ..][0..4];
        if (!std.ascii.isDigit(record[0]) or
            !std.ascii.isDigit(record[1]) or
            !std.ascii.isDigit(record[2]) or
            record[3] != '\n') return false;
    }
    return true;
}

fn countFixedWidth(input: []const u8) Counts {
    var counts = std.mem.zeroes(Counts);
    for (0..input.len / 4) |r| {
        const record = input[r * 4 ..][0..4];
        const hundreds: u16 = record[0] - '0';
        const tens: u16 = record[1] - '0';
        const ones: u16 = record[2] - '0';
        counts[hundreds * 100 + tens * 10 + ones] += 1;
    }
    return counts;
}

fn countAnyWidth(input: []const u8) !Counts {
    var counts = std.mem.zeroes(Counts);
    var lines = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (lines.next()) |line| {
        const value = try std.fmt.parseInt(u16, line, 10);
        if (value >= counts.len) return error.InvalidValue;
        counts[value] += 1;
    }
    return counts;
}

const Order = enum { most, least };

fn pickIds(order: Order, comptime n: usize, counts: Counts) [n]u16 {
    var ids: [n]u16 = undefined;
    var len: usize = 0;
    for (counts, 0..) |count, id| {
        if (count == 0) continue;
        var slot = len;
        while (slot > 0 and ranksAhead(order, count, counts[ids[slot - 1]])) slot -= 1;
        if (slot == n) continue;

        if (len < n) len += 1;
        std.mem.copyBackwards(u16, ids[slot + 1 .. len], ids[slot .. len - 1]);
        ids[slot] = @intCast(id);
    }
    std.debug.assert(len == n);
    return ids;
}

fn ranksAhead(order: Order, count: u32, other: u32) bool {
    return switch (order) {
        .most => count > other,
        .least => count < other,
    };
}

fn product(ids: []const u16) u64 {
    var result: u64 = 1;
    for (ids) |id| result *= id;
    return result;
}

test "example" {
    const input = "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n";
    try std.testing.expectEqual(186276, try part1(std.testing.allocator, input));
    try std.testing.expectEqual(193050, try part2(std.testing.allocator, input));
}
