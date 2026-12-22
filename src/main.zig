const std = @import("std");
const sokol = @import("sokol");
const slog = sokol.log;
const sapp = sokol.app;

const GameState = @import("game_state.zig").GameState;
pub var game_state: GameState = undefined;

const engine_mod = @import("engine");
const Engine = engine_mod.Engine;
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

    engine_mod.update(
        &engine,
        // &game_state,
    );
    engine_mod.render(
        &engine,
        // &game_state,
    );

    engine.endFrame();
}

pub fn main() void {
    sapp.run(.{
        .init_cb = init,
        .cleanup_cb = cleanup,
        .frame_cb = frame,
        .event_cb = engine_mod.event,
        .width = 640,
        .height = 480,
        .icon = .{ .sokol_default = true },
        .depth_format = .NONE,
        .window_title = "Has-Engine",
        .logger = .{ .func = slog.func },
        .win32 = .{ .console_attach = true },
    });
}
