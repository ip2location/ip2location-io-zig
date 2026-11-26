# Quickstart

## Dependencies

This module queries the IP2Location.io API. An API key is optional: keyless requests are limited to 1,000 queries per day. You may sign up for a free API key at <https://www.ip2location.io/pricing> to raise the allowance.

This package requires Zig 0.16.0 and network access to `api.ip2location.io`. It has no third-party dependencies.

## Installation

Install the package using the command below:

``` sh
zig fetch --save git+https://github.com/ip2location/ip2location-io-zig
```

Then add the module in `build.zig`:

``` zig
const ip2location_io = b.dependency("ip2location_io", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("ip2location_io", ip2location_io.module("ip2location_io"));
```

## Sample Codes

### Lookup IP Address Geolocation Data

You can make a geolocation data lookup for an IP address without an API key as below:

``` zig
const std = @import("std");
const ip2location_io = @import("ip2location_io");

pub fn main(init: std.process.Init) !void {
    var client = try ip2location_io.Client.init(init.gpa, init.io, .{});
    defer client.deinit();

    var result = try client.lookup("8.8.8.8", .{});
    defer result.deinit();

    std.debug.print("{s} {s} {s}\n", .{
        result.value.country_code orelse "N/A",
        result.value.region_name orelse "N/A",
        result.value.city_name orelse "N/A",
    });
}
```

### Lookup IP Address Geolocation Data with an API Key

You can make a geolocation data lookup with an API key as below:

``` zig
var client = try ip2location_io.Client.init(init.gpa, init.io, .{ .api_key = "YOUR_API_KEY" });
defer client.deinit();
```

The key is sent as `Authorization: Bearer <key>`, so it stays out of URLs and logs.

### Request Translated Location Names

You can request translated continent, country, region and city names using the `lang` option. This is available on the Plus and Security plans only.

``` zig
var result = try client.lookup("8.8.8.8", .{ .lang = .ja });
defer result.deinit();

if (result.value.country.?.translation) |t| {
    std.debug.print("{s}\n", .{t.value orelse "N/A"});
}
```

### Inspect Available Proxy Indicators

Security signals depend on your plan. Check whether the nested `proxy` object exists before reading its fields.

``` zig
var result = try client.lookup("8.8.8.8", .{});
defer result.deinit();

if (result.value.proxy) |proxy| {
    std.debug.print("VPN: {}\n", .{proxy.is_vpn orelse false});
    std.debug.print("Tor: {}\n", .{proxy.is_tor orelse false});
} else {
    std.debug.print("Proxy details unavailable for this response.\n", .{});
}
```
