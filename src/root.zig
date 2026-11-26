//! Zig client for the [IP2Location.io](https://www.ip2location.io) IP
//! geolocation API.
//!
//! Keyless access needs no signup and answers 1,000 queries per day. An API key
//! raises that to 50,000 queries per month on the Free plan.
//!
//! ```zig
//! var client = try ip2location_io.Client.init(gpa, io, .{});
//! defer client.deinit();
//!
//! var result = try client.lookup("8.8.8.8", .{});
//! defer result.deinit();
//! std.debug.print("{s} {s}\n", .{ result.value.country_code.?, result.value.city_name.? });
//! ```
//!
//! With a key:
//!
//! ```zig
//! var client = try ip2location_io.Client.init(gpa, io, .{ .api_key = key });
//! ```
//!
//! Everything a `Lookup` returns is owned by its arena; call `deinit` when done.

pub const Client = @import("client.zig").Client;
pub const Options = @import("client.zig").Options;
pub const CallOptions = @import("client.zig").CallOptions;
pub const Error = @import("client.zig").Error;
pub const Language = @import("client.zig").Language;
pub const Lookup = @import("client.zig").Lookup;
pub const default_base_url = @import("client.zig").default_base_url;

pub const Answer = @import("answer.zig").Answer;
pub const AsInfo = @import("answer.zig").AsInfo;
pub const City = @import("answer.zig").City;
pub const Continent = @import("answer.zig").Continent;
pub const Country = @import("answer.zig").Country;
pub const CountryLanguage = @import("answer.zig").CountryLanguage;
pub const Currency = @import("answer.zig").Currency;
pub const Geotargeting = @import("answer.zig").Geotargeting;
pub const Proxy = @import("answer.zig").Proxy;
pub const Region = @import("answer.zig").Region;
pub const TimeZoneInfo = @import("answer.zig").TimeZoneInfo;
pub const Translation = @import("answer.zig").Translation;

test {
    _ = @import("client.zig");
}
