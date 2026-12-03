const std = @import("std");

pub fn part1(_: std.mem.Allocator, input: []const u8) !u64 {
    return product(&pickIds(.most, 3, &try countIds(input)));
}

pub fn part2(_: std.mem.Allocator, input: []const u8) !u64 {
    return product(&pickIds(.least, 3, &try countIds(input)));
}

/// Inputs are 3-digit IDs, so every ID is 0...999
const Counts = [1000]u32;

const Order = enum { most, least };

const line_len = 4;
const lines_per_block = 8;
const block_len = lines_per_block * line_len;
const Block = @Vector(block_len, u8);
const BlockIds = @Vector(lines_per_block, u16);

// A block of "000\n" lines. The last, partial block is copied over this so it
// can be parsed like a full one; the padding lines are parsed but not counted.
const padding: [block_len]u8 = blk: {
    var bytes: [block_len]u8 = undefined;
    for (&bytes, 0..) |*byte, b| byte.* = if (b % line_len == line_len - 1) '\n' else '0';
    break :blk bytes;
};
const newline_lanes = @as(Block, padding) == @as(Block, @splat('\n'));

// pickIds compares this many counts at once.
const group_len = 8;
const Group = @Vector(group_len, u32);

// Parses 8 lines at a time with SIMD. The histogram update stays scalar:
// 8 scattered increments per block are cheap next to the parsing.
fn countIds(input: []const u8) !Counts {
    // Every line is exactly 4 bytes, so a partial line would otherwise merge
    // with the padding (e.g. "12" + "0\n" would parse as 120).
    if (input.len % line_len != 0) return error.InvalidInput;
    var counts = std.mem.zeroes(Counts);
    var i: usize = 0;
    while (i + block_len <= input.len) : (i += block_len) {
        const ids: [lines_per_block]u16 = try parseBlock(input[i..][0..block_len].*);
        for (ids) |id| counts[id] += 1;
    }

    const tail_len = input.len - i;
    var tail = padding;
    @memcpy(tail[0..tail_len], input[i..]);
    const tail_ids: [lines_per_block]u16 = try parseBlock(tail);
    for (tail_ids[0 .. tail_len / line_len]) |id| counts[id] += 1;
    return counts;
}

// Parses one block of 8 "ddd\n" lines into 8 IDs at once:
//
//   bytes     "123\n456\n789\n..."              32 x u8
//   digits    [1,2,3,_, 4,5,6,_, 7,8,9,_, ...]  each byte minus '0'
//   shuffle   hundreds = [1,4,7,...]            8 x u16, byte 0 of each line
//             tens     = [2,5,8,...]            byte 1 of each line
//             ones     = [3,6,9,...]            byte 2 of each line
//   ids       hundreds * 100 + tens * 10 + ones
//
// The whole block is validated first: digit bytes must be 0-9 after the
// subtraction (anything below '0' wraps to a large value) and every 4th byte
// must be '\n'.
fn parseBlock(bytes: Block) !BlockIds {
    const digits = bytes -% @as(Block, @splat('0'));
    const is_newline = bytes == @as(Block, @splat('\n'));
    const is_digit = digits < @as(Block, @splat(10));

    if (!@reduce(.And, @select(bool, newline_lanes, is_newline, is_digit))) return error.InvalidInput;

    const h: BlockIds = @intCast(@shuffle(u8, digits, undefined, digitMask(0)));
    const t: BlockIds = @intCast(@shuffle(u8, digits, undefined, digitMask(1)));
    const o: BlockIds = @intCast(@shuffle(u8, digits, undefined, digitMask(2)));
    return h * @as(BlockIds, @splat(100)) + t * @as(BlockIds, @splat(10)) + o;
}

// Shuffle mask that picks byte `offset` (0, 1 or 2) of each line in a block.
fn digitMask(offset: i32) @Vector(lines_per_block, i32) {
    var mask: [lines_per_block]i32 = undefined;
    for (&mask, 0..) |*lane, line| lane.* = @as(i32, @intCast(line)) * line_len + offset;
    return mask;
}

