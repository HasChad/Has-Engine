const std = @import("std");
const sokol = @import("sokol");
const sapp = sokol.app;

const input_c = @import("input.zig");
const Input = input_c.Input;

var input: Input = .{};

pub fn get() *const Input {
    return &input;
}

pub fn endFrame() void {
    input.endFrame();
}

pub export fn event(ev: [*c]const sapp.Event) void {
    const e = ev.*;

    switch (e.type) {
        .MOUSE_MOVE => mousePositionController(&input, e.mouse_x, e.mouse_y, e.mouse_dx, e.mouse_dy),
        .MOUSE_DOWN => mouseButtonDownController(&input, e.mouse_button),
        .MOUSE_UP => mouseButtonUpController(&input, e.mouse_button),
        .MOUSE_ENTER => mouseInWindowController(&input, true),
        .MOUSE_LEAVE => mouseInWindowController(&input, false),
        .MOUSE_SCROLL => mouseScrollController(&input, e.scroll_y),
        .KEY_DOWN => keyDownController(&input, e.key_code, e.key_repeat),
        .KEY_UP => keyUpController(&input, e.key_code),
        .UNFOCUSED => {
            input.key_down = @splat(false);
            input.mouse_down = @splat(false);
        },
        else => {},
    }
}

// === Mouse events ===

fn mousePositionController(m_state: *Input, x: f32, y: f32, dx: f32, dy: f32) void {
    m_state.mouse_x = x;
    m_state.mouse_y = y;

    m_state.mouse_dx += dx;
    m_state.mouse_dy += dy;
}

fn mouseScrollController(m_state: *Input, scroll: f32) void {
    m_state.scroll += scroll;
}

fn mouseButtonDownController(m_state: *Input, mb: sapp.Mousebutton) void {
    if (mb == .INVALID) return;

    const i: usize = @intCast(@backingInt(mb));

    m_state.mouse_down[i] = true;
    m_state.mouse_pressed[i] = true;
}

fn mouseButtonUpController(m_state: *Input, mb: sapp.Mousebutton) void {
    if (mb == .INVALID) return;

    const i: usize = @intCast(@backingInt(mb));

    m_state.mouse_down[i] = false;
    m_state.mouse_released[i] = true;
}

fn mouseInWindowController(m_state: *Input, in_window: bool) void {
    m_state.in_window = in_window;
}

// === Keyboard Events ===

fn keyDownController(m_state: *Input, k: sapp.Keycode, repeat: bool) void {
    if (k == .INVALID) return;
    const i: usize = @intCast(@backingInt(k));

    if (!repeat) m_state.key_pressed[i] = true; // ignore OS auto-repeat
    m_state.key_down[i] = true;
}

fn keyUpController(m_state: *Input, k: sapp.Keycode) void {
    if (k == .INVALID) return;
    const i: usize = @intCast(@backingInt(k));

    m_state.key_down[i] = false;
    m_state.key_released[i] = true;
}
