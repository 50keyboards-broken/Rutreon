const std = @import("std");
const SDL3 = @import("SDL3.zig");
const SDL_ttf = @import("SDL3_ttf.zig");
const confwndw3 = @import("wndwConf.zig");
pub const inpt3 = @import("inpt3.zig");


pub const vec2 = struct {x: f32 = 0, y: f32 = 0};
pub const cVec2 = struct {x:c_int, y:c_int};
pub const rectangle3 = SDL3.SDL_FRect;
pub const Color = SDL3.SDL_Color;
pub var wndwSpacing: f32 = 5;
pub var wndwSpacingModifier: f32 = 10;
pub const Theme = struct {
    accentLight: Color,
    accentDark: Color,
    accentXtra: Color,

    background: Color,
    textColor: Color,
    invertedTextColor: Color,
};

var window: ?*SDL3.SDL_Window = null;
var windowSize: cVec2 = undefined;
var windowScale: vec2 = .{.x = 1, .y = 1}; // DO NOT LEAVE THIS 0.
var vRes: cVec2 = undefined;
var ren: *SDL3.SDL_Renderer = undefined;
var textEngine: ?*SDL_ttf.TTF_TextEngine = null;
var font: *SDL_ttf.TTF_Font = undefined;
var allocator: std.mem.Allocator = undefined;
var accentTheme3: Theme = undefined;

var masterText: ?*SDL_ttf.TTF_Text = null;
pub fn init(Allocator: std.mem.Allocator, AccentTheme: Theme, vResolution: cVec2, fs3: ?[]const u8) void {
    allocator = Allocator;
    accentTheme3 = AccentTheme;
    vRes = vResolution;
    if (fs3) |fs| confwndw3.setFS(fs, allocator) catch {
        std.debug.print("RTsim: confwndw3 setFS failed", .{});
        return;
    };
    std.debug.print("🥥\n", .{}); //the fucking thing wont work unless i print this. i dont know why. but the tf2 gods have a mark on me.
    //window shhhittt
    if (!SDL3.SDL_Init(SDL3.SDL_INIT_VIDEO)) {
        std.debug.print("RTsim: SDL_Init failed: {s}\n",.{SDL3.SDL_GetError()});
        return;
    }
    window = SDL3.SDL_CreateWindow("RTsim: Empty", 1280, 720, SDL3.SDL_WINDOW_RESIZABLE | SDL3.SDL_WINDOW_HIGH_PIXEL_DENSITY);
    if (window == null) {
        std.debug.print("RTsim: SDL_CreateWindow failed: {s}\n", .{SDL3.SDL_GetError()});
        SDL3.SDL_Quit();
        return;
    }
    if (!SDL3.SDL_SetWindowAspectRatio(window,1.8,2)) {
        std.debug.print("RTsim: Aspect ratio restriction failed: {s}\n",.{SDL3.SDL_GetError()});
    }
    ren = SDL3.SDL_CreateRenderer(window, null) orelse {
        std.debug.print("RTsim: Renderer creation failed: {s}\n", .{SDL3.SDL_GetError()});
        SDL3.SDL_DestroyWindow(window);
        window = null;
        SDL3.SDL_Quit();
        return;
    };
    if (!SDL3.SDL_SetRenderLogicalPresentation(ren,vResolution.x,vResolution.y,SDL3.SDL_LOGICAL_PRESENTATION_STRETCH)) {
        std.debug.print("RTsim: Logical presentation failed: {s}\n", .{SDL3.SDL_GetError()});
    }
    if (!SDL3.SDL_SetRenderVSync(ren, 1)) {
        std.debug.print("RTsim: VSync unavailable: {s}\n", .{SDL3.SDL_GetError()});
    } else {
        std.debug.print("RTsim: VSync enabled! :3\n", .{});
    }
    var vsync: c_int = 0;
    if (SDL3.SDL_GetRenderVSync(ren, &vsync)) {
        std.debug.print("RTsim: VSync interval: {d}\n", .{vsync});
    }

    const icon = SDL3.SDL_LoadSurface(confwndw3.icon_path);
    if (icon != null) {
        _ = SDL3.SDL_SetWindowIcon(window, icon);
        SDL3.SDL_DestroySurface(icon);
    } else {
        std.debug.print("RTsim: Icon loading failed: {s}\n", .{SDL3.SDL_GetError()});
    }

    //font shhiiittt
    if (!SDL_ttf.TTF_Init()) {
        std.debug.print("RTsim: SDL_ttf initialization failed: {s}\n", .{SDL3.SDL_GetError()});
        return;
    }
    textEngine = SDL_ttf.TTF_CreateRendererTextEngine(ren);
    if (textEngine == null) {
        std.debug.print("RTsim: SDL_ttf Text engine creation failed\n", .{});
        return;
    }
    font = SDL_ttf.TTF_OpenFont(confwndw3.font_path, confwndw3.font_size) orelse {
        std.debug.print("RTsim: Font loading failed\n", .{});
        return;
    };

    SDL_ttf.TTF_SetFontHinting(font, SDL_ttf.TTF_GetFontHinting(font));
    masterText = SDL_ttf.TTF_CreateText(textEngine.?,font,"",0);
    if (masterText == null) {
        std.debug.print("RTsim: Master text creation failed: {s}\n",.{SDL3.SDL_GetError()});
        return;
    }
    accentTheme3.invertedTextColor = .{
        .r = 255 - accentTheme3.textColor.r,
        .g = 255 - accentTheme3.textColor.g,
        .b = 255 - accentTheme3.textColor.b,
        .a = accentTheme3.textColor.a,
    };
    std.debug.print("RTsim: Window created! :3\n", .{});
    if (!inpt3.init(window, Allocator)) {
        std.debug.print("RTsim: inpt3 INIT failed :(\n", .{});
    }
}

