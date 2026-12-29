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
var CURRENT_DIR_STRING: []u8 = undefined;
const CURRENT_DIR_HANDLE = std.Io.Dir.cwd(); //temp :REMEMBER:

const allocator: std.mem.Allocator = std.heap.page_allocator;

fn drawChamferedOutlinedRect(rect: window.rectangle3, corner: f32, gap: f32) void {
    const space: f32 = gap / 2;
    const rectin: window.rectangle3 = .{ .x =  rect.x + space, .y = rect.y + space, .w = rect.w - gap, .h = rect.h - gap};
    window.drawChamferedRect(rect, corner, GlobalTheme.accentXtra);
    window.drawChamferedRect(rectin, corner, GlobalTheme.accentDark);
}

// var membankA: [16]u24 = @splat(0);
// var logs: [4]window.LogEntry = @splat(.{});

var XEMPS_BOOT_TITLE = "Empty";
pub fn main(init: std.process.Init) !void {
    defer SIM_CLEANUP();
    IOobject = init.io;
    CURRENT_DIR_STRING = try std.process.currentPathAlloc(IOobject, allocator);
    try RSM_LINK_CHECK();
    window.init(allocator, GlobalTheme, .{ .x =  1920, .y = 1080}, null);
    window.wndwName("Rutxeon: {s}", .{XEMPS_BOOT_TITLE});
    var this: []const u8 = "null";
    defer window.inpt3.toggleKeyboardInput(false);
    window.inpt3.toggleKeyboardInput(true);
    defer window.wndwKill();
    while (window.wndwAlive()) {
        window.inpt3.procEvents();
        if (window.inpt3.keyboardInput()) |text| {
            this = text;
        }
        window.drawText(500, 500, this, GlobalTheme.textColor);
        window.render();
    }
}
fn SIM_CLEANUP() void {
    defer allocator.free(CURRENT_DIR_STRING);
    defer allocator.free(RSM_LINK);
}
const RSM_LINK_PATH = "RSMlink/";
const RSM_LINK_RUNE = "viVRTX82.bin";
const RSM_LINK_RUTE = "ruject.bin";
const RSM_LINK_ROM = "XEMPS.bin";
var RSM_LINK: []u8 = undefined;
/// lets check some storage stuff!
fn RSM_LINK_CHECK() !void {
    RSM_LINK = try std.fmt.allocPrint(allocator, "{s}/{s}", .{CURRENT_DIR_STRING, RSM_LINK_PATH});
    std.Io.Dir.createDirAbsolute(IOobject, RSM_LINK, .default_dir) catch |err| {
        if (err != error.PathAlreadyExists) return err;
    };
    for ([_][]const u8{RSM_LINK_RUNE, RSM_LINK_RUTE, RSM_LINK_ROM}) |LINK| {
        const LINK_PATH = try std.fmt.allocPrint(allocator, "{s}{s}", .{RSM_LINK, LINK});
        defer allocator.free(LINK_PATH);
        const LINK_BIN = std.Io.Dir.openFileAbsolute(IOobject, LINK_PATH, .{}) catch |err| {
            if (err != error.FileNotFound) return err;
            const NEW_BIN = try std.Io.Dir.createFileAbsolute(IOobject, LINK_PATH, .{ .read =  true});
            NEW_BIN.close(IOobject);
            continue;
        };
        LINK_BIN.close(IOobject);
    }
}

