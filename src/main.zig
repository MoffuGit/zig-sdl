const sdl3 = @import("sdl3");
const std = @import("std");

const fps = 60;
const screen_width = 640;
const screen_height = 480;

const Context = struct {
    window: sdl3.video.Window,
    renderer: sdl3.render.Renderer,
    device: sdl3.gpu.Device,
    delta_time: f32 = 0,
};

pub fn init() !Context {
    const device = try sdl3.gpu.Device.init(.{ .msl = true }, true, null);
    errdefer device.deinit();

    const window = try sdl3.video.Window.init("Hello SDL3", screen_width, screen_height, .{});
    errdefer window.deinit();

    const renderer = try sdl3.render.Renderer.init(window, null);
    errdefer renderer.deinit();

    try device.claimWindow(window);

    return Context{ .window = window, .renderer = renderer, .device = device };
}

pub fn quit(ctx: Context) void {
    ctx.device.releaseWindow(ctx.window);
    ctx.renderer.deinit();
    ctx.window.deinit();
    ctx.device.deinit();
}

const shader_bin = @embedFile("shader.metal");

const Vertex = struct {
    position: @Vector(3, f32),
    color: @Vector(4, f32),
};

pub fn main() !void {
    defer sdl3.shutdown();

    const init_flags = sdl3.InitFlags{ .video = true };
    try sdl3.init(init_flags);
    defer sdl3.quit(init_flags);

    const ctx = try init();
    defer quit(ctx);

    var fps_capper = sdl3.extras.FramerateCapper(f64){ .mode = .{ .limited = fps } };
    var total_elapsed_time: f64 = 0.0;

    //TRIANGLE
    // const vertices = [_]Vertex{ Vertex{ .position = .{
    //     0.0, 0.5, 0.0,
    // }, .color = .{
    //     1.0, 0.0, 0.0, 1.0,
    // } }, Vertex{ .position = .{
    //     -0.5, -0.5, 0.0,
    // }, .color = .{
    //     0.0, 1.0, 0.0, 1.0,
    // } }, Vertex{ .position = .{
    //     0.5, -0.5, 0.0,
    // }, .color = .{
    //     0.0, 0.0, 1.0, 1.0,
    // } } };

    //SQUARE
    // const vertices = [_]Vertex{
    //     Vertex{ .position = .{
    //         -0.5, 0.5, 0.0,
    //     }, .color = .{
    //         1.0, 0.0, 0.0, 1.0,
    //     } },
    //     Vertex{ .position = .{
    //         0.5, 0.5, 0.0,
    //     }, .color = .{
    //         0.0, 1.0, 0.0, 1.0,
    //     } },
    //     Vertex{ .position = .{
    //         -0.5, -0.5, 0.0,
    //     }, .color = .{
    //         0.0, 0.0, 1.0, 1.0,
    //     } },
    //     Vertex{ .position = .{
    //         0.5, -0.5, 0.0,
    //     }, .color = .{
    //         1.0, 1.0, 1.0, 1.0,
    //     } },
    // };

    const vertices = [_]Vertex{
        Vertex{ .position = .{ 0.0, 0.0, 0.0 }, .color = .{ 1.0, 1.0, 1.0, 1.0 } },
        // Top
        Vertex{ .position = .{ -0.2, 0.8, 0.0 }, .color = .{ 0.0, 1.0, 0.0, 1.0 } },
        Vertex{ .position = .{ 0.2, 0.8, 0.0 }, .color = .{ 0.0, 0.0, 1.0, 1.0 } },
        Vertex{ .position = .{ 0.0, 0.8, 0.0 }, .color = .{ 0.0, 1.0, 1.0, 1.0 } },
        Vertex{ .position = .{ 0.0, 1.0, 0.0 }, .color = .{ 1.0, 0.0, 0.0, 1.0 } },
        // Bottom
        Vertex{ .position = .{ -0.2, -0.8, 0.0 }, .color = .{ 0.0, 0.0, 1.0, 1.0 } },
        Vertex{ .position = .{ 0.2, -0.8, 0.0 }, .color = .{ 0.0, 1.0, 0.0, 1.0 } },
        Vertex{ .position = .{ 0.0, -0.8, 0.0 }, .color = .{ 0.0, 1.0, 1.0, 1.0 } },
        Vertex{ .position = .{ 0.0, -1.0, 0.0 }, .color = .{ 1.0, 0.0, 0.0, 1.0 } },
        // Left
        Vertex{ .position = .{ -0.8, -0.2, 0.0 }, .color = .{ 0.0, 1.0, 0.0, 1.0 } },
        Vertex{ .position = .{ -0.8, 0.2, 0.0 }, .color = .{ 0.0, 0.0, 1.0, 1.0 } },
        Vertex{ .position = .{ -0.8, 0.0, 0.0 }, .color = .{ 0.0, 1.0, 1.0, 1.0 } },
        Vertex{ .position = .{ -1.0, 0.0, 0.0 }, .color = .{ 1.0, 0.0, 0.0, 1.0 } },
        // Right
        Vertex{ .position = .{ 0.8, -0.2, 0.0 }, .color = .{ 0.0, 0.0, 1.0, 1.0 } },
        Vertex{ .position = .{ 0.8, 0.2, 0.0 }, .color = .{ 0.0, 1.0, 0.0, 1.0 } },
        Vertex{ .position = .{ 0.8, 0.0, 0.0 }, .color = .{ 0.0, 1.0, 1.0, 1.0 } },
        Vertex{ .position = .{ 1.0, 0.0, 0.0 }, .color = .{ 1.0, 0.0, 0.0, 1.0 } },
    };

    const indices = [_]u32{
        // Top
        0,  1,  3,
        0,  3,  2,
        3,  1,  4,
        3,  4,  2,
        // Bottom
        0,  5,  7,
        0,  7,  6,
        7,  5,  8,
        7,  8,  6,
        // Left
        0,  9,  11,
        0,  11, 10,
        11, 9,  12,
        11, 12, 10,
        // Right
        0,  13, 15,
        0,  15, 14,
        15, 13, 16,
        15, 16, 14,
    };

    const vertices_size = @sizeOf(@TypeOf(vertices));

    const buffer_info = sdl3.gpu.BufferCreateInfo{
        .size = vertices_size,
        .usage = .{ .vertex = true },
    };
    const vertex_buffer = try ctx.device.createBuffer(buffer_info);
    defer ctx.device.releaseBuffer(vertex_buffer);

    const transfer_info = sdl3.gpu.TransferBufferCreateInfo{ .size = vertices_size, .usage = .upload };

    const transfer_buffer = try ctx.device.createTransferBuffer(transfer_info);
    defer ctx.device.releaseTransferBuffer(transfer_buffer);

    const transfer_buffer_mapped = @as(*@TypeOf(vertices), @ptrCast(@alignCast(try ctx.device.mapTransferBuffer(transfer_buffer, false))));
    transfer_buffer_mapped.* = vertices;
    ctx.device.unmapTransferBuffer(transfer_buffer);

    const indices_info = sdl3.gpu.BufferCreateInfo{
        .size = @sizeOf(@TypeOf(indices)),
        .usage = .{ .index = true },
    };

    const indices_buffer = try ctx.device.createBuffer(indices_info);
    defer ctx.device.releaseBuffer(indices_buffer);
    const indices_tranfers_info = sdl3.gpu.TransferBufferCreateInfo{ .size = @sizeOf(@TypeOf(indices)), .usage = .upload };

    const indices_transfer_buffer = try ctx.device.createTransferBuffer(indices_tranfers_info);
    defer ctx.device.releaseTransferBuffer(indices_transfer_buffer);

    const indices_transfer_buffer_mapped = @as(*@TypeOf(indices), @ptrCast(@alignCast(try ctx.device.mapTransferBuffer(indices_transfer_buffer, false))));
    indices_transfer_buffer_mapped.* = indices;
    ctx.device.unmapTransferBuffer(indices_transfer_buffer);

    const upload_cmd_buf = try ctx.device.acquireCommandBuffer();
    const copy_pass = upload_cmd_buf.beginCopyPass();
    copy_pass.uploadToBuffer(.{ .transfer_buffer = transfer_buffer, .offset = 0 }, .{ .buffer = vertex_buffer, .offset = 0, .size = vertices_size }, false);
    copy_pass.uploadToBuffer(.{ .transfer_buffer = indices_transfer_buffer, .offset = 0 }, .{ .buffer = indices_buffer, .offset = 0, .size = @sizeOf(@TypeOf(indices)) }, false);
    copy_pass.end();
    try upload_cmd_buf.submit();

    const vertex_shader_info = sdl3.gpu.ShaderCreateInfo{
        .code = shader_bin,
        .entry_point = "vertexShader",
        .format = .{ .msl = true },
        .stage = .vertex,
        .num_samplers = 0,
        .num_storage_buffers = 0,
        .num_storage_textures = 0,
        .num_uniform_buffers = 0,
    };

    const vertex_shader = try ctx.device.createShader(vertex_shader_info);
    defer ctx.device.releaseShader(vertex_shader);

    const fragment_shader_info = sdl3.gpu.ShaderCreateInfo{
        .code = shader_bin,
        .entry_point = "fragmentShader",
        .format = .{ .msl = true },
        .stage = .fragment,
        .num_samplers = 0,
        .num_storage_buffers = 0,
        .num_storage_textures = 0,
        .num_uniform_buffers = 0,
    };

    const fragment_shader = try ctx.device.createShader(fragment_shader_info);
    defer ctx.device.releaseShader(fragment_shader);

    const vertex_buffer_descriptor = [_]sdl3.gpu.VertexBufferDescription{sdl3.gpu.VertexBufferDescription{
        .slot = 0,
        .input_rate = .vertex,
        .instance_step_rate = 0,
        .pitch = @sizeOf(Vertex),
    }};

    const vertex_buffer_attributes = [_]sdl3.gpu.VertexAttribute{
        sdl3.gpu.VertexAttribute{
            .buffer_slot = 0,
            .location = 0,
            .format = .f32x3,
            .offset = 0,
        },
        sdl3.gpu.VertexAttribute{
            .buffer_slot = 0,
            .location = 1,
            .format = .f32x4,
            .offset = @sizeOf(f32) * 4,
        },
    };

    const blend = sdl3.gpu.ColorTargetBlendState{
        .enable_blend = true,
        .color_blend = .add,
        .alpha_blend = .add,
        .source_color = .src_alpha,
        .destination_color = .one_minus_src_alpha,
        .source_alpha = .src_alpha,
        .destination_alpha = .one_minus_src_alpha,
    };

    const color_target_description = [_]sdl3.gpu.ColorTargetDescription{sdl3.gpu.ColorTargetDescription{ .format = ctx.device.getSwapchainTextureFormat(ctx.window), .blend_state = blend }};

    const pipeline_info = sdl3.gpu.GraphicsPipelineCreateInfo{ .vertex_shader = vertex_shader, .fragment_shader = fragment_shader, .primitive_type = .triangle_list, .target_info = sdl3.gpu.GraphicsPipelineTargetInfo{ .color_target_descriptions = &color_target_description }, .vertex_input_state = .{ .vertex_attributes = &vertex_buffer_attributes, .vertex_buffer_descriptions = &vertex_buffer_descriptor } };

    const pipeline = try ctx.device.createGraphicsPipeline(pipeline_info);
    defer ctx.device.releaseGraphicsPipeline(pipeline);

    while (true) {
        const dt = fps_capper.delay();
        total_elapsed_time += dt;

        const command_buffer = try ctx.device.acquireCommandBuffer();
        const swapchain_texture = try command_buffer.acquireSwapchainTexture(ctx.window);

        if (swapchain_texture.texture == null) {
            try command_buffer.submit();
            continue;
        }

        const color_target = [_]sdl3.gpu.ColorTargetInfo{sdl3.gpu.ColorTargetInfo{ .clear_color = .{
            .r = 240.0,
            .b = 240.0,
            .g = 240.0,
            .a = 250.0,
        }, .load = .clear, .store = .store, .texture = swapchain_texture.texture.? }};

        const render_pass = command_buffer.beginRenderPass(&color_target, null);

        render_pass.bindGraphicsPipeline(pipeline);

        const buffer_bind = [_]sdl3.gpu.BufferBinding{sdl3.gpu.BufferBinding{ .buffer = vertex_buffer, .offset = 0 }};
        const indices_buffer_bind = sdl3.gpu.BufferBinding{ .buffer = indices_buffer, .offset = 0 };

        render_pass.bindVertexBuffers(0, &buffer_bind);
        render_pass.bindIndexBuffer(indices_buffer_bind, .indices_32bit);

        render_pass.drawIndexedPrimitives(indices.len, 1, 0, 0, 0);

        render_pass.end();
        try command_buffer.submit();

        // Event logic.
        if (sdl3.events.poll()) |event|
            switch (event) {
                .quit => break,
                .terminating => break,
                else => {},
            };
    }
}