pub fn wndwAlive() bool {
    return !inpt3.wndw3Close;
}

pub fn render() void {
    updateTime();
    _ = SDL3.SDL_GetRenderOutputSize(ren, &windowSize.x, &windowSize.y);
    windowScale = .{
        .x = @as(f32, @floatFromInt(windowSize.x)) / @as(f32, @floatFromInt(vRes.x)),
        .y = @as(f32, @floatFromInt(windowSize.y)) / @as(f32, @floatFromInt(vRes.y)),
    };
    _ = SDL3.SDL_SetRenderDrawColor(ren, accentTheme3.background.r, accentTheme3.background.g, accentTheme3.background.b, accentTheme3.background.a);

    _ = SDL3.SDL_RenderPresent(ren);
    _ = SDL3.SDL_RenderClear(ren);
}

pub fn wndwKill() void {
    memView3text.deinit(allocator);
    if (masterText) |mastatexta| {
        SDL_ttf.TTF_DestroyText(mastatexta);
        masterText = null;
    }
    SDL_ttf.TTF_CloseFont(font);

    if (textEngine) |engine| {
        SDL_ttf.TTF_DestroyRendererTextEngine(engine);
        textEngine = null;
    }
    SDL_ttf.TTF_Quit();

    SDL3.SDL_DestroyRenderer(ren);

    if (window) |wnd| {
        SDL3.SDL_DestroyWindow(wnd);
        window = null;
    }
    if (confwndw3.fsInitialized) {
        allocator.free(confwndw3.font_path);
        allocator.free(confwndw3.icon_path);
    }
    SDL3.SDL_Quit();
}

pub fn wndwName(comptime fmt: []const u8, args: anytype) void {
    const dow = window orelse return;
    const name = std.fmt.allocPrintSentinel(allocator, fmt, args, 0) catch return;
    defer allocator.free(name);
    _ = SDL3.SDL_SetWindowTitle(dow, name.ptr);
}

var frameTime: f64 = 0;
var deltaTime: f64 = 0;
var lastFrameTime: u64 = 0;
fn updateTime() void {
    const now = SDL3.SDL_GetPerformanceCounter();
    const frequency = SDL3.SDL_GetPerformanceFrequency();

    if (lastFrameTime == 0) {
        lastFrameTime = now;
        return;
    }

    deltaTime = @as(f64, @floatFromInt(now - lastFrameTime)) / @as(f64, @floatFromInt(frequency));

    lastFrameTime = now;
    frameTime += deltaTime;
}

pub fn getTime() f64 {
    return frameTime;
}

pub fn getDeltaTime() f64 {
    return deltaTime;
}

//SDL specific tools

fn overrideType(comptime override: ?type, comptime default: type) type {
    return override orelse default;
}

fn toFColor(color: Color) SDL3.SDL_FColor {
    return .{
        .a = @as(f32, @floatFromInt(color.a)) / 255.0,
        .r = @as(f32, @floatFromInt(color.r)) / 255.0,
        .g = @as(f32, @floatFromInt(color.g)) / 255.0,
        .b = @as(f32, @floatFromInt(color.b)) / 255.0,
    };
}

