const std = @import("std");
const window = @import("neonsource/wndw3.zig");
const appFS = @import("appimageFS.zig");
const print = std.debug.print;
const dir = std.Io.Dir;
const zd = dir.cwd();

const allocator: std.mem.Allocator = std.heap.page_allocator;
var IOobject: std.Io = undefined;

//core construction:
var EMthreads: [6]ThreadUnit = undefined;
const unitflags = struct {
    G: bool = false,
    E: bool = false,
    L: bool = false,
    O: bool = false,
    C: bool = false,
};
const ThreadUnit = struct {
    COval: u10 = 0,
    COregion: u2 = 0b11,
    COregionold: u2 = 0,
    COaddr: u10 = 0b1111110000,
    COfocus: bool = false, // false = MECO, true = VMEC
    TMUReturnhandle: u10 =  0,
    VRTXpointer: u4 = 0,
    VXID: u5 = 0,
    VRTX: [12]EMSTRUCTION = @splat(.{ .r = 0b10000, .t = 0 }),
    CACHE: [16]u10 = @splat(0),
    XPKT: [8]u10 = @splat(0),
    VARS: [16]u10 = @splat(0),
    VARaddr: u4 = 0,
    UNITCONF: u8 = 0,
    FLAGS: unitflags = .{},
    YEILDtype: u2 = 0,
    YEILDval: u10 = 0,
    EMTUID: u3 = 0,
    EMUNITSKIP: bool = false,
    EMUNITCYCLES: usize = 0,
    EMUNITLASTCYCLED: bool = false,
    EMPREVIOUSIBUSr: u5 = 0
};
fn EMsummonunit() void {
    for (0..6) |i| {
        EMthreads[i] = .{
            .EMTUID = @intCast(i),
        };
    }
}
fn EMresetunits() void {
    for (&EMthreads, 0..) |*thread, i| {
        thread.* = ThreadUnit{
            .EMTUID = @intCast(i),
        };
    }
}
// gui vars
const GlobalTheme: window.Theme = .{
    .accentDark = .{ .r = 0x68, .g = 0x79, .b = 0x9B, .a = 255 },
    .accentLight = .{ .r = 0xF2, .g = 0xA5, .b = 0x72, .a = 255 },
    .accentXtra = .{ .r = 0x17, .g = 0xC3, .b = 0xB2, .a = 255 },
    .background = .{ .r = 0x18, .g = 0x1B, .b = 0x28, .a = 255 },
    .textColor = .{ .r = 0xDE, .g = 0xE7, .b = 0xF0, .a = 255 },
    .invertedTextColor = .{} //this is automatic.. and i dont use it in here. so.. im not gonna autofill it lol
};
// this is rutxeon's color theme but idc.... for now
fn drawChamferedOutlinedRect(rect: window.rectangle3, corner: f32, gap: f32, inCol: window.Color, outCol: window.Color) void {
    const space: f32 = gap / 2;
    const rectin: window.rectangle3 = .{ .x =  rect.x + space, .y = rect.y + space, .w = rect.w - gap, .h = rect.h - gap};
    window.drawChamferedRect(rect, corner, outCol);
    window.drawChamferedRect(rectin, corner, inCol);
}

var currenttab: i32 = 0;
var currentcoretab: i32 = 0;
var logs: [5]window.LogEntry = @splat(.{});
var logStar: usize = 0;
// emulator vars
var yield_flags: [16]bool = @splat(false);
var Storage: [1024]u10 = @splat(0);
var RMEMbank1: [1024]u10 =  @splat(0);
var RMEMbank2: [992]u10 =  @splat(0);
var VMEM: [1024]u10 =  @splat(0);
var SimulatethisTU: usize = 0;
var CyclesSimulated: usize = 0;
var simulatelockbool: bool = false;
var simulationStopbool: bool = false;
var simulationbool: bool = false;
var RunMode: usize = 0;
var runHz: usize = 1;
var port_input_focus: bool = false;
var LockoutCounter: usize = 0; // if all cores wait for too long.
var RunHzSteps = [_]usize{
   1, 2, 3, 6, 12, 24, 48, 96, 248832
};

pub fn main(init: std.process.Init) !void {
    IOobject = init.io;
    const imagefs: appFS.fs = try appFS.ping(init, allocator);
    defer allocator.free(imagefs.dataPath);
    var dataDir = try std.Io.Dir.openDirAbsolute(IOobject, imagefs.dataPath, .{});
    defer dataDir.close(IOobject);
    std.process.setCurrentDir(IOobject, dataDir) catch @panic("REEEEEEEEEEEE");
    window.init(allocator, GlobalTheme, .{ .x =  1920, .y = 1080}, imagefs.app);
    EMsummonunit();
    try BLOCKDEV1(false);
    defer BLOCKDEV1(true) catch {};
    try FindrunVXBOOT();
    defer window.wndwKill();
    while (window.wndwAlive()) {
        window.drawRectGradient(.{ .w =  1920, .h = 1080}, .{ .r = 255, .g = 127, .b = 42, .a = 255 }, .{ .r = 255, .g = 127, .b = 220, .a = 255 }, .{ .r = 255, .g = 127, .b = 42, .a = 255 }, .{ .r = 255, .g = 127, .b = 220, .a = 255 });
        window.drawRect(.{ .x =  10, .y = 10, .h = 1060, .w = 1900}, .{ .r = 55, .g = 62, .b = 72, .a = 255 });
        window.inpt3.procEvents();
        try EMinputHandle();
        EMGUI();
        switch (currenttab) {
            0 => {
                EMGUItab_OVERVIEW();
            },
            1 => {
                EMGUItab_CORE();
            },
            2 => {
                EMGUIRMEM();
            },
            3 => {
               EMGUIports();
            },
            else => {},
        }
        window.render();
    }
}

