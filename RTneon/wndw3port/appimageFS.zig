const std = @import("std");

var IOobject: std.Io = undefined;

pub const fs = struct {
    app: []const u8,
    dataPath: []const u8
};

pub fn ping(init: std.process.Init, allocator: std.mem.Allocator) !fs {
    IOobject = init.io;
    const home = init.environ_map.get("HOME") orelse @panic("I cant find a spot to put my data :( @ AppimageFS");
    const app = init.environ_map.get("APPDIR") orelse @panic("'HAUH?' @ AppimageFS : I dont have my appdir?!?!");
    const PATH = try allocator.print("{s}/.local/share", .{home});
    defer allocator.free(PATH);
    const targetPath = try allocator.print("{s}/KeyEmulators/RTneon", .{PATH});
    var targetDir = try std.Io.Dir.openDirAbsolute(IOobject, PATH, .{});
    defer targetDir.close(IOobject);
    const created = blk: {std.Io.Dir.createDirPath(targetDir, IOobject, targetPath) catch |err| {
        if (err != error.PathAlreadyExists) break :blk false;
        return err;
        };
        break :blk true;
    };
    if (created) {
        const templatePath = try allocator.print("{s}/RTneonDirINIT", .{app});
        defer allocator.free(templatePath);
        try template(templatePath, targetPath, allocator);
    }
    const result: fs = .{ .app =  app, .dataPath = targetPath};
    return result;
}

fn template(src: []const u8, dst: []const u8, allocator: std.mem.Allocator) !void {
    var source = try std.Io.Dir.openDirAbsolute(IOobject, src, .{ .iterate =  true});
    defer source.close(IOobject);
    var dest = try std.Io.Dir.openDirAbsolute(IOobject, dst, .{});
    defer dest.close(IOobject);
    var padder = try source.walk(allocator);
    defer padder.deinit();
    while (try padder.next(IOobject)) |entry| {
        switch (entry.kind) {
            .directory => {try dest.createDirPath(IOobject, entry.path);},
            .file => {try source.copyFile(entry.path, dest, entry.path, IOobject, .{});},
            else => {@panic("AAAAAAAAAAAAAAAAAAAAAAAAAAAaaa");}
        }
    }
}
