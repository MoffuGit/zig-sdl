const sdl3 = @import("sdl3");
const std = @import("std");

const fps = 60;
const screen_width = 640;
const screen_height = 480;

const Context = struct {
    window: sdl3.video.Window,
    renderer: sdl3.render.Renderer,
    delta_time: f32 = 0,
};

pub fn init() !Context {
    const window = try sdl3.video.Window.init("Hello SDL3", screen_width, screen_height, .{});

    const renderer = try sdl3.render.Renderer.init(window, null);

    return Context{ .window = window, .renderer = renderer };
}

pub fn quit(ctx: Context) void {
    ctx.window.deinit();
    ctx.renderer.deinit();
}

pub fn main() !void {
    defer sdl3.shutdown();

    const init_flags = sdl3.InitFlags{ .video = true };
    try sdl3.init(init_flags);
    defer sdl3.quit(init_flags);

    const ctx = try init();
    defer quit(ctx);

    var fps_capper = sdl3.extras.FramerateCapper(f64){ .mode = .{ .limited = fps } };
    var total_elapsed_time: f64 = 0.0;

    while (true) {
        const dt = fps_capper.delay();
        total_elapsed_time += dt;

        const now: f64 = total_elapsed_time;
        const red: f32 = @floatCast(0.5 + 0.5 * @sin(now));
        const green: f32 = @floatCast(0.5 + 0.5 * @sin(now + std.math.pi * 2.0 / 3.0));
        const blue: f32 = @floatCast(0.5 + 0.5 * @sin(now + std.math.pi * 4.0 / 3.0));

        try ctx.renderer.setDrawColorFloat(sdl3.pixels.FColor{ .r = red, .g = green, .b = blue, .a = sdl3.pixels.alpha_opaque_float });

        try ctx.renderer.clear();

        try ctx.renderer.present();

        // Event logic.
        if (sdl3.events.poll()) |event|
            switch (event) {
                .quit => break,
                .terminating => break,
                else => {},
            };
    }
}