// Keeps the n best IDs in rank order with an insertion sort. `cutoff` is the
// count of the n-th best ID so far; once n IDs are held, a whole group of
// counts is checked against it with SIMD and skipped unless one could rank.
// IDs are visited in ascending order and comparisons are strict, so ties go to
// the lower ID.
fn pickIds(order: Order, comptime n: usize, counts: *const Counts) [n]u16 {
    comptime std.debug.assert(counts.len % group_len == 0);
    var ids: [n]u16 = undefined;
    var len: usize = 0;
    var cutoff: u32 = 0;
    var base: usize = 0;
    while (base < counts.len) : (base += group_len) {
        if (len == n and !anyOutranks(order, counts[base..][0..group_len].*, cutoff)) continue;
        for (base..base + group_len) |id| {
            const count = counts[id];
            if (count == 0) continue;
            if (len == n and !outranks(order, count, cutoff)) continue;

            var slot = len;
            while (slot > 0 and outranks(order, count, counts[ids[slot - 1]])) slot -= 1;
            if (len < n) len += 1;
            std.mem.copyBackwards(u16, ids[slot + 1 .. len], ids[slot .. len - 1]);
            ids[slot] = @intCast(id);
            cutoff = counts[ids[len - 1]];
        }
    }
    std.debug.assert(len == n);
    return ids;
}

fn anyOutranks(order: Order, group: Group, cutoff: u32) bool {
    const ahead = switch (order) {
        .most => group > @as(Group, @splat(cutoff)),
        .least => group < @as(Group, @splat(cutoff)),
    };
    // A count of 0 means the ID is not in the input, so it can never be picked.
    const present = group != @as(Group, @splat(0));
    return @reduce(.Or, @select(bool, present, ahead, @as(@Vector(group_len, bool), @splat(false))));
}

fn outranks(order: Order, count: u32, other: u32) bool {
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
    const input = "057\n057\n055\n057\n076\n078\n057\n045\n043\n078\n043\n076\n043\n078\n057\n045\n057\n076\n043\n043\n076\n";
    try std.testing.expectEqual(186276, try part1(std.testing.allocator, input));
    try std.testing.expectEqual(193050, try part2(std.testing.allocator, input));
}

test "counts every line for each tail length" {
    var buf: [5 * lines_per_block * line_len]u8 = undefined;
    for (0..5 * lines_per_block + 1) |n| {
        var expected = std.mem.zeroes(Counts);
        for (0..n) |line| {
            const id = (line * 137 + 100) % 1000;
            _ = try std.fmt.bufPrint(buf[line * line_len ..][0..line_len], "{d:0>3}\n", .{id});
            expected[id] = 1;
        }
        try std.testing.expectEqual(expected, try countIds(buf[0 .. n * line_len]));
    }
}

test "rejects input that is not 3-digit lines" {
    const inputs = [_][]const u8{
        "57\n57\n",
        "057\r\n",
        "057",
        "057\n05a\n",
        "123\n123\n123\n123\n123\n123\n123\n12a\n",
        "123\n123\n123\n123\n123\n123\n123\n123\n123 ",
        "123 123 123 123 123 123 123 123 ",
    };
    for (inputs) |input| try std.testing.expectError(error.InvalidInput, countIds(input));
}

test "picks by count and breaks ties toward the lower ID" {
    var counts = std.mem.zeroes(Counts);
    counts[5] = 2;
    counts[13] = 1;
    counts[14] = 1;
    counts[400] = 3;
    counts[900] = 2;
    try std.testing.expectEqual([3]u16{ 400, 5, 900 }, pickIds(.most, 3, &counts));
    try std.testing.expectEqual([3]u16{ 13, 14, 5 }, pickIds(.least, 3, &counts));
}
