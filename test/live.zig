const std = @import("std");
const ip2location_io = @import("ip2location_io");

test "keyless lookup" {
    var threaded: std.Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();

    var client = try ip2location_io.Client.init(std.testing.allocator, threaded.io(), .{});
    defer client.deinit();

    var result = try client.lookup("8.8.8.8", .{});
    defer result.deinit();

    try std.testing.expectEqualStrings("8.8.8.8", result.value.ip);
    try std.testing.expectEqualStrings("US", result.value.country_code.?);
    try std.testing.expectEqualStrings("Google LLC", result.value.as.?);
    try std.testing.expect(result.value.message != null);
}

test "invalid address" {
    var threaded: std.Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();

    var client = try ip2location_io.Client.init(std.testing.allocator, threaded.io(), .{});
    defer client.deinit();

    try std.testing.expectError(ip2location_io.Error.InvalidIpAddress, client.lookup("example.com", .{}));
}
