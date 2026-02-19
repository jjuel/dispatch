const std = @import("std");
const mem = std.mem;
const Io = std.Io;
const Server = @import("server.zig").Server;
const Request = @import("request.zig");
const Response = @import("response.zig");

const dispatch = @import("dispatch");

pub fn main() !void {
    // const allocator = init.arena.allocator();
    // const io = init.io;
    // TODO: Update server and request to use std.http.Server then call from here.
}
