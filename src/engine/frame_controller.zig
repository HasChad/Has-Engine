const std = @import("std");
const sokol = @import("sokol");
const sg = sokol.gfx;
const sapp = sokol.app;
const sglue = sokol.glue;
const sgl = sokol.gl;

const event_ctrl = @import("event_controller.zig");

const Engine = @import("engine.zig").Engine;
const Color = @import("colors.zig").Color;
