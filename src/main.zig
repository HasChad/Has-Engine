const std = @import("std");
const sokol = @import("sokol");
const slog = sokol.log;
const sapp = sokol.app;

const event_ctrl = @import("event_controller.zig");
const frame_ctrl = @import("frame_controller.zig");
const GameState = @import("game_state.zig").GameState;
const Engine = @import("engine.zig").Engine;

pub var game_state: GameState = undefined;
pub var engine: Engine = undefined;

export fn init() void {
    engine = Engine.init(std.heap.page_allocator) catch {
        std.debug.print("engine failed to start\n", .{});
        sapp.quit();
        return;
    };

    game_state = GameState.init();
}

export fn cleanup() void {
    engine.deinit();
}

export fn frame() void {
    engine.beginFrame();

    frame_ctrl.update(&engine, &game_state);
    frame_ctrl.render(&engine, &game_state);

    engine.endFrame();
}

pub fn main() void {
    sapp.run(.{
        .init_cb = init,
        .cleanup_cb = cleanup,
        .frame_cb = frame,
        .event_cb = event_ctrl.event,
        .width = 640,
        .height = 480,
        .icon = .{ .sokol_default = true },
        .depth_format = .NONE,
        .window_title = "Has-Engine",
        .logger = .{ .func = slog.func },
        .win32 = .{ .console_attach = true },
    });
}
