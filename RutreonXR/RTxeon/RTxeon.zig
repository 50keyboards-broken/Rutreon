const std = @import("std");
const window = @import("simsource/wndw3.zig"); //wndw (window for short) 3 (SDL3)
const GlobalTheme: window.Theme = .{
    .accentDark = .{ .r = 0x68, .g = 0x79, .b = 0x9B, .a = 255 },
    .accentLight = .{ .r = 0xF2, .g = 0xA5, .b = 0x72, .a = 255 },
    .accentXtra = .{ .r = 0x17, .g = 0xC3, .b = 0xB2, .a = 255 },
    .background = .{ .r = 0x18, .g = 0x1B, .b = 0x28, .a = 255 },
    .textColor = .{ .r = 0xDE, .g = 0xE7, .b = 0xF0, .a = 255 },
    .invertedTextColor = .{} //this is automatic.. and i dont use it in here. so.. im not gonna autofill it lol
};

var IOobject: std.Io = undefined;
const allocator: std.mem.Allocator = std.heap.page_allocator;

fn drawChamferedOutlinedRect(rect: window.rectangle3, corner: f32, gap: f32) void {
    const space: f32 = gap / 2;
    const rectin: window.rectangle3 = .{ .x =  rect.x + space, .y = rect.y + space, .w = rect.w - gap, .h = rect.h - gap};
    window.drawChamferedRect(rect, corner, GlobalTheme.accentXtra);
    window.drawChamferedRect(rectin, corner, GlobalTheme.accentDark);
}

var membankA: [16]u24 = @splat(0);
var logs: [4]window.LogEntry = @splat(.{});

var XEMPS_BOOT_TITLE = "Empty";
pub fn main(init: std.process.Init) !void {
    IOobject = init.io;
    membankA[8] = 10;
    membankA[15] = 5050;

    @memcpy(logs[0].message[0..3], "hai");
    logs[0].len = 3;
    logs[0].severity = .info;
    @memcpy(logs[1].message[0..4], "this");
    logs[1].len = 4;
    logs[1].severity = .notice;
    @memcpy(logs[2].message[0..1], "a");
    logs[2].len = 1;
    logs[2].severity = .warning;
    @memcpy(logs[3].message[0..7], "test :3");
    logs[3].len = 7;
    logs[3].severity = .attention;


    window.init(allocator, GlobalTheme, .{ .x =  2560, .y = 1440});
    window.wndwName("Rutxeon: {s}", .{XEMPS_BOOT_TITLE});
    defer window.wndwKill();
    while (window.wndwAlive()) {
        window.inpt3.procEvents();
        if (window.inpt3.pressed(.w) == true) std.debug.print("W Pressed\n", .{});
        window.logView(&logs, .{ .x =  0, .y = 0}, .{ .x =  2500, .y = 1400}, 20, true);
        window.render();
    }
}

