const std = @import("std");
const window = @import("simsource/wndw3.zig"); //wndw (window for short) 3 (SDL3)
const GlobalTheme: window.Theme = .{
    .accentDark = .{ .r = 0x68, .g = 0x79, .b = 0x9B, .a = 255 },
    .accentLight = .{ .r = 0xF2, .g = 0xA5, .b = 0x72, .a = 255 },
    .accentXtra = .{ .r = 0x17, .g = 0xC3, .b = 0xB2, .a = 255 },
    .background = .{ .r = 0x18, .g = 0x1B, .b = 0x28, .a = 255 },
    .textColor = .{ .r = 0xDE, .g = 0xE7, .b = 0xF0, .a = 255 },
};

var IOobject: std.Io = undefined;
const allocator: std.mem.Allocator = std.heap.page_allocator;

var membankA: [16]u24 = @splat(0);

pub fn main(init: std.process.Init) !void {
    IOobject = init.io;
    membankA[8] = 10;
    membankA[15] = 5050;
    window.init(allocator, GlobalTheme);
    defer window.wndwKill();
    while (window.wndwAlive()) {
        try window.memView(.{ .fytex = &membankA}, .{ .x =  0, .y = 300}, .{ .x =  2560, .y = 600}, .{}, .{ .col =  4, .row = 4}, true, &.{.{ .color = GlobalTheme.accentXtra}, .{.color = window.Color{.a = 100, .r = 0xe4, .g = 0x69, .b = 0x60}, .addr = 8}, .{.color = window.Color{.a = 100, .r = 0x22, .g = 0x0, .b = 0x60}, .addr = 15}, .{.color = window.Color{.a = 100, .r = 0xb8, .g = 0xFF, .b = 0x60}, .addr = 15}});
        window.render();
    }
}
