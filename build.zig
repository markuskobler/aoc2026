const std = @import("std");

pub fn build(b: *std.Build) void {
    const day = b.option(u8, "day", "Puzzle day") orelse 1;
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const solution = solutionModule(b, day, target, optimize);
    const exe = b.addExecutable(.{
        .name = "aoc",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "solution", .module = solution }},
        }),
    });
    const run = b.addRunArtifact(exe);
    run.addPassthruArgs();
    b.step("run", "Run the selected day").dependOn(&run.step);

    const tests = b.addTest(.{ .root_module = solution });
    const run_tests = b.addRunArtifact(tests);
    b.step("test", "Test the selected day").dependOn(&run_tests.step);

    const bench_solution = solutionModule(b, day, target, .ReleaseFast);
    const bench = b.addExecutable(.{
        .name = "bench",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/bench.zig"),
            .target = target,
            .optimize = .ReleaseFast,
            .imports = &.{.{ .name = "solution", .module = bench_solution }},
        }),
    });
    const run_bench = b.addRunArtifact(bench);
    run_bench.addPassthruArgs();
    b.step("bench", "Benchmark the selected day in ReleaseFast").dependOn(&run_bench.step);
}

fn solutionModule(b: *std.Build, day: u8, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = b.path(b.fmt("src/days/day{d:0>2}.zig", .{day})),
        .target = target,
        .optimize = optimize,
    });
}
