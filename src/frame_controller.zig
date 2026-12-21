const std = @import("std");
const sokol = @import("sokol");
const sg = sokol.gfx;
const sapp = sokol.app;
const sglue = sokol.glue;
const sgl = sokol.gl;

const event_ctrl = @import("event_controller.zig");

const Engine = @import("engine.zig").Engine;
const Color = @import("engine.zig").Color;
const GameState = @import("game_state.zig").GameState;

fn getRainbow(t: f32) sg.Color {
    const tau = 2.0 * std.math.pi;
    return .{
        .r = 0.5 + 0.5 * std.math.sin(t),
        .g = 0.5 + 0.5 * std.math.sin(t + 0.33 * tau),
        .b = 0.5 + 0.5 * std.math.sin(t + 0.66 * tau),
        .a = 1.0,
    };
}

pub fn update(engine: *Engine, game: *const GameState) void {
    _ = engine;
    _ = game;
    const input = event_ctrl.get();

    if (input.isKeyPressed(.Q)) sapp.requestQuit();
}

pub fn render(engine: *Engine, game: *const GameState) void {
    _ = game;
    engine.clearBackground(getRainbow(engine.time));

    sg.beginPass(.{ .action = engine.pass_action, .swapchain = sglue.swapchain() });

    sgl.defaults();
    sgl.loadPipeline(engine.pip);
    sgl.matrixModeProjection();
    sgl.ortho(0, sapp.widthf(), sapp.heightf(), 0, -1, 1);

    //--- Start Draw ----

    engine.font.draw("FPS: {d:.0}", .{engine.getFPS()}, 5, 5, 1, Color.black);
    engine.font.draw("Hello Engine", .{}, 5, 30, 1, Color.black);
    engine.font.draw("0123456789", .{}, 5, 60, 1, Color.black);
    engine.font.draw("ABCDEFGHIJKLMNOPQRSTUVWXYZ", .{}, 5, 75, 1, Color.black);
    engine.font.draw("!@#$%^&*()-_=+[]\\,./<>?", .{}, 5, 90, 1, Color.black);

    sgl.draw();

    //--- End Draw ----
    sg.endPass();
    sg.commit();
}
