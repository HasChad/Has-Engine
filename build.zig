const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const dep_sokol = b.dependency("sokol", .{
        .target = target,
        .optimize = optimize,
    });

    const zigimg_dep = b.dependency("zigimg", .{
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "has-engine",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "sokol", .module = dep_sokol.module("sokol") },
            },
        }),
    });

    exe.root_module.addImport("zigimg", zigimg_dep.module("zigimg"));

    b.installArtifact(exe);
    const run_cmd = b.addRunArtifact(exe);

    b.step("run", "Run hello").dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();

    const check = b.step("check", "Check if it compiles");
    const exe_check = b.addExecutable(.{
        .name = "processing",
        .root_module = exe.root_module,
    });
    check.dependOn(&exe_check.step);
}
