const std = @import("std");
const sokol = @import("sokol");
const slog = sokol.log;
const sapp = sokol.app;

const GameState = @import("game_state.zig").GameState;

const engine_mod = @import("engine");
const Engine = engine_mod.Engine;
const Color = engine_mod.Color;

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

    const input = engine_mod.getInput();

    if (input.isKeyPressed(.Q)) sapp.requestQuit();

    //--- Start Draw ----

    engine.clearBackground(Color.black.toSg());

    var buf: [32]u8 = undefined;
    const fps_text = std.fmt.bufPrint(&buf, "FPS: {d:.0}", .{engine.getFPS()}) catch "FPS: ?";

    engine.font.draw(fps_text, 5, 5, 1, Color.white);

    engine.font.draw("Hello Engine", 5, 30, 2, Color.white);
    const t_width = engine.font.measure("Hello Engine", 2)[0];
    engine.font.draw("Hello Engine", 5 + t_width, 30, 2, Color.white);

    engine.font.draw_with_shadow("Hello Engine", 5, 60, 2, Color.white, Color.gray);
    engine.font.draw_with_shadow("A", 5, 100, 5, Color.white, Color.rainbow(engine.time));

    engine.font.draw_waving("Helloooooooo Engineeee", 5, 200, 2, Color.purple, 15, 10.0, engine.time);
    engine.font.draw_waving_with_shadow("Helloooooooo Engineeee", 5, 250, 2, Color.white, Color.rainbow(engine.time), 10, 5.0, engine.time);

    //--- End Draw ----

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
