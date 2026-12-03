default:
    @just --list

create day:
    #!/bin/sh
    set -eC
    mkdir -p src/days
    cat > {{ quote("src/days/day" + day + ".zig") }} <<'ZIG'
    const std = @import("std");

    pub fn solve(_: std.mem.Allocator, _: []const u8) !struct { part1: u64, part2: u64 } {
        return error.NotImplemented;
    }
    ZIG

run day input=("inputs/day" + day + ".txt"):
    zig build -Dday={{ quote(day) }} run -- {{ quote(input) }}

test day:
    zig build -Dday={{ quote(day) }} test

# Set SESSION in .env to the value of your adventofcode.com session cookie.
get-input day:
    printf 'Cookie: session=%s\n' "$SESSION" | curl -fsS --header @- \
        --output {{ quote("inputs/day" + day + ".txt") }} \
        https://adventofcode.com/2026/day/{{ quote(replace_regex(day, "^0", "")) }}/input
