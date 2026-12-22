const std = @import("std");
const sokol = @import("sokol");
const zigimg = @import("zigimg");
const sg = sokol.gfx;
const sgl = sokol.gl;

const Color = @import("engine.zig").Color;

const png_bytes = @embedFile("assets/ibm_vga_9x16.png");

pub const BitmapFont = struct {
    image: sg.Image,
    view: sg.View,
    sampler: sg.Sampler,
    cell_w: u32,
    cell_h: u32,

    pub fn init(allocator: std.mem.Allocator) !BitmapFont {
        var img = try zigimg.Image.fromMemory(allocator, png_bytes);
        defer img.deinit(allocator);
        const pixels = img.rawBytes();

        const gpu_img = sg.makeImage(.{
            .width = @intCast(img.width),
            .height = @intCast(img.height),
            .pixel_format = .RGBA8,
            .data = sg.asRange(pixels),
        });

        const view = sg.makeView(.{
            .texture = .{ .image = gpu_img },
        });

        const smp = sg.makeSampler(.{
            .min_filter = .NEAREST,
            .mag_filter = .NEAREST,
        });

        return .{
            .image = gpu_img,
            .view = view,
            .sampler = smp,
            .cell_w = @intCast(img.width / 16),
            .cell_h = @intCast(img.height / 6),
        };
    }

    pub fn draw(
        self: *const BitmapFont,
        comptime text: []const u8,
        args: anytype,
        x: f32,
        y: f32,
        scale: f32,
        color: Color,
    ) void {
        const du: f32 = 1.0 / 16.0;
        const dv: f32 = 1.0 / 6.0;
        const w: f32 = @as(f32, @floatFromInt(self.cell_w)) * scale;
        const h: f32 = @as(f32, @floatFromInt(self.cell_h)) * scale;

        sgl.enableTexture();
        sgl.texture(self.view, self.sampler);
        sgl.c3b(color.r, color.g, color.b);
        sgl.beginQuads();

        var buf: [256]u8 = undefined;
        const formatted_text = std.fmt.bufPrint(&buf, text, args) catch return;

        var cx = x;
        for (formatted_text) |c| {
            if (c >= 32 and c <= 126) {
                const idx: u32 = c - 32;
                const u_left = @as(f32, @floatFromInt(idx % 16)) * du;
                const v_top = @as(f32, @floatFromInt(idx / 16)) * dv;

                sgl.v2fT2f(cx, y, u_left, v_top);
                sgl.v2fT2f(cx + w, y, u_left + du, v_top);
                sgl.v2fT2f(cx + w, y + h, u_left + du, v_top + dv);
                sgl.v2fT2f(cx, y + h, u_left, v_top + dv);
            }
            cx += w;
        }

        sgl.end();
        sgl.disableTexture();
    }

    pub fn draw_with_shadow(
        self: *const BitmapFont,
        comptime text: []const u8,
        args: anytype,
        x: f32,
        y: f32,
        scale: f32,
        color: Color,
        shadow_color: Color,
    ) void {
        self.draw(text, args, x + scale, y + scale, scale, shadow_color);
        self.draw(text, args, x, y, scale, color);
    }

    pub fn draw_waving(
        self: *const BitmapFont,
        comptime text: []const u8,
        args: anytype,
        x: f32,
        y: f32,
        scale: f32,
        color: Color,
        wave_heigh: f32,
        wave_speed: f32,
        time: f32,
    ) void {
        const du: f32 = 1.0 / 16.0;
        const dv: f32 = 1.0 / 6.0;
        const w: f32 = @as(f32, @floatFromInt(self.cell_w)) * scale;
        const h: f32 = @as(f32, @floatFromInt(self.cell_h)) * scale;

        sgl.enableTexture();
        sgl.texture(self.view, self.sampler);
        sgl.c3b(color.r, color.g, color.b);
        sgl.beginQuads();

        var buf: [256]u8 = undefined;
        const formatted_text = std.fmt.bufPrint(&buf, text, args) catch return;

        var cx = x;
        for (formatted_text, 0..) |c, i| {
            if (c >= 32 and c <= 126) {
                const idx: u32 = c - 32;
                const u_left = @as(f32, @floatFromInt(idx % 16)) * du;
                const v_top = @as(f32, @floatFromInt(idx / 16)) * dv;

                const difference = @as(f32, @floatFromInt(i));
                const height = (0.5 + 0.5 * std.math.sin(time * wave_speed + difference)) * wave_heigh;

                sgl.v2fT2f(cx, y - height, u_left, v_top);
                sgl.v2fT2f(cx + w, y - height, u_left + du, v_top);
                sgl.v2fT2f(cx + w, y + h - height, u_left + du, v_top + dv);
                sgl.v2fT2f(cx, y + h - height, u_left, v_top + dv);
            }
            cx += w;
        }

        sgl.end();
        sgl.disableTexture();
    }

    pub fn draw_waving_with_shadow(
        self: *const BitmapFont,
        comptime text: []const u8,
        args: anytype,
        x: f32,
        y: f32,
        scale: f32,
        color: Color,
        shadow_color: Color,
        wave_heigh: f32,
        wave_speed: f32,
        time: f32,
    ) void {
        self.draw_waving(text, args, x + scale, y + scale, scale, shadow_color, wave_heigh, wave_speed, time);
        self.draw_waving(text, args, x, y, scale, color, wave_heigh, wave_speed, time);
    }
};
