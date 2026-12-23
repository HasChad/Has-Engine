const std = @import("std");
const sokol = @import("sokol");
const sg = sokol.gfx;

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
