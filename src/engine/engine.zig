const std = @import("std");
const sokol = @import("sokol");
const sapp = sokol.app;
const sg = sokol.gfx;
const sglue = sokol.glue;
const slog = sokol.log;
const sgl = sokol.gl;

const event_ctrl = @import("event_controller.zig");

const BitmapFont = @import("bitmap_font.zig").BitmapFont;

pub const Engine = struct {
    allocator: std.mem.Allocator,
    pass_action: sg.PassAction,
    font: BitmapFont,
    pip: sgl.Pipeline = .{},
    // times
    time: f32,
    delta_time: f32,

    pub fn init(allocator: std.mem.Allocator) !Engine {
        sg.setup(.{
            .environment = sglue.environment(),
            .logger = .{ .func = slog.func },
        });
        sgl.setup(.{ .logger = .{ .func = slog.func } });

        var pip_desc: sg.PipelineDesc = .{};
        pip_desc.colors[0].blend = .{
            .enabled = true,
            .src_factor_rgb = .SRC_ALPHA,
            .dst_factor_rgb = .ONE_MINUS_SRC_ALPHA,
            .src_factor_alpha = .ONE,
            .dst_factor_alpha = .ONE_MINUS_SRC_ALPHA,
        };

        var pass_action: sg.PassAction = .{};
        pass_action.colors[0] = .{
            .load_action = .CLEAR,
            .clear_value = .{ .r = 1, .g = 1, .b = 1, .a = 1 },
        };

        return .{
            .allocator = allocator,
            .pass_action = pass_action,
            .pip = sgl.makePipeline(pip_desc),
            .font = try BitmapFont.init(allocator),
            // times
            .time = 0.0,
            .delta_time = 0.0,
        };
    }

    pub fn deinit(self: *Engine) void {
        sgl.destroyPipeline(self.pip);
        sgl.shutdown();
        sg.shutdown();
    }

    pub fn beginFrame(self: *Engine) void {
        self.delta_time = @floatCast(sapp.frameDuration());
        self.time += self.delta_time;

        sg.beginPass(.{ .action = self.pass_action, .swapchain = sglue.swapchain() });
        sgl.defaults();
        sgl.loadPipeline(self.pip);
        sgl.matrixModeProjection();
        sgl.ortho(0, sapp.widthf(), sapp.heightf(), 0, -1, 1);
    }

    pub fn endFrame(self: *Engine) void {
        _ = self;

        sgl.draw();
        sg.endPass();
        sg.commit();

        event_ctrl.endFrame();
    }

    pub fn getFPS(self: *const Engine) f32 {
        const S = struct {
            var time: f32 = 0;
            var frames: f32 = 0;
            var shown: f32 = 0;
        };
        S.time += self.delta_time;
        S.frames += 1;
        if (S.time >= 0.5) {
            S.shown = S.frames / S.time;
            S.time = 0;
            S.frames = 0;
        }
        return S.shown;
    }

    pub fn clearBackground(self: *Engine, color: sg.Color) void {
        self.pass_action.colors[0].clear_value = color;
    }
};
