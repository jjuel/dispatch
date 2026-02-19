const std = @import("std");
const mem = std.mem;
const Server = std.http.Server;
const Io = std.Io;

pub fn Response(comptime T: type) type {
    return struct {
        status: std.http.Status,
        body: ?T = null,

        pub fn send(self: @This(), request: *Server.Request, allocator: mem.Allocator) !void {
            if (self.body) |b| {
                var buf = Io.Writer.Allocating.init(allocator);
                defer buf.deinit();
                var json_writer = std.json.Stringify{ .writer = &buf.writer, .options = .{} };
                try json_writer.write(b);
                const body_str = buf.writer.buffered();

                try request.respond(body_str, .{
                    .status = self.status,
                    .extra_headers = &.{
                        .{ .name = "Content-Type", .value = "application/json" },
                    },
                });
            } else {
                try request.respond("", .{ .status = self.status });
            }
        }
    };
}