var lastsecond: f64 = 0;
fn EMinputHandle() !void {
    if (port_input_focus) return;
    if (window.inpt3.pressed(.z) & !simulatelockbool) {
        AIM(1);
        wndwPushLog("Z Stepped : {d}", .{CyclesSimulated}, .info);
    }
    if (window.inpt3.pressed(.x) & !simulatelockbool) {
        AIM(EMthreads.len);
        wndwPushLog("X Stepped : {d}", .{CyclesSimulated}, .info);
    }
    if (window.inpt3.pressed(.r)) {
        switch (simulatelockbool) {
            false => {
                simulatelockbool = true;
                simulationbool = true;
                wndwPushLog("R AIM Started : {d}", .{CyclesSimulated}, .info);
            },
            true => {
                simulatelockbool = false;
                wndwPushLog("R AIM Stopped : {d}", .{CyclesSimulated}, .info);
            }
        }
    }
    if (window.inpt3.pressed(.t)) {
        switch (simulatelockbool) {
            false => {
                simulatelockbool = true;
                simulationbool = false;
                wndwPushLog("T AIM Started (1Hz) : {d}", .{CyclesSimulated}, .info);
            },
            true => {
                simulatelockbool = false;
                wndwPushLog("T AIM Stopped (1Hz) : {d}", .{CyclesSimulated}, .info);
            }
        }
    }
    if (window.inpt3.pressed(.h)) {
        switch (simulatelockbool) {
            true => {wndwPushLog("Cant change modes when AIM is running. @ {d}", .{CyclesSimulated}, .notice);},
            false => {
                if (RunMode >= RunHzSteps.len) {RunMode = 0;}
                runHz = RunHzSteps[RunMode];
                RunMode += 1;
                wndwPushLog("RunHz{d}", .{runHz}, .info);
            }
        }
    }
    if (LockoutCounter >= 120) {
        simulatelockbool = false;
        simulationStopbool = true;
        wndwPushLog("TU LOCKOUT RESCUE : {d}", .{CyclesSimulated}, .notice);
        LockoutCounter = 0;
    }
    if (simulatelockbool) {
        switch (simulationbool) {
            true => {AIM(runHz);},
            false => {
                const thissecond = window.getTime();
                if (thissecond - lastsecond >= 1.0) {
                    AIM(1);
                    lastsecond = thissecond;
               }
            }
        }
    }
    if (window.inpt3.pressed(.q)) {
        switch (simulatelockbool) {
            true => {wndwPushLog("Cannot Restart when AIM is running. @ {d}", .{CyclesSimulated}, .notice);},
            false => {
                if (simulationStopbool) {
                    EMresetunits();
                    try BLOCKDEV1(true);
                    try FindrunVXBOOT();
                    yield_flags = @splat(false);
                    RMEMbank1 = @splat(0);
                    RMEMbank2 = @splat(0);
                    VMEM = @splat(0);
                    SimulatethisTU = 0;
                    CyclesSimulated = 0;
                    simulatelockbool = false;
                    simulationStopbool = false;
                    LockoutCounter = 0;
                    wndwPushLog("Restarted Successfully. @ {d}", .{CyclesSimulated}, .notice);
                }
            }
        }
    }
}

fn EMGUIcoreswitcher() void {
    var buf: [64]u8 = undefined;
    if (window.inpt3.pressed(.a)) {
        if (currentcoretab != 0) currentcoretab -= 1;
    }
    if (window.inpt3.pressed(.d)) {
        if (currentcoretab + 1 < EMthreads.len) currentcoretab += 1;
    }
    const coretext = std.fmt.bufPrint(&buf, "A <[ {d} ]> D", .{currentcoretab}) catch unreachable;
    buf[coretext.len] = 0;
    const textX = window.measureText(coretext).x / 2;
    window.drawText(960-textX, 1040, coretext, GlobalTheme.textColor);
    //rl.DrawText(coretext.ptr, @divTrunc(1920, 2)-@divTrunc(rl.MeasureText(coretext.ptr, 20),2), 1080-40, 20, rl.WHITE);
}
const STRUCTEMGUICORE = struct {x: f32, y: f32, core: *ThreadUnit};
fn EMGUIcoredrawer(lock: STRUCTEMGUICORE) void {
    var buf: [64]u8 = undefined;
    var contentstext: []u8 = undefined;
    const textoffset: f32 = lock.x + 15; //repetive use
    const lastibus = lock.core.EMPREVIOUSIBUSr;
    const rect = window.rectangle3{.x = lock.x, .y = lock.y, .h = 380, .w = 570};
    contentstext = std.fmt.bufPrintSentinel(&buf, "EON ID: {d}  -  VXID: {d}  @  {d}       ", .{lock.core.EMTUID, lock.core.VXID, lock.core.VRTXpointer}, 0) catch unreachable;
 //   window.drawChamferedRect(rect, 3, .{ .r = 67, .g = 74, .b = 84, .a = 255 });
//    rl.DrawRectangleRounded(rect, 0.05, 3, rl.Color{ .r = 67, .g = 74, .b = 84, .a = 255 }); // background rect
    switch (lock.core.EMUNITLASTCYCLED) {
        true => {
            switch (lock.core.EMUNITSKIP) {
                true => {drawChamferedOutlinedRect(rect, 15, 6, .{ .r = 67, .g = 74, .b = 84, .a = 255 }, .{.r = 0xB8, .g = 0x80, .b = 0x1F, .a = 255});},
                false => {drawChamferedOutlinedRect(rect, 15, 6, .{ .r = 67, .g = 74, .b = 84, .a = 255 }, .{.r = 0xC8, .g = 0x7A, .b = 0xFF, .a = 255});}
            }
        },
        false => {drawChamferedOutlinedRect(rect, 15, 6, .{ .r = 67, .g = 74, .b = 84, .a = 255 }, .{.r = 0x3D, .g = 0x44, .b = 0x4E, .a = 255});}
    }
    const textX = window.measureText(contentstext).x;
    window.drawText(lock.x + ((620 - textX)/2), lock.y, contentstext, GlobalTheme.textColor);
//    rl.DrawTextEx(global_font, contentstext.ptr, .{.x = lock.x + (((1920-1300) - @as(f32, @floatFromInt(rl.MeasureText(contentstext.ptr, 30)))) / 2), .y = lock.y}, 30, 1, rl.WHITE); // rect title
    contentstext = std.fmt.bufPrintSentinel(&buf, "MECO: {b:0>2}r{b:0>10}", .{lock.core.COregion, lock.core.COaddr}, 0) catch unreachable;
    window.drawText(textoffset, lock.y+40, contentstext, GlobalTheme.textColor);
//    rl.DrawTextEx(global_font, contentstext.ptr, .{.x = textoffset, .y = lock.y+40}, 30, 1, rl.WHITE);
    if (lastibus < 15) {
        contentstext = std.fmt.bufPrintSentinel(&buf, "Current: {b:0>4}", .{lastibus}, 0) catch unreachable;
    } else if (lastibus == 0b11110) {
        contentstext = std.fmt.bufPrintSentinel(&buf, "Current: STOP ({X})", .{lastibus}, 0) catch unreachable;
    } else {
        contentstext = std.fmt.bufPrintSentinel(&buf, "Current: UNDF ({X})", .{lastibus}, 0) catch unreachable;
    }
    window.drawText(textoffset, lock.y+80, contentstext, GlobalTheme.textColor);
//    rl.DrawTextEx(global_font, contentstext.ptr, .{.x = textoffset, .y = lock.y+80}, 30, 1, rl.WHITE);
    var YeildTextType: [:0]u8 = undefined;
    if (lock.core.EMUNITSKIP) {
        switch (lock.core.YEILDtype) {
            0b00 => { // cycle waiting
                YeildTextType = std.fmt.bufPrintSentinel(&buf, "Status: Cycle Waiting: {d}", .{lock.core.YEILDval}, 0) catch unreachable;
            },
            0b01 => { //port waiting
                YeildTextType = std.fmt.bufPrintSentinel(&buf, "Status: Waiting on PortID: {d}", .{lock.core.YEILDval}, 0) catch unreachable;
            },
            0b10 => { //flag waiting
                if (yield_flags[@truncate(lock.core.YEILDval)] == false) {
                    YeildTextType = std.fmt.bufPrintSentinel(&buf, "Status: Waiting on FlagID: {d}", .{lock.core.YEILDval}, 0) catch unreachable;
                } else {
                    YeildTextType = std.fmt.bufPrintSentinel(&buf, "Status: Running", .{}, 0) catch unreachable;
                }
            },
            0b11 => { //XPRT waiting
                YeildTextType = std.fmt.bufPrintSentinel(&buf, "Status: Waiting for PKT", .{}, 0) catch unreachable;
            }
        }
    } else {
        YeildTextType = std.fmt.bufPrintSentinel(&buf, "Status: Running", .{}, 0) catch unreachable;
    }
    window.drawText(textoffset, lock.y+120, YeildTextType, GlobalTheme.textColor);
//    rl.DrawTextEx(global_font, YeildTextType.ptr, .{.x = textoffset, .y = lock.y+120}, 30, 1, rl.WHITE);
}

