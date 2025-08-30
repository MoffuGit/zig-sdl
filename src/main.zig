const sdl3 = @import("sdl3");
const std = @import("std");

const fps = 60;
const screen_width = 640;
const screen_height = 480;

const Context = struct {
    device: sdl3.gpu.Device,
    window: sdl3.video.Window,
    delta_time: f32 = 0,
};

const PositionColorVertex = packed struct {
    position: @Vector(3, f32),
    color: @Vector(4, u8),
};

pub fn init() !Context {
    //Initial gpu setup
    const device = try sdl3.gpu.Device.init(.{ .metal_lib = true }, false, null);
    errdefer device.deinit();

    // Initial window setup.
    const window = try sdl3.video.Window.init("Hello SDL3", screen_width, screen_height, .{});
    errdefer window.deinit();

    try device.claimWindow(window);
    return Context{ .device = device, .window = window };
}

pub fn quit(ctx: Context) void {
    ctx.device.releaseWindow(ctx.window);
    ctx.window.deinit();
    ctx.device.deinit();
}

var vertex_buffer: sdl3.gpu.Buffer = undefined;

pub fn main() !void {
    defer sdl3.shutdown();

    // Initialize SDL with subsystems you need here.
    const init_flags = sdl3.InitFlags{ .video = true };
    try sdl3.init(init_flags);
    defer sdl3.quit(init_flags);

    const ctx = try init();
    defer quit(ctx);

    const vertex_data = [_]PositionColorVertex{ .{ .position = .{ -1, -1, 0 }, .color = .{ 255, 0, 0, 255 } }, .{ .position = .{ 1, -1, 0 }, .color = .{ 0, 255, 0, 255 } }, .{ .position = .{ 0, 1, 0 }, .color = .{ 0, 0, 255, 255 } } };
    const vertex_data_size: u32 = @intCast(@sizeOf(@TypeOf(vertex_data)));

    vertex_buffer = try ctx.device.createBuffer(.{ .usage = .{ .vertex = true }, .size = vertex_data_size });
    errdefer ctx.device.releaseBuffer(vertex_buffer);

    const transfer_buffer = try ctx.device.createTransferBuffer(.{ .usage = .upload, .size = vertex_data_size });
    defer ctx.device.releaseTransferBuffer(transfer_buffer);

    const transfer_buffer_mapped = @as(*@TypeOf(vertex_data), @ptrCast(@alignCast(try ctx.device.mapTransferBuffer(transfer_buffer, false))));
    transfer_buffer_mapped.* = vertex_data;
    ctx.device.unmapTransferBuffer(transfer_buffer);

    const upload_cmd_buf = try ctx.device.acquireCommandBuffer();
    const copy_pass = upload_cmd_buf.beginCopyPass();
    copy_pass.uploadToBuffer(.{ .transfer_buffer = transfer_buffer, .offset = 0 }, .{ .buffer = vertex_buffer, .offset = 0, .size = vertex_data_size }, false);
    copy_pass.end();
    try upload_cmd_buf.submit();

    // Useful for limiting the FPS and getting the delta time.
    var fps_capper = sdl3.extras.FramerateCapper(f32){ .mode = .{ .limited = fps } };

    while (true) {

        // Delay to limit the FPS, returned delta time not needed.
        const dt = fps_capper.delay();
        _ = dt;

        // Update logic.
        const surface = try ctx.window.getSurface();
        try surface.fillRect(null, surface.mapRgb(128, 30, 255));
        try ctx.window.updateSurface();

        // Event logic.
        if (sdl3.events.poll()) |event|
            switch (event) {
                .quit => break,
                .terminating => break,
                else => {},
            };
    }
}
