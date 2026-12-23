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
    }

    pub fn endFrame(self: *Engine) void {
        _ = self;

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

pub const Color = struct {
    r: u8 = 255,
    g: u8 = 255,
    b: u8 = 255,
    a: u8 = 255,

    pub fn init(r: u8, g: u8, b: u8) Color {
        return .{ .r = r, .g = g, .b = b, .a = 255 };
    }

    pub fn init_with_alpha(r: u8, g: u8, b: u8, a: u8) Color {
        return .{ .r = r, .g = g, .b = b, .a = a };
    }

    pub fn toSg(self: Color) sg.Color {
        return .{
            .r = @as(f32, @floatFromInt(self.r)) / 255.0,
            .g = @as(f32, @floatFromInt(self.g)) / 255.0,
            .b = @as(f32, @floatFromInt(self.b)) / 255.0,
            .a = @as(f32, @floatFromInt(self.a)) / 255.0,
        };
    }

    pub const white: Color = .{};
    pub const black: Color = .init(0, 0, 0);
    pub const red: Color = .init(255, 0, 0);
    pub const green: Color = .init(0, 255, 0);
    pub const blue: Color = .init(0, 0, 255);
    pub const yellow: Color = .init(255, 255, 0);
    pub const gray: Color = .init(150, 150, 150);

    pub fn rainbow(t: f32) Color {
        const tau = 2.0 * std.math.pi;
        return .{
            .r = @intFromFloat((0.5 + 0.5 * std.math.sin(t)) * 255.0),
            .g = @intFromFloat((0.5 + 0.5 * std.math.sin(t + 0.33 * tau)) * 255.0),
            .b = @intFromFloat((0.5 + 0.5 * std.math.sin(t + 0.66 * tau)) * 255.0),
            .a = 255,
        };
    }
};
