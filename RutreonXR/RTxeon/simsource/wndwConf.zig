const std = @import("std");

pub var icon_path: [:0]const u8 = "simsource/icon-RTxeon.png";
pub var font_path: [:0]const u8 = "simsource/font.ttc";
pub const font_size = 32;

pub var fsInitialized = false;
pub fn setFS(fs3: []const u8, allocator: std.mem.Allocator) !void {
    fsInitialized = true;
    const icon_path_rot = try allocator.printSentinel("{s}/{s}", .{fs3, icon_path}, 0);
    errdefer allocator.free(icon_path_rot);
    const font_path_rot = try allocator.printSentinel("{s}/{s}", .{fs3, font_path}, 0);
    errdefer allocator.free(font_path_rot);
    icon_path = icon_path_rot;
    font_path = font_path_rot;
}
//overrides
pub const ryaddrOverride: ?type = null;
pub const fyaddrOverride: ?type = null;
pub const rytexOverride: ?type = null;
pub const fytexOverride: ?type = null;
