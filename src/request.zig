const std = @import("std");
const http = std.http;
const Server = std.http.Server;
const Uri = std.Uri;

pub const Request = struct {
    http_request: *Server.Request,

    pub fn method(self: @This()) http.Method {
        return self.http_request.head.method;
    }

    pub fn uri(self: @This()) []const u8 {
        return self.http_request.head.target;
    }

    pub fn version(self: @This()) http.Version {
        return self.http_request.head.version;
    }

    pub fn contentType(self: @This()) ?[]const u8 {
        return self.http_request.head.content_type;
    }

    pub fn contentLength(self: @This()) ?u64 {
        return self.http_request.head.content_length;
    }

    pub fn keepAlive(self: @This()) bool {
        return self.http_request.head.keep_alive;
    }

    pub fn iterateHeaders(self: @This()) http.HeaderIterator {
        return self.http_request.iterateHeaders();
    }

    pub fn reader(self: @This(), buffer: []u8) *std.Io.Reader {
        return self.http_request.readerExpectNone(buffer);
    }

    pub fn path(self: @This()) !Uri {
        return Uri.parse(self.http_request.head.target);
    }

    pub fn body(self: @This(), allocator: std.mem.Allocator, buffer: []u8, max_size: usize) ![]u8 {
        var body_reader = self.reader(buffer);
        return try body_reader.allocRemaining(allocator, .{ .max = max_size });
    }

    pub fn json(self: @This(), allocator: std.mem.Allocator, buffer: []u8, max_size: usize, comptime T: type) !T {
        const req_body = try self.body(allocator, buffer, max_size);
        defer allocator.free(req_body);
        return try std.json.parseFromSlice(T, allocator, req_body, .{});
    }
};
