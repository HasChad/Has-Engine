const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sokol_dep = b.dependency("sokol", .{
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
                .{ .name = "sokol", .module = sokol_dep.module("sokol") },
            },
        }),
    });

    const engine_mod = b.createModule(.{
        .root_source_file = b.path("src/engine/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    engine_mod.addImport("sokol", sokol_dep.module("sokol"));
    engine_mod.addImport("zigimg", zigimg_dep.module("zigimg"));

    exe.root_module.addImport("engine", engine_mod);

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
