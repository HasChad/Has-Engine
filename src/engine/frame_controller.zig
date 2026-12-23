const std = @import("std");
const sokol = @import("sokol");
const sg = sokol.gfx;
const sapp = sokol.app;
const sglue = sokol.glue;
const sgl = sokol.gl;

const event_ctrl = @import("event_controller.zig");

const Engine = @import("engine.zig").Engine;
const Color = @import("colors.zig").Color;

pub fn update(
    engine: *Engine,
    // game: *const GameState,
) void {
    _ = engine;
    const input = event_ctrl.get();

    if (input.isKeyPressed(.Q)) sapp.requestQuit();
}

pub fn render(
    engine: *Engine,
    // game: *const GameState,
) void {
    engine.clearBackground(Color.black.toSg());

    sg.beginPass(.{ .action = engine.pass_action, .swapchain = sglue.swapchain() });

    sgl.defaults();
    sgl.loadPipeline(engine.pip);
    sgl.matrixModeProjection();
    sgl.ortho(0, sapp.widthf(), sapp.heightf(), 0, -1, 1);

    //--- Start Draw ----

    var buf: [32]u8 = undefined;
    const fps_text = std.fmt.bufPrint(&buf, "FPS: {d:.0}", .{engine.getFPS()}) catch "FPS: ?";

    engine.font.draw(fps_text, 5, 5, 1, Color.white);

    engine.font.draw("Hello Engine", 5, 30, 2, Color.white);
    const t_width = engine.font.measure("Hello Engine", 2)[0];
    engine.font.draw("Hello Engine", 5 + t_width, 30, 2, Color.white);

    engine.font.draw_with_shadow("Hello Engine", 5, 60, 2, Color.white, Color.gray);
    engine.font.draw_with_shadow("A", 5, 100, 5, Color.white, Color.rainbow(engine.time));

    engine.font.draw_waving("Helloooooooo Engineeee", 5, 200, 2, Color.white, 15, 10.0, engine.time);
    engine.font.draw_waving_with_shadow("Helloooooooo Engineeee", 5, 250, 2, Color.white, Color.rainbow(engine.time), 10, 5.0, engine.time);

    sgl.draw();

    //--- End Draw ----
    sg.endPass();
    sg.commit();
}
