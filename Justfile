default:
    @just --list

create day:
    #!/bin/sh
    set -eC
    mkdir -p src/days
    cat > {{ quote("src/days/day" + day + ".zig") }} <<'ZIG'
    const std = @import("std");

    pub fn part1(_: std.mem.Allocator, _: []const u8) !u64 {
        return error.NotImplemented;
    }

    pub fn part2(_: std.mem.Allocator, _: []const u8) !u64 {
        return error.NotImplemented;
    }

    test "example" {
        const input = "";
        try std.testing.expectEqual(0, try part1(std.testing.allocator, input));
    }
    ZIG

run day input=("inputs/day" + day + ".txt"):
    zig build -Dday={{ quote(day) }} run -- {{ quote(input) }}

test day:
    zig build -Dday={{ quote(day) }} test

bench day input=("inputs/day" + day + ".txt"):
    zig build -Dday={{ quote(day) }} bench -- {{ quote(input) }}

# Set SESSION in .env to the value of your adventofcode.com session cookie.
get-input day:
    printf 'Cookie: session=%s\n' "$SESSION" | curl -fsS --header @- \
        --output {{ quote("inputs/day" + day + ".txt") }} \
        https://adventofcode.com/2026/day/{{ quote(replace_regex(day, "^0", "")) }}/input
