const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const run_step = b.step("run", "Run the app");
    const test_step = b.step("test", "Run tests");

    const mod = b.addModule("zadv2025", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);
    test_step.dependOn(&run_mod_tests.step);

    const arena = b.graph.arena;
    const io = b.graph.io;

    var solutionsDir: std.Io.Dir = try std.Io.Dir.cwd().openDir(io, "src/solutions", .{ .iterate = true });
    defer solutionsDir.close(io);

    var iter = solutionsDir.iterate();
    var currentSolutionNo: u8 = 1;
    while (try iter.next(io)) |entry| {
        defer currentSolutionNo += 1;

        if (entry.kind == .file and std.mem.endsWith(u8, entry.name, ".zig")) {
            const name = try std.fmt.allocPrint(arena, "solution_{d}", .{currentSolutionNo});
            const solutionExe = b.addExecutable(.{
                .name = name,
                .root_module = b.createModule(.{
                    .root_source_file = b.path(try std.fmt.allocPrint(arena, "src/solutions/{s}", .{entry.name})),

                    .target = target,
                    .optimize = optimize,

                    .imports = &.{
                        .{ .name = "zadv2025", .module = mod },
                    },
                }),
            });
            b.installArtifact(solutionExe);

            const run_cmd = b.addRunArtifact(solutionExe);
            run_step.dependOn(&run_cmd.step);
            run_cmd.step.dependOn(b.getInstallStep());
            if (b.args) |args| {
                run_cmd.addArgs(args);
            }
            const exe_tests = b.addTest(.{
                .root_module = solutionExe.root_module,
            });

            const run_exe_tests = b.addRunArtifact(exe_tests);
            test_step.dependOn(&run_exe_tests.step);
        }
    }
}
