const std = @import("std");

var IOobject: std.Io = undefined;
var PATH: []const u8 = undefined;

pub fn ping(init: std.process.Init, allocator: std.mem.Allocator) !void {
    IOobject = init.io;
    const xdg = init.environ_map.get("XDG_DATA_HOME");
    const home = init.environ_map.get("HOME");
    if (xdg) |path| {
        PATH = path;
    } else if (home) |path| {
        PATH = path;
    } else {@panic("I cant find a spot to put my data :( @appimageFS");}
    _ = allocator;
}
