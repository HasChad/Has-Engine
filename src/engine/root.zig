// structs
pub const Engine = @import("engine.zig").Engine;
pub const Color = @import("colors.zig").Color;

// functions
pub const update = @import("frame_controller.zig").update;
pub const render = @import("frame_controller.zig").render;
pub const event = @import("event_controller.zig").event;

// pub const isKeyDown = @import("input.zig").isKeyDown;
