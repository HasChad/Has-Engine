const std = @import("std");
const sokol = @import("sokol");
const sapp = sokol.app;

pub const Input = struct {
    // Mouse Input
    in_window: bool = false,
    mouse_x: f32 = 0.0,
    mouse_y: f32 = 0.0,
    mouse_dx: f32 = 0.0,
    mouse_dy: f32 = 0.0,
    mouse_down: [3]bool = @splat(false),
    mouse_pressed: [3]bool = @splat(false),
    mouse_released: [3]bool = @splat(false),
    scroll: f32 = 0,

    // Keyboard Input
    key_down: [512]bool = @splat(false),
    key_pressed: [512]bool = @splat(false),
    key_released: [512]bool = @splat(false),

    pub fn endFrame(self: *Input) void {
        self.mouse_pressed = @splat(false);
        self.mouse_released = @splat(false);
        self.mouse_dx = 0.0;
        self.mouse_dy = 0.0;
        self.scroll = 0.0;

        self.key_pressed = @splat(false);
        self.key_released = @splat(false);
    }

    // Mouse functions
    pub fn isMouseDown(self: *const Input, mb: sapp.Mousebutton) bool {
        return self.mouse_down[@intCast(@backingInt(mb))];
    }

    pub fn isMousePressed(self: *const Input, mb: sapp.Mousebutton) bool {
        return self.mouse_pressed[@intCast(@backingInt(mb))];
    }

    pub fn isMouseReleased(self: *const Input, mb: sapp.Mousebutton) bool {
        return self.mouse_released[@intCast(@backingInt(mb))];
    }

    // Keyboard functions
    pub fn isKeyDown(self: *const Input, k: sapp.Keycode) bool {
        return self.key_down[@intCast(@backingInt(k))];
    }

    pub fn isKeyPressed(self: *const Input, k: sapp.Keycode) bool {
        return self.key_pressed[@intCast(@backingInt(k))];
    }

    pub fn isKeyReleased(self: *const Input, k: sapp.Keycode) bool {
        return self.key_released[@intCast(@backingInt(k))];
    }
};