pub fn drawChamferedRect(rect: rectangle3, corner: f32, color: Color) void {
    if (corner <= 0) std.debug.print("you should just use a normal rect.. but.. okay.. thanks..\n", .{});

    const x = rect.x;
    const y = rect.y;
    const r = rect.x + rect.w;
    const b = rect.y + rect.h;
    const c = @min(corner, @min(rect.w, rect.h) / 2);
    const FColor = toFColor(color);
    const vertices = [_]SDL3.SDL_Vertex{
        .{ .position = .{ .x = x + c, .y = y }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 }}, // 0 top-left
        .{ .position = .{ .x = r - c, .y = y }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 1 top-right
        .{ .position = .{ .x = r, .y = y + c }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 2 right-top
        .{ .position = .{ .x = r, .y = b - c }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 3 right-bottom
        .{ .position = .{ .x = r - c, .y = b }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 4 bottom-right
        .{ .position = .{ .x = x + c, .y = b }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 5 bottom-left
        .{ .position = .{ .x = x, .y = b - c }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 6 left-bottom
        .{ .position = .{ .x = x, .y = y + c }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // 7 left-top
    };
    const indices = [_]c_int{
        0, 7, 5,
        7, 6, 5,
        0, 5, 4,
        0, 1, 4,
        1, 2, 4,
        2, 3, 4,
    };
    _ = SDL3.SDL_RenderGeometry(ren, null, &vertices, vertices.len, &indices, indices.len);
}

pub fn drawHexRect(rect: rectangle3, color: Color) void {
    const halfH = rect.h / 2;
    const FColor = toFColor(color);
    const vertices = [_]SDL3.SDL_Vertex{
        .{ .position = .{ .x = rect.x + halfH, .y = rect.y }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // Top-left
        .{ .position = .{ .x = rect.x + rect.w - halfH, .y = rect.y }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // Top-right
        .{ .position = .{ .x = rect.x + rect.w, .y = rect.y + halfH }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // Right-middle
        .{ .position = .{ .x = rect.x + rect.w - halfH, .y = rect.y + rect.h }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // Bottom-right
        .{ .position = .{ .x = rect.x + halfH, .y = rect.y + rect.h }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // Bottom-left
        .{ .position = .{ .x = rect.x, .y = rect.y + halfH }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } }, // Left-middle
    };
    const indices = [_]c_int{
        0, 1, 2,
        0, 2, 5,
        2, 3, 4,
        2, 4, 5,
    };
    _ = SDL3.SDL_RenderGeometry(ren, null, &vertices, vertices.len, &indices, indices.len);
}

pub fn drawRect(rect: rectangle3, color: Color) void {
    _ = SDL3.SDL_SetRenderDrawColor(ren,color.r,color.g,color.b,color.a);
    _ = SDL3.SDL_RenderFillRect(ren, &rect);
}

pub fn drawRectGradient(rect:rectangle3, ColoTL: Color, ColoTR: Color, ColoBL: Color, ColoBR: Color) void {
    const vertices = [_]SDL3.SDL_Vertex{
        .{ .position = .{ .x = rect.x, .y = rect.y }, .color = toFColor(ColoTL), .tex_coord = .{ .x = 0, .y = 0 } },// Top-left
        .{ .position = .{ .x = rect.x + rect.w, .y = rect.y }, .color = toFColor(ColoTR), .tex_coord = .{ .x = 0, .y = 0 } },// Top-right
        .{ .position = .{ .x = rect.x, .y = rect.y + rect.h }, .color = toFColor(ColoBL), .tex_coord = .{ .x = 0, .y = 0 } },// Bottom-left
        .{ .position = .{ .x = rect.x + rect.w, .y = rect.y + rect.h }, .color = toFColor(ColoBR), .tex_coord = .{ .x = 0, .y = 0 } },// Bottom-right
    };
    const indices = [_]c_int{
        0, 1, 2,
        1, 3, 2,
    };
    _ = SDL3.SDL_RenderGeometry(ren,null,&vertices,vertices.len,&indices,indices.len);
}

pub fn drawLine(start: vec2, end: vec2, thickness: f32, color: Color) void {
    if (thickness <= 0) @panic("'really now. a line with no thickness?' WNDW3 @ drawLine : Thickness is 0");
    const half = thickness / 2;
    const dx = end.x - start.x;
    const dy = end.y - start.y;
    const length = @sqrt(dx * dx + dy * dy);
    if (length == 0) return;
    //purpurpurdicular directions
    const px = -dy / length;
    const py = dx / length;
    const ox = px * half;
    const oy = py * half;
    const FColor = toFColor(color);
    const vertices = [_]SDL3.SDL_Vertex{
        .{ .position = .{ .x = start.x + ox, .y = start.y + oy }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } },
        .{ .position = .{ .x = end.x + ox, .y = end.y + oy }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } },
        .{ .position = .{ .x = end.x - ox, .y = end.y - oy }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } },
        .{ .position = .{ .x = start.x - ox, .y = start.y - oy }, .color = FColor, .tex_coord = .{ .x = 0, .y = 0 } },
    };
    const indices = [_]c_int{
        0, 1, 2,
        0, 2, 3,
    };
    _ = SDL3.SDL_RenderGeometry(ren, null, &vertices, vertices.len, &indices, indices.len);
}

///Font cachinggggg :P
var lastFontSize: f32 = 0;
pub fn drawText(x: f32, y: f32, text: []const u8, color: Color) void {
    //lets convert the two positions into... real ones
    const pos1: vec2 = .{
        .x = @round(x * windowScale.x),
        .y = @round(y * windowScale.y)
    };
    const fontScale = @min(windowScale.x, windowScale.y);
    const realFontSize: f32 = @floor(@as(f32, @floatFromInt(confwndw3.font_size)) * fontScale);
    if (realFontSize != lastFontSize) {
        _ = SDL_ttf.TTF_SetFontSize(font, realFontSize);
        lastFontSize = realFontSize;
    }
    //lets draw!
    const textObj = masterText orelse return;
    if (!SDL_ttf.TTF_SetTextString(textObj, text.ptr, text.len)) return;
    _ = SDL_ttf.TTF_SetTextColor(textObj, color.r, color.g, color.b, color.a);

    _ = SDL3.SDL_SetRenderLogicalPresentation(ren, 0, 0, SDL3.SDL_LOGICAL_PRESENTATION_DISABLED);
    _ = SDL_ttf.TTF_DrawRendererText(textObj, pos1.x, pos1.y);
    _ = SDL3.SDL_SetRenderLogicalPresentation(ren, vRes.x, vRes.y, SDL3.SDL_LOGICAL_PRESENTATION_STRETCH);
}

 pub fn measureText(text: []const u8) vec2 {
     var xw: c_int = 0;
     var yh: c_int = 0;
     if (!SDL_ttf.TTF_GetStringSize(font, text.ptr, text.len, &xw, &yh)) return .{ .x =  0, .y = 0};
     return .{
         .x =  @as(f32, @floatFromInt(xw)) / windowScale.x,
         .y = @as(f32, @floatFromInt(yh)) / windowScale.y
    };
}

//emulator specific calls below
//memView comptime stuff:
pub const FyaddrHex = (@typeInfo(overrideType(confwndw3.fyaddrOverride, u24)).int.bits + 3) / 4;

const RytexBits = @typeInfo(overrideType(confwndw3.rytexOverride, u22)).int.bits;
const FytexBits = @typeInfo(overrideType(confwndw3.fytexOverride, u24)).int.bits;
pub const RytexHex = (RytexBits + 3) / 4;
pub const FytexHex = (FytexBits + 3) / 4;

//memView header data:
pub const grid = struct {row: f32 = 0, col: f32 = 0};
pub const pointlight = struct {addr: usize = 0, color: Color};
pub const MemViewMemory = struct {
    ryaddr: overrideType(confwndw3.ryaddrOverride, u24) = 0,
    fyaddr: overrideType(confwndw3.fyaddrOverride, u24) = 0,
    rytex: ?[]const overrideType(confwndw3.rytexOverride, u22) = null,
    fytex: ?[]const overrideType(confwndw3.fytexOverride, u24) = null
};
var memView3text: std.ArrayList(u8) = .empty;
pub fn memView(mem: MemViewMemory, pos0: vec2, pos1: vec2, Rygrid: grid, Fygrid: grid, Fybin: bool, Pointers: []const pointlight) !void {
    const RyPresent = mem.rytex != null;
    const FyPresent = mem.fytex != null;
    if (!RyPresent and !FyPresent) @panic("'Bro why are you giving me this?' WNDW3 @ memView : Missing mem.");
    defer memView3text.clearRetainingCapacity();

    const modeFytex = FyPresent and !RyPresent;
    const modeRytex = RyPresent and !FyPresent;
    var focusedgrid: grid = undefined;
    var focusedaddr: usize = 0;
    var cellCount: usize = undefined;
    if (modeFytex) {
        focusedgrid = Fygrid;
        focusedaddr = mem.fyaddr;
        switch (Fybin) {
            false => {
                for (mem.fytex.?) |fytex| {
                    {
                        const fmt = comptime std.fmt.comptimePrint("{{X:0>{d}}}",.{FytexHex}); // look mom! im comptiming stuff!
                        const formatted = try allocator.print(fmt, .{fytex});
                        defer allocator.free(formatted);
                        try memView3text.appendSlice(allocator, formatted);
                    }
                }
                cellCount = memView3text.items.len / FytexHex;
            },
            true => {
                for (mem.fytex.?) |fytex| {
                    {
                        const fmt = comptime std.fmt.comptimePrint("{{b:0>{d}}}",.{FytexBits}); // look mom! im comptiming stuff!
                        const formatted = try allocator.print(fmt, .{fytex});
                        defer allocator.free(formatted);
                        try memView3text.appendSlice(allocator, formatted);
                    }
                }
                cellCount = memView3text.items.len / FytexBits;
            }
        }
    } else if (modeRytex) {
        focusedgrid = Rygrid;
        focusedaddr = mem.ryaddr;
        for (mem.rytex.?) |rytex| {
            {
                const fmt = comptime std.fmt.comptimePrint("{{X:0>{d}}}",.{RytexHex}); // look mom! im comptiming stuff!
                const formatted = try allocator.print(fmt, .{rytex});
                defer allocator.free(formatted);
                try memView3text.appendSlice(allocator, formatted);
            }
        }
        cellCount = memView3text.items.len / RytexHex;
    } else {
        @panic("literally how did this go off?");
    }
    //dimentions.. and stuff
    if (pos1.x <= pos0.x or pos1.y <= pos0.y or focusedgrid.col <= 0 or focusedgrid.row <= 0) {@panic("wtf is this.");} // remove this when everything is set up. as i only allow the origin in the top left.
    const sectorX = pos1.x - pos0.x;
    const sectorY = pos1.y - pos0.y;
    const focusCwidth = (sectorX - (focusedgrid.col) * wndwSpacing) / (focusedgrid.col+1);
    const focusCheight = (sectorY - (focusedgrid.row-1) * wndwSpacing) / focusedgrid.row;
    var p0x = pos0.x;
    var p0y = pos0.y;

    // drawing stuff

    var addry: f32 = p0y;
    for (0..@as(usize, @intFromFloat(focusedgrid.row))) |offset| {
        const rect: SDL3.SDL_FRect = .{.x = p0x, .y = addry, .w = focusCwidth, .h = focusCheight};
        drawChamferedRect(rect, 10, accentTheme3.accentLight);
        const fmt = comptime std.fmt.comptimePrint("{{X:0>{d}}}",.{FyaddrHex}); // look mom! im comptiming stuff!
        const hexaddr = try allocator.print(fmt, .{focusedaddr + offset * @as(usize, @intFromFloat(focusedgrid.col))});
        defer allocator.free(hexaddr);

        const textpos2 = measureText(hexaddr);
        const textX = rect.x + (rect.w - textpos2.x) / 2;
        const textY = rect.y + (rect.h - textpos2.y) / 2;

        drawText(textX, textY, hexaddr, accentTheme3.textColor);
        addry += focusCheight + wndwSpacing;
    }
    const returnp0x = p0x + focusCwidth + wndwSpacing;
    p0x = returnp0x;
    const charsPerCell: usize = if (modeFytex and Fybin) FytexBits else RytexHex;
    var charRange: usize = 0;
    var currentCol: f32 = 0;
    var currentRow: f32 = 0;
    for (0..cellCount) |_| {
        const rect: SDL3.SDL_FRect = .{.x = p0x, .y = p0y, .w = focusCwidth, .h = focusCheight};
        var cellColor: Color = accentTheme3.accentDark;
        var totalR: u64 = 0;
        var totalG: u64 = 0;
        var totalB: u64 = 0;
        var totalA: u64 = 0;
        for (Pointers) |illuminate| { //brrr pointer color blending
            if (illuminate.addr == focusedaddr) {
                const a: u64 = illuminate.color.a;

                totalR += @as(u64, illuminate.color.r) * a;
                totalG += @as(u64, illuminate.color.g) * a;
                totalB += @as(u64, illuminate.color.b) * a;
                totalA += a;
            }
        }
        focusedaddr += 1;
        if (totalA > 0) {
            cellColor = .{
                .r = @intCast(totalR / totalA),
                .g = @intCast(totalG / totalA),
                .b = @intCast(totalB / totalA),
                .a = 255,
            };
        }
        drawChamferedRect(rect, 7, cellColor);
        const value: []const u8 =  memView3text.items[charRange..charRange+charsPerCell];
        charRange += charsPerCell;
        const textpos2 = measureText(value);
        const textX = rect.x + (rect.w - textpos2.x) / 2;
        const textY = rect.y + (rect.h - textpos2.y) / 2;
        drawText(textX, textY, value, accentTheme3.textColor);
        if (currentCol == focusedgrid.col-1) {
            currentRow += 1;
            p0x = returnp0x;
            p0y += focusCheight + wndwSpacing;
            currentCol = 0;
        } else {
            currentCol += 1;
            p0x += focusCwidth + wndwSpacing;
        }
        if (currentRow == focusedgrid.row) break;
    }
}

pub const LogLevel = enum(u8) {
    info = 0,// accentLight
    notice = 1,// accentExtra
    warning = 2,// yellow
    attention = 3,// orange
    critical = 4// red
};
pub const LogEntry = struct {
    message: [256]u8 = @splat(0),
    len: usize = 0,
    severity: LogLevel = .info
};
pub const LogViewLogs = []const LogEntry;
pub fn logView(logs: LogViewLogs, pos0: vec2, pos1: vec2, entries: usize, userect: bool) void {
    if (logs.len == 0) return;
    if (entries == 0) @panic("'what,' WNDW3 @ logView : Entries cannot be or be below 0.");
    const spacing = wndwSpacing + wndwSpacingModifier;
    const sectorX = pos1.x - pos0.x;
    const sectorY = pos1.y - pos0.y;
    const floatingEntires: f32 = @as(f32, @floatFromInt(entries));
    const severityrectH: f32 = (sectorY - (floatingEntires-1) * spacing) / floatingEntires;
    var focusedcolor: Color = undefined;
    var focusedSeverity:  []const u8 = "Empty";
    var currentY: f32 = pos0.y;
    var currentEntry: usize = 0;
    if (userect) drawRect(.{ .x =  pos0.x, .y = pos0.y, .w = sectorX, .h = sectorY}, .{.r = 37, .g = 44, .b = 57, .a = 200});
    for (logs) |log| { // TODO: implement text wrapping eventually... someday.
        if (log.message[0] == 0) continue;
        switch (log.severity) {
            .info => {
                focusedcolor = accentTheme3.accentLight;
                focusedSeverity = "Info";
            },
            .notice => {
                focusedcolor = accentTheme3.accentXtra;
                focusedSeverity = "Notice";
            },
            .warning => {
                focusedcolor = .{.r =  0xE8, .g = 0xC6, .b = 0x6A, .a = 255};
                focusedSeverity = "Warning";
            },
            .attention  => {
                focusedcolor = .{.r = 0xE8, .g = 0x95, .b = 0x55, .a = 255};
                focusedSeverity = "Attention";
            },
            .critical  => {
                focusedcolor = .{.r = 0xE3, .g = 0x6B, .b = 0x78, .a = 255};
                focusedSeverity = "Critical";
            }
        }
        const measuredSevVec2 = measureText(focusedSeverity);
        const severityrectW: f32 = measuredSevVec2.x + spacing + 30; //30 is the hex cutoff correction
        const severityrect: rectangle3 = .{ .x =  pos0.x, .y = currentY, .w = severityrectW, .h = severityrectH};
        drawHexRect(severityrect, focusedcolor);
        const textX = severityrect.x + (severityrect.w - measuredSevVec2.x) / 2;
        const textY = severityrect.y + (severityrect.h - measuredSevVec2.y) / 2;
        const logX= severityrect.x + severityrect.w + spacing;
        drawText(textX, textY, focusedSeverity, accentTheme3.invertedTextColor);
        drawText(logX, textY, log.message[0..log.len], accentTheme3.textColor);
        currentY += severityrectH + spacing;
        currentEntry += 1;
        if (currentEntry == entries) break;
    }
}