fn EMGUI() void {
    const tabs = [_][]const u8{ "[ Overview ]", "[ Core ]", "[ RMEM ]", "[ Ports ]", "[ OUTRA ]" };
    var tabwidth: i32 = 0;
    var coretabwidth: i32 = 0;

    if (window.inpt3.pressed(.right)) {
        currenttab += 1;
        if (currenttab >= tabs.len) currenttab = tabs.len - 1;
    }
    if (window.inpt3.pressed(.left)) {
        currenttab -= 1;
        if (currenttab < 0) currenttab = 0;
    }
    for (tabs) |t| {
        tabwidth += @as(i32, @intFromFloat(window.measureText(t).x)) + 20 + 10;
    }
    // remove last offsets
    tabwidth -= 10;
    coretabwidth -= 10;
    var x: i32 = @divTrunc(1920 - tabwidth, 2);

    for (tabs, 0..) |t, i| {
        const width = window.measureText(t).x + 20;

        if (i == currenttab) {
            window.drawRect(.{ .x =  @floatFromInt(x), .y = 10, .w = width, .h = 30}, .{ .r =  0x70, .g = 0x1F, .b = 0x7E, .a = 255});
//            rl.DrawRectangle(x, 10, width, 30, rl.DARKPURPLE); // btw i do go back and test the raylib branch to color pick these colors lol.
        }

        window.drawText(@as(f32, @floatFromInt(x))+10, 15, t, GlobalTheme.textColor);
//        rl.DrawText(t, x + 10, 15, 20, rl.WHITE);
        x += @as(i32,@intFromFloat(width)) + 10;
    }
}
fn EMGUItab_OVERVIEW() void {
    const coregroup3 = ((1920-1350)*3)+40;
    const startx = (1920 - coregroup3) / 2;
    var cordx: f32 = startx;
    var cordy: f32 = 50;
    for (&EMthreads) |*eon| {
        EMGUIcoredrawer(.{.x = cordx, .y = cordy, .core = eon});
        if (eon.EMTUID == 2) {
            cordx = startx;
            cordy += 1080-700 + 20;
        } else {
            cordx += 1920-1350 + 20;
        }
    }
    window.drawRect(.{ .x =  10, .y = 780, .w = 1900, .h = 290}, .{.r = 37, .g = 44, .b = 57, .a = 200});
//    rl.DrawRectangle(10, 1080-300, 1920-20, 290, rl.Color{.r = 37, .g = 44, .b = 57, .a = 200});
    window.drawLine(.{.x = 10, .y = 1080-300}, .{.x = 1920-10, .y = 1080-300}, 10, .{.r = 0x3D, .g = 0x44, .b = 0x4E, .a = 255});
//  rl.DrawLineBezier(.{.x = 10, .y = 1080-300}, .{.x = 1920-10, .y = 1080-300},10, rl.Color{.r = 0x3D, .g = 0x44, .b = 0x4E, .a = 255});
    const TimingScheme = "[Q]Reboot   |   [Z] Step   |   [X] Global Step   |   [R] AIM RunHz  |   [T] AIM 1Hz   |   [H]RunHz Mode";
    const TimingMeasured = window.measureText(TimingScheme);
    const barx: f32 = (1920/2) - TimingMeasured.x/2;
    const bary: f32 =  790;
    window.logView(&logs, .{ .x =  10, .y = 850}, .{ .x =  1910, .y = 1070}, 5, false);
    window.drawChamferedRect(.{ .x =  barx-12, .y = bary-1, .h = TimingMeasured.y+2, .w = TimingMeasured.x+24}, 10, .{.r = 27, .g = 34, .b = 47, .a = 230});
//    rl.DrawRectangleRounded(.{.x = barx-12, .y = bary-1, .height = TimingMeasured.y+2, .width = TimingMeasured.x+24}, 1, 10, rl.Color{.r = 37, .g = 44, .b = 57, .a = 230});
    window.drawText(barx, bary, TimingScheme, .{.r = 0xC8, .g = 0x7A, .b = 0xFF, .a = 255});
//    rl.DrawTextEx(global_font, TimingScheme, .{.x = barx, .y = bary}, 20, 1, rl.PURPLE);
}
fn EMGUItab_CORE() void {
    var buf: [64]u8 = undefined;
    const core = &EMthreads[@intCast(currentcoretab)];
    const LeftBoxesHeight = @divTrunc(1080, 2) - 50;
    const rect = window.rectangle3{.x = 1385,.y = 40,.w = 500,.h = 1000};
    const rowh: i32 = @divTrunc(@as(i32, 1000), 12);
    var EMSTRUCT: []u8 = undefined;
    EMGUIcoreswitcher();
    drawChamferedOutlinedRect(rect, 10, 2, .{ .r = 67, .g = 74, .b = 84, .a = 255 }, .{.r = 0x3D, .g = 0x44, .b = 0x4E, .a = 255});
//     rl.DrawRectangleRounded(rect, 0.05, 10, rl.Color{ .r = 67, .g = 74, .b = 84, .a = 255 });
//     rl.DrawRectangleRoundedLinesEx(rect, 0.05, 10, 2, rl.Color{.r = 0x3D, .g = 0x44, .b = 0x4E, .a = 255});
    for (core.VRTX, 0..) |STRUCTION, i| {
        const y = 40 + @as(i32, @intCast(i)) * rowh;
        const current = (i == core.VRTXpointer);
        if (current) {
            const rec = window.rectangle3{.x = 1385, .y = @floatFromInt(y), .w = 500, .h = @floatFromInt(rowh)};
            window.drawChamferedRect(rec, 10, .{ .r =  0x70, .g = 0x1F, .b = 0x7E, .a = 255});
//            rl.DrawRectangleRounded(rec, 0.4, 10, rl.DARKPURPLE);
        }
        if (STRUCTION.r < 15) {
            EMSTRUCT = std.fmt.bufPrint(buf[0..], "{d:0>2}: {b:0>4} {b:0>12}", .{ i, STRUCTION.r, STRUCTION.t }) catch unreachable;
        } else if (STRUCTION.r == 0b11110) {
            EMSTRUCT = std.fmt.bufPrint(buf[0..], "{d:0>2}: {s} {b:0>12}", .{ i, "STOP", STRUCTION.t }) catch unreachable;
        } else {
            EMSTRUCT = std.fmt.bufPrint(buf[0..], "{d:0>2}: {s} {b:0>12}", .{ i, "UNDF", STRUCTION.t }) catch unreachable;
        }

        buf[EMSTRUCT.len] = 0;
        const texty: f32 = @as(f32, @floatFromInt(y)) + (window.measureText(EMSTRUCT).y/3);
        window.drawText(1395, texty, EMSTRUCT, GlobalTheme.textColor);
//        rl.DrawTextEx(global_font, EMSTRUCT.ptr, .{ .x = @as(f32, @floatFromInt(vrtxboxx + 10)), .y = texty}, 44, 1, rl.WHITE);
    }
    //rl.DrawRectangle(35, 40, 500, LeftBoxesHeight, rl.Color{ .r = 67, .g = 74, .b = 84, .a = 255 });
    //rl.DrawRectangle(35, 1080 - 20 - 500 + 31, 500, LeftBoxesHeight, rl.Color{ .r = 67, .g = 74, .b = 84, .a = 255 });
    const floatLBH = @as(f32, @floatFromInt(LeftBoxesHeight));
    const varLBH = 1080 - 40 - floatLBH;
    const xpktLBH = 1080 - 20 - floatLBH/2;
    window.memView(.{ .rytex =  &core.CACHE}, .{ .x =  40, .y = 40}, .{ .x =  540, .y = floatLBH + 40}, .{ .col =  4, .row = 4}, .{}, false, &.{}) catch return;
    window.memView(.{.rytex = &core.VARS}, .{.x = 40, .y = varLBH}, .{.x = 540, .y = varLBH + floatLBH/2}, .{.col = 4, .row = 4}, .{}, false, &.{}) catch return;
    window.memView(.{.rytex = &core.XPKT}, .{.x = 40, .y = xpktLBH}, .{.x = 540, .y = xpktLBH + floatLBH/4}, .{.col = 4, .row = 2}, .{}, false, &.{}) catch return;
//     EMGUImemorytable(.{.x = 40, .y = 40, .w = 500, .h = floatLBH, .input = &core.CACHE, .col = 4, .row = 4, .vspace = 133, .hspace = 115});
//     EMGUImemorytable(.{.x = 40, .y = varLBH, .w = 500, .h = floatLBH/2, .input = &core.VARS, .col = 4, .row = 4, .vspace = 57, .hspace = 115});
//     EMGUImemorytable(.{.x = 40, .y = xpktLBH, .w = 500, .h = floatLBH/4, .input = &core.XPKT, .col = 4, .row = 2, .vspace = 57, .hspace = 115});
    window.drawText(20, 40, "C\nA\nC\nH\nE", GlobalTheme.textColor);
    window.drawText(20, varLBH, "V\nA\nR\nS", GlobalTheme.textColor);
    window.drawText(20, xpktLBH, "X\nP\nK\nT", GlobalTheme.textColor);
//     rl.DrawTextEx(global_font, "C\nA\nC\nH\nE", .{.x = 20, .y = 40}, 20, 1, rl.WHITE);
//     rl.DrawTextEx(global_font, "V\nA\nR\nS", .{.x = 20, .y = varLBH}, 20, 1, rl.WHITE);
//     rl.DrawTextEx(global_font, "X\nP\nK\nT", .{.x = 20, .y = xpktLBH}, 20, 1, rl.WHITE);
    EMGUIcoredrawer(.{.core = core, .x = (1920/2)-((1920-1350)/2), .y = 40});
}
var bank1view: u12 = 0;
var bank2view: u12 = 0;
fn EMGUIRMEM() void {
    const bank2y = @as(f32,@floatFromInt(1080))/2+20;
    window.drawText(20, 40, "B\nA\nN\nK\n1\n\n\n\n\nW\nS", GlobalTheme.textColor);
    window.drawText(20, bank2y, "B\nA\nN\nK\n2\n\n\n\n\nA\nD", GlobalTheme.textColor);
//     rl.DrawTextEx(global_font, "B\nA\nN\nK\n1\n\n\n\n\nW\nS", .{.x = 20, .y = 40}, 20, 1, rl.WHITE);
//     rl.DrawTextEx(global_font, "B\nA\nN\nK\n2\n\n\n\n\nA\nD", .{.x = 20, .y = bank2y}, 20, 1, rl.WHITE);

    if (window.inpt3.pressed(.w)) {
        if (bank1view >= 16) bank1view -= 16;
    }
    if (window.inpt3.pressed(.s)) {
        if (bank1view + 16 < 800) bank1view += 16;
    }
    if (window.inpt3.pressed(.a)) {
        if (bank2view >= 16) bank2view -= 16;
    }
    if (window.inpt3.pressed(.d)) {
        if (bank2view + 16 < 768) bank2view += 16;
    }
    window.memView(.{.rytex = &RMEMbank1, .ryaddr = bank1view}, .{.x = 40, .y = 40}, .{.x = 1240, .y = 590}, .{.col = 16, .row = 15}, .{}, false, &.{}) catch return;
    window.memView(.{.rytex = &RMEMbank2, .ryaddr = bank2view}, .{.x = 40, .y = bank2y}, .{.x = 1240, .y = bank2y + @as(f32, @floatFromInt(1080-530))}, .{.col = 16, .row = 15}, .{}, false, &.{}) catch return;
//     EMGUImemorytable(.{.x = 40, .y = 40, .w = 1200, .h = @floatFromInt(1080-530), .input = &RMEMbank1, .addr = bank1view, .col = 16, .row = 15});
//     EMGUImemorytable(.{.x = 40, .y = bank2y, .w = 1200, .h = @floatFromInt(1080-530), .input = &Storage, .addr = bank2view, .col = 16, .row = 15});
}
fn EMGUIports() void {

}


