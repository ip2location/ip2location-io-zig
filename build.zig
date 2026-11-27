const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const ip2location_io = b.addModule("ip2location_io", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const test_step = b.step("test", "Run the unit tests");
    const unit_tests = b.addTest(.{ .root_module = ip2location_io });
    test_step.dependOn(&b.addRunArtifact(unit_tests).step);

    const example_step = b.step("example", "Build the example program into zig-out/bin");
    const lookup = b.addExecutable(.{
        .name = "lookup",
        .root_module = b.createModule(.{
            .root_source_file = b.path("example/lookup.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "ip2location_io", .module = ip2location_io }},
        }),
    });
    const install_example = b.addInstallArtifact(lookup, .{});
    b.getInstallStep().dependOn(&install_example.step);
    example_step.dependOn(&install_example.step);

    // Kept out of `test` so a plain build stays offline.
    const live_step = b.step("live", "Query the real API (needs network)");
    const live_tests = b.addTest(.{ .root_module = b.createModule(.{
        .root_source_file = b.path("test/live.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "ip2location_io", .module = ip2location_io }},
    }) });
    const run_live = b.addRunArtifact(live_tests);
    run_live.has_side_effects = true;
    live_step.dependOn(&run_live.step);
}
