const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("usockets", .{});

    const usockets = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    usockets.addCSourceFiles(.{
        .root = upstream.path("src"),
        .language = .c,
        .flags = &.{
            "-std=c11",
            "-DLIBUS_NO_SSL",
        },
        .files = &.{
            "bsd.c",
            "context.c",
            "loop.c",
            "socket.c",
            "udp.c",
            "quic.c", // todo

            // event loops
            "eventing/epoll_kqueue.c",
            "eventing/libuv.c", // todo
            "eventing/gcd.c", // todo
        },
    });
    usockets.addIncludePath(upstream.path("src"));

    const usockets_lib = b.addLibrary(.{
        .name = "usockets",
        .root_module = usockets,
    });
    usockets_lib.installHeader(upstream.path("src/libusockets.h"), "libusockets.h");
    b.installArtifact(usockets_lib);
}
