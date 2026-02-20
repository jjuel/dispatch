# dispatch

`dispatch` is a work-in-progress HTTP library for Zig, inspired by [dropshot](https://github.com/oxidecomputer/dropshot).

The goal is an ergonomic server-side API with strong typing and straightforward request/response handling.

## Status

This project is early and API details are still changing.

Current state in `main`:
- Core server socket + HTTP head receive flow exists (`src/server.zig`).
- Request helpers exist for method/URI/headers/body/JSON parsing (`src/request.zig`).
- Generic response helper exists for status + optional JSON body (`src/response.zig`).
- Public package API is still mostly scaffolded in `src/root.zig`.
- No full router/endpoint framework yet.

## Requirements

- Zig `0.16.0-dev.2535+b5bd49460` or newer (see `build.zig.zon`).

## Build

```bash
zig build
```

Useful build steps:

```bash
zig build run
zig build test
```

Note: test/build coverage is still minimal right now.

## Package import

The package/module name is `dispatch`.

```zig
const dispatch = @import("dispatch");
```

At the moment, the package root (`src/root.zig`) only exposes placeholder/demo functions.

## Current internals

### `src/server.zig`
- `Config { host, port }`
- `Server.init(io, config)`
- `Server.accept(recv_buffer, send_buffer) -> Connection`
- `Connection.receiveHead() -> std.http.Server.Request`

### `src/request.zig`
`Request` wraps `std.http.Server.Request` and provides:
- `method()`, `uri()`, `version()`
- `contentType()`, `contentLength()`, `keepAlive()`
- `iterateHeaders()`
- `reader(buffer)`, `body(...)`, `json(..., comptime T)`
- `path()` (URI parse helper)

### `src/response.zig`
`Response(comptime T)` provides:
- `status`
- optional `body`
- `send(request, allocator)` to respond with JSON (when `body` exists) or empty body.

## Roadmap (near term)

- Expose stable public API from `src/root.zig`.
- Add endpoint/route registration model.
- Improve request body and error handling ergonomics.
- Add real tests and usage examples.
