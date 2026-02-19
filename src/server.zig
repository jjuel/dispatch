const std = @import("std");
const Io = std.Io;
const Socket = Io.net.Socket;
const Protocol = Io.net.Protocol;
const http = std.http;

pub const Config = struct {
    host: []const u8,
    port: u16,
};

pub const Server = struct {
    config: Config,
    io: Io,
    listener: Io.net.Server,

    pub fn init(io: Io, config: Config) !Server {
        const addr = try Io.net.IpAddress.parseIp4(config.host, config.port);
        const listener = try addr.listen(io, .{
            .mode = Socket.Mode.stream,
            .protocol = Protocol.tcp,
        });

        return .{
            .config = config,
            .io = io,
            .listener = listener,
        };
    }

    pub fn deinit(self: *Server) void {
        self.listener.deinit(self.io);
    }

    pub fn accept(self: *Server, recv_buffer: []u8, send_buffer: []u8) !Connection {
        const stream = try self.listener.accept(self.io);
        var reader = stream.reader(self.io, recv_buffer);
        var writer = stream.writer(self.io, send_buffer);

        return .{
            .http_server = http.Server.init(&reader.interface, &writer.interface),
            .reader = reader,
            .writer = writer,
        };
    }
};

pub const Connection = struct {
    http_server: http.Server,
    reader: Io.net.Stream.Reader,
    writer: Io.net.Stream.Writer,

    pub fn receiveHead(self: *Connection) !http.Server.Request {
        return try self.http_server.receiveHead();
    }
};
