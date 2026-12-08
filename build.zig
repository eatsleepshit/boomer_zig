const std = @import("std");

pub fn build(b: *std.Build) void {
    // ============================== INSTALLATION =================================

    const opts_target   = b.standardTargetOptions (.{});
    const opts_optimize = b.standardOptimizeOption(.{});

    const opts_zon = @import("build.zig.zon");

    const exe = b.addExecutable(.{
        .name = @tagName(opts_zon.name),
        .version = std.SemanticVersion.parse(opts_zon.version) catch null,

        .root_module = b.createModule(.{
            .root_source_file = b.path("main.zig"),

            .imports = &.{},

            .target   = opts_target,
            .optimize = opts_optimize,

            .link_libc   = false,
            .link_libcpp = false,

            .strip =
                opts_optimize == .fast  or
                opts_optimize == .small
        }),

        .use_llvm = false,
        .use_lld  = false
    });

    b.installArtifact(exe);

    // ============================== DEPENDENCIES =================================

    // ================================= RUNNING ===================================

    const artifact_run = b.addRunArtifact(exe);
    artifact_run.addPassthruArgs();

    b.step("run", "Run the executable").dependOn(&artifact_run.step);

    // ================================= TESTING ===================================

    const tests = b.addTest(.{ .root_module = exe.root_module });

    const artifact_test = b.addRunArtifact(tests);
    b.step("test", "Run tests for the executable").dependOn(&artifact_test.step);
}