fn bytetotryte(input: []const u8) u12 {
    var outtryte: u12 = 0;
    for (input) |bit| {
        outtryte <<= 1;
        outtryte |= @intCast(bit - '0');
    }
    return outtryte;
}

fn structparse(input: []const u8) u12 {
    for (input) |bit| {
        switch (bit) {
            '1', '0' => {
                return bytetotryte(input);
            },
            else => {
                return 30;
            },
        }
    }
    return 31;
}
fn cstr(buf: []u8) [*c]const u8 {
    return @ptrCast(buf.ptr);
}
// i wanna.. kiss* myself
// i hate this reading file sheit..
fn FindrunVXBOOT() !void {
    const EMPACESTRUCTION = struct {
        p: u6,
        e: u12,
    };
    var VXBOOTED: [64]EMPACESTRUCTION = undefined;
    var rootdir: std.Io.Dir  = std.Io.Dir.cwd().openDir(IOobject, "RSMlink/", .{.iterate = true}) catch {wndwPushLog("PACE: READ ERR : {d}", .{CyclesSimulated}, .critical); return;};
    defer rootdir.close(IOobject);
    var rootiterate = rootdir.iterate();
    var buf: [128]u8 = undefined;
    while (rootiterate.next(IOobject) catch unreachable) |dirContent| {
        if (dirContent.kind != .file) continue;

        if (std.mem.endsWith(u8, dirContent.name, ".VXBOOT")) {
            const filepath = try std.fmt.bufPrint(&buf, "RSMlink/{s}", .{dirContent.name});
            var inputbuf: [1024]u8 = undefined;
            //printouts
            print("Lets hope 'RSMlink/{s}' is the right one! :3\n", .{dirContent.name});
            const vxbootraw = try dir.readFile(zd, IOobject, filepath, &inputbuf);
            var readpoin: usize = 0;
            var writepoin: usize = 0;
            var chunkpoin: u4 = 0;
            var linepoin: usize = 0;
            var linecount: usize = 0;
            var linebuffer: [16][]const u8 = undefined;
            for (0..vxbootraw.len) |i| {
                if (vxbootraw[i] == 10) {
                    const line = vxbootraw[readpoin..i];
                    linebuffer[linepoin] = line;
                    linepoin += 1;
                    readpoin = i + 1;
                    linecount += 1;
                }
            }
            var readtryte: []const u8 = undefined;
            var opcode: [2]u6 = .{0, 0};
            for (0..linecount) |r| {
                if (r % 3 == 0) {
                    readtryte = linebuffer[r];
                    opcode[0] = @intCast(bytetotryte(readtryte[0..6]));
                    opcode[1] = @intCast(bytetotryte(readtryte[6..12]));
                } else {
                    VXBOOTED[writepoin] = .{.p =opcode[chunkpoin], .e = bytetotryte(linebuffer[r])};
                    print("PACE: {b:0>6}vxb{b:0>12}\n", .{VXBOOTED[writepoin].p, VXBOOTED[writepoin].e});
                    writepoin += 1;
                    chunkpoin += 1;
                    if (chunkpoin > 1) {
                        chunkpoin = 0;
                    }
                }
            }
            for (0..VXBOOTED.len) |i| {
                const f4b: u4 = @truncate(VXBOOTED[i].e >> 8);
                const selTU: u3 = @truncate(f4b);
                const l8b: u8 = @truncate(VXBOOTED[i].e);
                switch (VXBOOTED[i].p) {
                    0b000000 => {
                        wndwPushLog("PACE: 'RSMlink/{s}' Booted :3", .{dirContent.name}, .info);
                        print("PACE: 'RSMlink/{s}' Booted :3\n", .{dirContent.name});
                        window.wndwName("RUTNEON: {s}", .{dirContent.name});
                        return;
                    },
                    0b010000 => {
                        print("{s}",.{"PACE: "});
                        RSM(&EMthreads[selTU], .{.Request = .{.VXID = @truncate(l8b)}, .MEMobject = .{}});
                    },
                    0b010001 => {EMthreads[selTU].UNITCONF = l8b;},
                    else => {
                        wndwPushLog("PACE: 'RSMlink/{s}' Booted???", .{dirContent.name}, .notice);
                        wndwPushLog("PACE: NO VXBOOT ENTRY OR EXIT FOUND. VXBOOT EXITED.", .{}, .critical);
                        print("{s}\n",.{"Invalid or No VXBOOT Exit found. Treating as VXBOOT Exit."});
                        return;
                    }
                }
            }
            break;
        }
    }
}
const RMEMobject = struct {
    RMEMbank: usize = 1,
    DataAddress: u10 = 0,
    DataValue: u10 = 0,
    DataAction: bool = false // false = read , true = write
};
const MEMobject = struct {
    DataAddress: u12 = 0,
    ReturnAddress: u12 = 0,
    DataValue: u10 = 0,
    DataAction: bool = false, // false = read , true = write
    TMUReturnHandling: bool = true, //true = writeback, false = no writeback
    VMECActive: bool = true
};
const EMSTRUCTION = struct {
    r: u5,
    t: u12,
};
pub fn GetVRTX(VXID: u5) ![12]EMSTRUCTION {
    var buf: [64]u8 = undefined;
    const VX48 = try std.fmt.bufPrint(&buf, "RSMlink/BLOCKDEVICE0/{d}.VX48", .{VXID});
    var rawvx48: [12]EMSTRUCTION = undefined;
    var inputbuffer: [208]u8 = undefined;
    var linebuffer: [16][]const u8 = undefined;
    var readpoin: usize = 0;
    var linepoin: usize = 0;
    const input = try dir.readFile(zd, IOobject, VX48, &inputbuffer);
    print("{s} {any}{s}\n", .{ "GetVRTX", VXID, ":" });
    for (0..input.len) |i| {
        if (input[i] == 10) {
            const line = input[readpoin..i];
            linebuffer[linepoin] = line;
            linepoin += 1;
            readpoin = i + 1;
        }
    }
    var writepointer: usize = 0;
    var chunkpointer: u2 = 0;
    var readtryte: []const u8 = undefined;
    var operations: [3]u5 = .{ 0, 0, 0 };
    for (0..linebuffer.len) |i| {
        switch (i) {
            0, 4, 8, 12 => {
                readtryte = linebuffer[i];
                operations[0] = @intCast(structparse(readtryte[0..4]));
                operations[1] = @intCast(structparse(readtryte[4..8]));
                operations[2] = @intCast(structparse(readtryte[8..12]));
            },
            else => {
                rawvx48[writepointer] = .{ .r = operations[chunkpointer], .t = bytetotryte(linebuffer[i]) };
                print("{b:0>4}vx{b:0>12}\n", .{ rawvx48[writepointer].r, rawvx48[writepointer].t });
                writepointer += 1;
                chunkpointer += 1;
                if (chunkpointer > 2) {
                    chunkpointer = 0;
                }
            },
        }
    }
    return rawvx48;
}
fn TYTECODERBYTE(tytes: [4]u10) [5]u8 {
    var BYTEfromTYTES: [5]u8 = undefined;
    const B1: u8 = @truncate(tytes[0]);
    const B2: u8 = @truncate(tytes[1]);
    const B3: u8 = @truncate(tytes[2]);
    const B4: u8 = @truncate(tytes[3]);
    const L1: u8 = @truncate((tytes[0] >> 2)&0b0011000000);
    const L2: u8 = @truncate((tytes[1] >> 4)&0b0000110000);
    const L3: u8 = @truncate((tytes[2] >> 6)&0b0000001100);
    const L4: u8 = @truncate((tytes[3] >> 8)&0b0000000011);
    const Finalbyte: u8 = L1 | L2 | L3 | L4;
    BYTEfromTYTES[0] = B1;
    BYTEfromTYTES[1] = B2;
    BYTEfromTYTES[2] = B3;
    BYTEfromTYTES[3] = B4;
    BYTEfromTYTES[4] = Finalbyte;
    return BYTEfromTYTES;
}
fn BYTECODERTYTE(bytes: [5]u8) [4]u10 {
    var TYTEfromBYTES: [4]u10 = undefined;
    const T1: u10 = @intCast(bytes[0]);
    const T2: u10 = @intCast(bytes[1]);
    const T3: u10 = @intCast(bytes[2]);
    const T4: u10 = @intCast(bytes[3]);
    const FB: u10 = @intCast(bytes[4]);
    const L1: u10 = (FB << 2)&0b1100000000;
    const L2: u10 = (FB << 4)&0b1100000000;
    const L3: u10 = (FB << 6)&0b1100000000;
    const L4: u10 = (FB << 8)&0b1100000000;
    TYTEfromBYTES[0] = L1 | T1;
    TYTEfromBYTES[1] = L2 | T2;
    TYTEfromBYTES[2] = L3 | T3;
    TYTEfromBYTES[3] = L4 | T4;
    return TYTEfromBYTES;
}
fn BLOCKDEV1(action: bool) !void {
    const BLOCK = dir.openFile(zd, IOobject, "RSMlink/BLOCKDEVICE1/BLOCK.bin", .{.mode = .read_write}) catch |err| blk: {
        if (err == error.FileNotFound) {
            wndwPushLog("No BLOCK.bin Found, Creating one.", .{}, .info);
            break :blk try dir.createFile(zd, IOobject, "RSMlink/BLOCKDEVICE1/BLOCK.bin", .{.read = true});
        }
        return err;
    };
    defer BLOCK.close(IOobject);
    var readstar: usize = 0;
    var writestar: usize = 0;
    switch (action) {
        true => { // write BLOCK
            while (readstar < 1024) {
                const bytes = TYTECODERBYTE(.{Storage[readstar], Storage[readstar+1], Storage[readstar+2], Storage[readstar+3]});
                readstar += 4;
                try BLOCK.writePositionalAll(IOobject, &bytes, writestar);
                writestar += 5;
            }
        },
        false => { // read BLOCK
            var inputbuf: [1280]u8 = undefined;
            const inputnum = try BLOCK.readPositionalAll(IOobject, &inputbuf, 0);
            if (inputnum != 1280) {
                wndwPushLog("STORAGE READ FAIL: {d}", .{inputnum}, .attention);
                return;
            }
            while (readstar < inputbuf.len) {
                const tytes = BYTECODERTYTE(.{inputbuf[readstar], inputbuf[readstar+1], inputbuf[readstar+2], inputbuf[readstar+3], inputbuf[readstar+4]});
                readstar += 5;
                Storage[writestar] = tytes[0];
                Storage[writestar+1] = tytes[1];
                Storage[writestar+2] = tytes[2];
                Storage[writestar+3] = tytes[3];
                writestar += 4;
            }
        }
    }
}
const RSMrequest = struct {priority: bool = false, AcceptVX: bool = false ,VXID: u5 = 0};
const RSMobject = struct {
    Request: RSMrequest,
    RSMmode: bool = false, // false = VX Fetch , true = Storage action
    MEMobject: MEMobject,
};
fn RSM(core: *ThreadUnit, lock: RSMobject) void {
    const addr: u10 = @intCast(lock.MEMobject.DataAddress & 0b001111111111);
    switch (lock.RSMmode) {
        true => {
            switch (lock.MEMobject.DataAction) {
                true => {Storage[addr] = lock.MEMobject.DataValue;},
                false => {core.TMUReturnhandle = Storage[addr];}
            }
        },
        false => {
            core.VRTX = GetVRTX(lock.Request.VXID) catch {wndwPushLog("RSM: FETCH FAIL : {d}", .{CyclesSimulated}, .critical); return;};
            core.VXID = lock.Request.VXID;
        }
    }
   // TODO
   // you better come back and finish this you PUSSYCAT cmon when your done make the requst stack using input.request.priority and use rstruction engines for GetVRTX() mkay?? ok.
}
fn VRTXEditor(core: *ThreadUnit, bit4addr: u4, DataValue: u10, action: bool) void {
    switch (action) {
        true => { //write
            switch (bit4addr) {
                0b1100, 0b1101, 0b1110, 0b1111 => {wndwPushLog("INVALID VRTX EDIT ADDR: {b:0>4}", .{bit4addr}, .warning);},
                else => {
                    const tryte: u12 = (core.VRTX[bit4addr].t&0b110000000000)|@as(u12, @intCast(DataValue));
                    core.VRTX[bit4addr].t = tryte;
                }
            }
        },
        false => { //read
            switch (bit4addr) {
                0b1100, 0b1101, 0b1110, 0b1111 => {core.TMUReturnhandle = 0;},
                else => {core.TMUReturnhandle = @truncate(core.VRTX[bit4addr].t);}
            }
        }
    }
}
fn TMU_RMEM_MUX(core: *ThreadUnit, lock:RMEMobject) void {
    const action = lock.DataAction;
    const bit4addr: u4 = @truncate(lock.DataAddress);
    switch (lock.RMEMbank) {
        1 => {
            switch(lock.DataAddress) {
                0...1023 => {if (action) {RMEMbank1[lock.DataAddress] = lock.DataValue;} else {core.TMUReturnhandle = RMEMbank1[lock.DataAddress];}}
            }
        },
        2 => {
            switch (lock.DataAddress) {
                0b0...0b1111011111 => {if (action) {RMEMbank2[lock.DataAddress] = lock.DataValue;} else {core.TMUReturnhandle = RMEMbank2[lock.DataAddress];}},
                0b1111100000...0b1111101110 => {VRTXEditor(core, bit4addr, lock.DataValue, action);},
                0b1111101111 => { // MECO LOOPBACK
                    if (action) {
                        core.COaddr = lock.DataValue;
                        core.COregion = core.COregionold;
                        EMCOvalUpdate(core,  (@as(u12, core.COregion) << 10) | (@as(u12, core.COaddr)));
                    } else {
                        core.TMUReturnhandle = core.COaddr;
                    }
                },
                0b1111110000...0b1111111111 => {if (action) {core.CACHE[bit4addr] = lock.DataValue;} else {core.TMUReturnhandle = core.CACHE[bit4addr];}},
            }
        },
        else => {return;}
    }
}
fn TMU(core: *ThreadUnit, lock: MEMobject) void {
    const channel: u2 = @truncate(lock.DataAddress >> 10);
    const addrtyte: u10 = @truncate(lock.DataAddress);
    switch (lock.DataAction) {
        true => {
            if (core.COfocus and lock.VMECActive) {
                core.VARS[core.VARaddr] = lock.DataValue;
            } else {
            switch (channel) {
                    0b00 => {RSM(core, .{.RSMmode = true, .MEMobject = .{.DataAction = true, .DataAddress = @intCast(addrtyte), .DataValue = lock.DataValue}, .Request = .{}});},
                    0b01 => {VMEM[addrtyte] = lock.DataValue;},
                    0b10 => TMU_RMEM_MUX(core, .{.DataAction = true, .RMEMbank = 1, .DataAddress = addrtyte, .DataValue = lock.DataValue}),
                    0b11 => TMU_RMEM_MUX(core, .{.DataAction = true, .RMEMbank = 2, .DataAddress = addrtyte, .DataValue = lock.DataValue})
                }
            }
        },
        false => {
            if (core.COfocus and lock.VMECActive) {
                core.TMUReturnhandle = core.VARS[core.VARaddr];
            } else {
                switch (channel) {
                    0b00 => {RSM(core, .{.RSMmode = true, .MEMobject = .{.DataAction = false, .DataAddress = @intCast(addrtyte)}, .Request = .{}});},
                    0b01 => {core.TMUReturnhandle = VMEM[addrtyte];},
                    0b10 => {TMU_RMEM_MUX(core, .{.RMEMbank = 1, .DataAddress = addrtyte});},
                    0b11 =>  {TMU_RMEM_MUX(core, .{.RMEMbank = 2, .DataAddress = addrtyte});}
                }
            }
            if (lock.TMUReturnHandling) {
                TMU(core, .{.DataAction = true, .DataAddress = lock.ReturnAddress, .DataValue = core.TMUReturnhandle, .VMECActive = false});
                core.TMUReturnhandle = 0;
            }
        }
    }
}
fn controlunit(core: *ThreadUnit) void {
    if (core.VRTXpointer == 12) {
        core.VRTXpointer = 0;
        if ((core.UNITCONF & 0b10000000) == 0b10000000) {
            wndwPushLog("VRTX LOOPED TUID={d}", .{core.EMTUID}, .notice);
        } else {
            core.VXID = (core.VXID + 1) % 31;
            RSM(core, .{.Request = .{.VXID = core.VXID}, .MEMobject = .{}});
            return;
        }
    }
    switch (core.YEILDtype) {
        0b00 => {if (core.YEILDval > 0) {core.YEILDval -= 1; core.EMUNITSKIP = true; return;}},
        0b01 => {return;}, //no port stuff exists yet
        0b10 => {if (yield_flags[@truncate(core.YEILDval)] == false) {core.EMUNITSKIP = true; return;}},
        0b11 => {if (core.YEILDval == 1) {core.EMUNITSKIP = true; return;}}
    }
    core.EMUNITSKIP = false;
    const ibus = core.VRTX[core.VRTXpointer];
    switch (ibus.r) {
        0b0000 => {NOP(core);},
        0b0001 => {WRITEGLOBAL( core, ibus.t);},
        0b0010 => {READGLOBAL( core, ibus.t);},
        0b0011 => {MECO( core, ibus.t);},
        0b0100 => {VMEC( core, ibus.t);},
        0b0101 => {XPRT(core, ibus.t);},
        0b0110 => {Arithmetic(core, ibus.t);},
        0b0111 => {CArithmetic(core, ibus.t);},
        0b1000 => {Logic(core, ibus.t);},
        0b1001 => {CLogic(core, ibus.t);},
        0b1010 => {Flag(core, ibus.t);},
        0b1011 => {CFlag(core, ibus.t);},
        0b1100 => {Jump( core, ibus.t);},
        0b1101 => {SLEEP(core, ibus.t);},
        0b1110 => {EM_UNIMP(core);},
        0b1111 => {EM_UNIMP(core);},
        0b11110 => {STOP(core);},
        else => {
            wndwPushLog("INVALID OPCODE({d}) : TUID+{d} - This shouldnt be possible.", .{ibus.r, core.EMTUID}, .notice);
        }
    }
    core.EMPREVIOUSIBUSr = ibus.r;
    core.VRTXpointer += 1;
    core.EMUNITCYCLES +=1;
}
var LastSimulated: usize = 0;
pub fn AIM(Steps: usize) void{
    for (0..Steps) |_| {
        if (simulationStopbool) break;
        EMthreads[LastSimulated].EMUNITLASTCYCLED = false;
        controlunit(&EMthreads[SimulatethisTU]);
        EMthreads[SimulatethisTU].EMUNITLASTCYCLED = true;
        if (EMthreads[SimulatethisTU].EMUNITSKIP) {LockoutCounter += 1;} else {LockoutCounter = 0;}
        LastSimulated = SimulatethisTU;
        SimulatethisTU = (SimulatethisTU + 1) % EMthreads.len;
        CyclesSimulated += 1;
    }
}
//Rutneon Instructions:
fn NOP(core: *ThreadUnit) void {
    wndwPushLog("TU[{d}] NOP", .{core.EMTUID}, .notice);
    print("TU[{d}] IS NOP-ING\n",.{core.EMTUID});
}
fn WRITEGLOBAL( core: *ThreadUnit, Operand: u12) void {
    const DataValue: u10 = @truncate(Operand);
    const bit12addr: u12 = (@as(u12, core.COregion) << 10) | (@as(u12, core.COaddr));
    TMU(core, .{.DataAction = true, .DataAddress = bit12addr, .DataValue = DataValue});
    EMCOvalUpdate(core, bit12addr);
}
fn READGLOBAL( core: *ThreadUnit, Operand: u12) void {
    const bit12addr: u12 = (@as(u12, core.COregion) << 10) | (@as(u12, core.COaddr));
    TMU(core, .{.DataAction = false, .DataAddress = Operand, .ReturnAddress = bit12addr});
    EMCOvalUpdate(core, bit12addr);
}
fn MECO( core: *ThreadUnit, Operand: u12) void {
    core.COregionold = core.COregion;
    core.COaddr = @truncate(Operand);
    core.COregion = @truncate(Operand >> 10);
    TMU(core, .{.TMUReturnHandling = false, .DataAddress = Operand, .VMECActive = false});
    core.COval = core.TMUReturnhandle;
    core.TMUReturnhandle = 0;
    core.COfocus = false;
}
fn VMEC( core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    switch (channel) {
        0b00 => {
            core.VARaddr = @truncate(Operand );
            core.COfocus = true;
            core.COval = core.VARS[core.VARaddr];
        },
        0b01 => {
            const cacheaddr: u10 = @truncate(Operand >> 4);
            const VARaddr: u4 = @truncate(Operand );
            TMU_RMEM_MUX(core, .{.RMEMbank = 2, .DataAction = true, .DataAddress = (cacheaddr | 0b1111110000), .DataValue = core.VARS[VARaddr]});
            EMCOvalUpdate(core, Operand);
        },
        else => {wndwPushLog("ERR INVALID VMEC OPT TUID={d}", .{core.EMTUID}, .attention);}
    }
}
fn XPRT(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    switch (channel) {
        0b00 => { // send pkt
            const Cstarting: u4 = @truncate(Operand >> 4);
            const Cendingu4: u4 = @truncate(Operand);
            const Cending: usize = @intCast(Cendingu4);
            if (Cending <= Cstarting) {wndwPushLog("TU: INVALID XPRT RANGE TUID={d}", .{core.EMTUID}, .critical); return;}
            if (Cending - Cstarting > 8) {wndwPushLog("TU: XPRT SIZE EXCEEDS MAX SIZE TUID= {d}", .{core.EMTUID}, .critical); return;}
            const Xending: u4 = Cendingu4 - Cstarting;
            const bus: u2 = @truncate(Operand >> 8);
            for (Cstarting..Cending+1, 0..) |CIndex, XIndex| {
                core.XPKT[XIndex] = core.CACHE[CIndex];
            }
            switch (bus) {
                0b00 => { // thread share
                    const DestinationTUID: u3 = @truncate(core.XPKT[Xending]);
                    const DestinationTU: *ThreadUnit = &EMthreads[DestinationTUID];
                    for (core.XPKT, 0..) |Data ,Xindex| {
                        DestinationTU.XPKT[Xindex] = Data;
                    }
                    if (DestinationTU.YEILDtype == 0b11) {DestinationTU.YEILDval = 0; DestinationTU.YEILDtype = 0b00;}
                },
                0b01 => { // vram share
                    var VRAMDestination: u10 = core.XPKT[Xending];
                    for (core.XPKT) |Data| {
                        VMEM[VRAMDestination] = Data;
                        VRAMDestination +%= 1;
                    }
                },
                0b10 => { // port share
                    // no port stuff exists still. TODO
                    return;
                },
                else => {return;}
            }
        },
        0b01 => { // read directly from pkt
            const XPKTaddr: u4 = @truncate(Operand);
            const CO: u12 = (@as(u12, core.COregion) << 10) | (@as(u12, core.COaddr));
            TMU(core, .{.DataAction = true, .DataAddress = CO, .DataValue = core.XPKT[XPKTaddr]});
            EMCOvalUpdate(core, CO);
        },
        0b10 => {// wait for pkt
            core.YEILDtype = 0b11;
            core.YEILDval = 1;
        },
        0b11 => {// import pkt
            var Cstarting: u4 = @truncate(Operand);
            for (core.XPKT) |Data| {
                core.CACHE[Cstarting] = Data;
                Cstarting +%= 1;
            }
        }
    }
}
fn Arithmetic(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    const tyte: u10 = @truncate(Operand);
    core.VARS[15] = EMmathMux(core, channel, tyte, core.COval);
}
fn CArithmetic(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    TMU_RMEM_MUX(core, .{.RMEMbank = 2, .DataAddress = @truncate(Operand | 0b001111110000)});
    core.VARS[15] = EMmathMux(core, channel, core.TMUReturnhandle, core.COval);
    core.TMUReturnhandle = 0;
}
fn Logic(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    const tyte: u10 = @truncate(Operand);
    core.VARS[15] = EMlogicMux(channel, tyte, core.COval);
}
fn CLogic(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    TMU_RMEM_MUX(core, .{.RMEMbank = 2, .DataAddress = @truncate(Operand | 0b001111110000)});
    core.VARS[15] = EMlogicMux(channel, core.TMUReturnhandle, core.COval);
    core.TMUReturnhandle = 0;
}
fn Flag(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    const tyte: u10 = @truncate(Operand);
    EMflagMux(core, channel, tyte, core.COval);
}
fn CFlag(core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    TMU_RMEM_MUX(core, .{.RMEMbank = 2, .DataAddress = @truncate(Operand | 0b001111110000)});
    EMflagMux(core, channel, core.TMUReturnhandle, core.COval);
    core.TMUReturnhandle = 0;
}
fn Jump( core: *ThreadUnit, Operand: u12) void {
    const channel: u2 = @truncate(Operand >> 10);
    const vxid: u5 = @truncate(Operand >> 4);
    const vxaddr: u4 = @truncate(Operand);
    switch (channel) {
        0b00 => { // LOCAL VRTX JUMP
            const G: bool = ((Operand >> 9) & 1) == 1;
            const E: bool = ((Operand >> 8) & 1) == 1;
            const L: bool = ((Operand >> 7) & 1) == 1;
            const O: bool = ((Operand >> 6) & 1) == 1;
            const C: bool = ((Operand >> 5) & 1) == 1;
            const invert: bool = ((Operand >> 4) & 1) == 1;

            var flagbool = false;

            if (G and core.FLAGS.G) flagbool = true;
            if (E and core.FLAGS.E) flagbool = true;
            if (L and core.FLAGS.L) flagbool = true;
            if (O and core.FLAGS.O) flagbool = true;
            if (C and core.FLAGS.C) flagbool = true;
            if (invert) {flagbool = !flagbool;}

            if (flagbool) {core.VRTXpointer = vxaddr;}
            return;
        },
        0b01 => { // LIVE VRTX JUMP
            core.VXID = vxid;
            RSM(core, .{.Request = .{.VXID = core.VXID, .priority = false}, .MEMobject = .{}});
            core.VRTXpointer = vxaddr;
            return;
        },
        0b10 => { //ACCEPT PREREQUESTED VRTX
            RSM(core, .{.Request = .{ .AcceptVX =  true}, .MEMobject = .{}});
            core.VRTXpointer = vxaddr;
            return;
        },
        0b11 => { //PREREQUEST VRTX
            RSM(core, .{.Request = .{.VXID = vxid, .priority = true}, .MEMobject = .{}});
            return;
        }
    }
}
fn SLEEP(core: *ThreadUnit, Operand: u12) void{
    const channel: u2 = @truncate(Operand >> 10);
    switch (channel) {
        0b00 => {core.YEILDtype = 0b00; core.YEILDval = @truncate(Operand);}, // cycle yeild
        0b01 => {core.YEILDtype = 0b01;}, // port yeild... no port stuff exists still
        0b10 => {core.YEILDtype = 0b10; core.YEILDval = @truncate(Operand);}, // flag yeild
        0b11 => { // setting flags
            const flagbool: bool = ((Operand >> 9) & 0b1) != 0;
            yield_flags[@as(u4, @truncate(Operand))] = flagbool;
        }
    }
}

