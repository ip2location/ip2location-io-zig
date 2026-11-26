//!     zig build example
//!     ./zig-out/bin/lookup 8.8.8.8
//!     ./zig-out/bin/lookup 8.8.8.8 YOUR_API_KEY

const std = @import("std");
const ip2location_io = @import("ip2location_io");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        std.debug.print("usage: {s} IP [API_KEY]\n", .{args[0]});
        return error.MissingArguments;
    }

    const key: ?[]const u8 = if (args.len > 2) args[2] else null;

    var client = try ip2location_io.Client.init(init.gpa, init.io, .{ .api_key = key });
    defer client.deinit();

    var result = try client.lookup(args[1], .{});
    defer result.deinit();

    const a = result.value;
    std.debug.print("ip        {s}\n", .{a.ip});
    std.debug.print("country   {s} {s}\n", .{ a.country_code orelse "-", a.country_name orelse "-" });
    std.debug.print("region    {s}\n", .{a.region_name orelse "-"});
    std.debug.print("city      {s} {s}\n", .{ a.city_name orelse "-", a.zip_code orelse "" });
    if (a.latitude) |v| std.debug.print("latitude  {d}\n", .{v});
    if (a.longitude) |v| std.debug.print("longitude {d}\n", .{v});
    std.debug.print("asn       {s} {s}\n", .{ a.asn orelse "-", a.as orelse "" });
    std.debug.print("isp       {s}\n", .{a.isp orelse "-"});
    if (a.is_proxy) |v| std.debug.print("is_proxy  {}\n", .{v});
    if (a.proxy) |p| {
        std.debug.print("proxy     {s} {s}\n", .{ p.proxy_type orelse "-", p.provider orelse "" });
    }
    if (a.fraud_score) |v| std.debug.print("fraud     {d}\n", .{v});
    if (a.message) |v| std.debug.print("message   {s}\n", .{v});
}