fn EM_UNIMP(core: *ThreadUnit) void {
    wndwPushLog("TU[{d}]: UNIMP STRUCTION", .{core.EMTUID}, .attention);
}
fn EMCOvalUpdate(core: *ThreadUnit, bit12addr: u12) void{
    const CO: u12 = (@as(u12, core.COregion) << 10) | (@as(u12, core.COaddr));
    if (bit12addr == CO) {
        TMU(core, .{.TMUReturnHandling = false, .DataAddress = CO, .VMECActive = false});
        core.COval = core.TMUReturnhandle;
        core.TMUReturnhandle = 0;
    }
}
fn EMmathMux(core: *ThreadUnit, channel: u2, tyte0: u10, tyte1: u10) u10 {
    var Result: u10 = 0;
    switch (channel) {
        0b00 => {const mathobject = @addWithOverflow(tyte0, tyte1); core.FLAGS.C = mathobject[1] == 1; Result = mathobject[0];},
        0b01 => {const mathobject =  @subWithOverflow(tyte0, tyte1); core.FLAGS.C = mathobject[1] == 1; Result = mathobject[0];},
        0b10 => {Result = tyte0 << @intCast(tyte1);},
        0b11 => {Result = tyte0 >> @intCast(tyte1);}
    }
    if (Result == 0) {core.FLAGS.O = true;} else {core.FLAGS.O = false;}
    return Result;
}
fn EMlogicMux(channel: u2, tyte0: u10, tyte1: u10) u10 {
    switch (channel) {
        0b00 => {return tyte0 & tyte1;},
        0b01 => {return tyte0 | tyte1;},
        0b10 => {return tyte0 ^ tyte1;},
        0b11 => {return ~tyte0;}
    }
}
fn EMflagMux(core: *ThreadUnit, channel: u2, tyte0: u10, tyte1: u10) void {
    switch (channel) {
        0b00 => {if (tyte0 == tyte1) {core.FLAGS.E = true;} else {core.FLAGS.E = false;}},
        0b01 => {if (tyte0 > tyte1) {core.FLAGS.G = true;} else {core.FLAGS.G = false;}},
        0b10 => {if (tyte0 < tyte1) {core.FLAGS.L = true;} else {core.FLAGS.L = false;}},
        0b11 => {wndwPushLog("INVALID FLAG CHECK OPT TUID={d}", .{core.EMTUID}, .attention);}
    }
}
fn STOP(core: *ThreadUnit) void{
    wndwPushLog("STOP CALLED TUID={d}", .{core.EMTUID}, .warning);
    wndwPushLog("Emulated Cycles : {d}", .{CyclesSimulated}, .info);
    wndwPushLog("TU Cycles : {d}", .{core.EMUNITCYCLES}, .info);
    simulationStopbool = true;
    simulatelockbool = false;
}
fn wndwPushLog(comptime msg: []const u8, args: anytype, severity: window.LogLevel) void {
    if (logStar >= logs.len) {
        std.mem.copyForwards(window.LogEntry, logs[0..], logs[1..]);
        logStar -= 1;
    }
    const log = &logs[logStar];
    const written = std.fmt.bufPrint(&log.message,msg,args) catch unreachable;
    log.len = written.len;
    log.severity = severity;
    logStar += 1;
}
