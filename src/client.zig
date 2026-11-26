//! A client for the IP2Location.io IP geolocation API.
//!
//! Works without a key (1,000 queries per day) and with one (50,000 queries per
//! month on the Free plan). A key is sent as a Bearer token.

const std = @import("std");
const answer = @import("answer.zig");

const Allocator = std.mem.Allocator;
const Io = std.Io;

pub const Answer = answer.Answer;
pub const AsInfo = answer.AsInfo;
pub const City = answer.City;
pub const Continent = answer.Continent;
pub const Country = answer.Country;
pub const CountryLanguage = answer.CountryLanguage;
pub const Currency = answer.Currency;
pub const Geotargeting = answer.Geotargeting;
pub const Proxy = answer.Proxy;
pub const Region = answer.Region;
pub const TimeZoneInfo = answer.TimeZoneInfo;
pub const Translation = answer.Translation;

pub const default_base_url = "https://api.ip2location.io";

pub const Error = error{
    /// The API key is empty after trimming, or holds a character a key cannot.
    InvalidApiKeyFormat,
    /// The API rejected the key, or the keyless allowance is exhausted (10000).
    InvalidApiKey,
    /// The address is not an IPv4 or IPv6 address (10001).
    InvalidIpAddress,
    /// The language code is not supported (10003).
    InvalidLanguage,
    /// Translation is not in your plan (10004).
    TranslationUnavailable,
    /// The API reported an internal error (10002).
    ServerError,
    /// The API returned an error code this client does not know.
    ApiError,
    /// The API answered with a status this client does not know.
    UnexpectedStatus,
    /// The body is not the JSON this API documents.
    BadResponse,
    /// The request did not reach the API, or the connection failed.
    Network,
};

pub const Options = struct {
    /// Sent as `Authorization: Bearer <key>`. Without one, requests are keyless.
    api_key: ?[]const u8 = null,
};

/// Translation language for continent, country, region and city names.
/// Available on the Plus and Security plans only.
pub const Language = enum {
    ar,
    cs,
    da,
    de,
    en,
    es,
    et,
    fi,
    fr,
    ga,
    it,
    ja,
    ko,
    ms,
    nl,
    pt,
    ru,
    sv,
    tr,
    vi,
    zh_cn,
    zh_tw,
};

pub const CallOptions = struct {
    lang: ?Language = null,
};

/// One answer, owned by the caller. `deinit` frees the parsed strings and the
/// raw JSON.
pub const Lookup = struct {
    arena: std.heap.ArenaAllocator,
    value: Answer,
    /// The response body exactly as received.
    raw: []const u8,

    pub fn deinit(self: *Lookup) void {
        self.arena.deinit();
    }
};

pub const Client = struct {
    allocator: Allocator,
    http: std.http.Client,
    authorization: ?[]u8,

    pub fn init(allocator: Allocator, io: Io, options: Options) !Client {
        var authorization: ?[]u8 = null;
        if (options.api_key) |raw| {
            const key = std.mem.trim(u8, raw, " \t\r\n");
            if (key.len != 0) {
                for (key) |c| {
                    if (c < 0x21 or c == 0x7f) return Error.InvalidApiKeyFormat;
                }
                authorization = try std.fmt.allocPrint(allocator, "Bearer {s}", .{key});
            }
        }

        return .{
            .allocator = allocator,
            .http = .{ .allocator = allocator, .io = io },
            .authorization = authorization,
        };
    }

    pub fn deinit(self: *Client) void {
        if (self.authorization) |auth| self.allocator.free(auth);
        self.http.deinit();
    }

    /// Look up one IPv4 or IPv6 address.
    pub fn lookup(self: *Client, ip: []const u8, options: CallOptions) !Lookup {
        _ = Io.net.IpAddress.parse(ip, 0) catch return Error.InvalidIpAddress;
        return self.fetch(ip, options);
    }

    fn fetch(self: *Client, ip: []const u8, options: CallOptions) !Lookup {
        const url = try buildUrl(self.allocator, ip, options.lang);
        defer self.allocator.free(url);

        var body: std.Io.Writer.Allocating = .init(self.allocator);
        defer body.deinit();

        var header_storage: [1]std.http.Header = undefined;
        var headers: []const std.http.Header = &.{};
        if (self.authorization) |auth| {
            header_storage[0] = .{ .name = "authorization", .value = auth };
            headers = &header_storage;
        }

        const response = self.http.fetch(.{
            .location = .{ .url = url },
            .response_writer = &body.writer,
            .extra_headers = headers,
        }) catch {
            return Error.Network;
        };

        const status: u16 = @intFromEnum(response.status);
        if (response.status == .ok) {
            return parseLookup(self.allocator, body.written()) catch {
                return Error.BadResponse;
            };
        }
        return apiError(status, body.written());
    }
};

fn buildUrl(allocator: Allocator, ip: []const u8, lang: ?Language) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(allocator);
    errdefer out.deinit();
    try out.writer.print("{s}/?format=json", .{default_base_url});
    try out.writer.print("&ip={s}", .{ip});
    if (lang) |value| try out.writer.print("&lang={s}", .{languageCode(value)});
    return out.toOwnedSlice();
}

fn languageCode(lang: Language) []const u8 {
    return switch (lang) {
        .zh_cn => "zh-cn",
        .zh_tw => "zh-tw",
        else => @tagName(lang),
    };
}

fn parseLookup(allocator: Allocator, body: []const u8) !Lookup {
    var arena: std.heap.ArenaAllocator = .init(allocator);
    errdefer arena.deinit();

    const raw = try arena.allocator().dupe(u8, body);
    const value = try std.json.parseFromSliceLeaky(Answer, arena.allocator(), raw, .{
        .ignore_unknown_fields = true,
    });
    return .{ .arena = arena, .value = value, .raw = raw };
}

const ErrorBody = struct {
    @"error": struct {
        error_code: u32,
    },
};

fn apiError(status: u16, body: []const u8) Error {
    var code: ?u32 = null;

    var buffer: [4096]u8 = undefined;
    var fba: std.heap.FixedBufferAllocator = .init(&buffer);
    if (std.json.parseFromSliceLeaky(ErrorBody, fba.allocator(), body, .{
        .ignore_unknown_fields = true,
    })) |parsed| {
        code = parsed.@"error".error_code;
    } else |_| {}

    if (code) |value| {
        return switch (value) {
            10000 => Error.InvalidApiKey,
            10001 => Error.InvalidIpAddress,
            10002 => Error.ServerError,
            10003 => Error.InvalidLanguage,
            10004 => Error.TranslationUnavailable,
            else => Error.ApiError,
        };
    }
    return switch (status) {
        400 => Error.UnexpectedStatus,
        401 => Error.InvalidApiKey,
        500 => Error.ServerError,
        else => Error.UnexpectedStatus,
    };
}

test "url building" {
    const a = std.testing.allocator;

    const full = try buildUrl(a, "2001:4860:4860::8888", .zh_cn);
    defer a.free(full);
    try std.testing.expectEqualStrings(
        "https://api.ip2location.io/?format=json&ip=2001:4860:4860::8888&lang=zh-cn",
        full,
    );
}

test "api key handling" {
    var threaded: Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();

    var keyed = try Client.init(std.testing.allocator, threaded.io(), .{ .api_key = "  abc123\n" });
    defer keyed.deinit();
    try std.testing.expectEqualStrings("Bearer abc123", keyed.authorization.?);

    var keyless = try Client.init(std.testing.allocator, threaded.io(), .{ .api_key = "   " });
    defer keyless.deinit();
    try std.testing.expect(keyless.authorization == null);

    try std.testing.expectError(
        Error.InvalidApiKeyFormat,
        Client.init(std.testing.allocator, threaded.io(), .{ .api_key = "abc 123" }),
    );
}

test "answer parsing" {
    const body =
        \\{
        \\  "ip": "8.8.8.8",
        \\  "country_code": "US",
        \\  "country_name": "United States of America",
        \\  "region_name": "California",
        \\  "city_name": "Mountain View",
        \\  "latitude": 37.38605,
        \\  "longitude": -122.08385,
        \\  "zip_code": "94035",
        \\  "time_zone": "-07:00",
        \\  "asn": "15169",
        \\  "as": "Google LLC",
        \\  "is_proxy": false,
        \\  "fraud_score": 0,
        \\  "as_info": {
        \\    "as_number": "15169",
        \\    "as_name": "Google LLC",
        \\    "as_domain": "google.com",
        \\    "as_usage_type": "DCH",
        \\    "as_cidr": "8.8.8.0/24"
        \\  },
        \\  "proxy": {
        \\    "last_seen": 13,
        \\    "proxy_type": "DCH",
        \\    "is_data_center": true,
        \\    "is_vpn": false
        \\  },
        \\  "country": {
        \\    "name": "United States of America",
        \\    "alpha3_code": "USA",
        \\    "numeric_code": 840
        \\  },
        \\  "time_zone_info": {
        \\    "olson": "America/Los_Angeles",
        \\    "gmt_offset": -28800,
        \\    "is_dst": false
        \\  }
        \\}
    ;

    var result = try parseLookup(std.testing.allocator, body);
    defer result.deinit();

    try std.testing.expectEqualStrings("8.8.8.8", result.value.ip);
    try std.testing.expectEqualStrings("US", result.value.country_code.?);
    try std.testing.expect(result.value.latitude.? > 37.3);
    try std.testing.expectEqualStrings("15169", result.value.asn.?);
    try std.testing.expectEqualStrings("Google LLC", result.value.as.?);
    try std.testing.expectEqual(false, result.value.is_proxy.?);
    try std.testing.expectEqualStrings("8.8.8.0/24", result.value.as_info.?.as_cidr.?);
    try std.testing.expectEqual(@as(u32, 13), result.value.proxy.?.last_seen.?);
    try std.testing.expectEqual(true, result.value.proxy.?.is_data_center.?);
    try std.testing.expectEqual(@as(u32, 840), result.value.country.?.numeric_code.?);
    try std.testing.expectEqual(@as(i32, -28800), result.value.time_zone_info.?.gmt_offset.?);
    try std.testing.expect(result.value.message == null);
}

test "api error mapping" {
    try std.testing.expectEqual(
        Error.InvalidApiKey,
        apiError(401, "{\"error\":{\"error_code\":10000,\"error_message\":\"Invalid API key.\"}}"),
    );
    try std.testing.expectEqual(
        Error.InvalidIpAddress,
        apiError(400, "{\"error\":{\"error_code\":10001,\"error_message\":\"Invalid IP address.\"}}"),
    );
    try std.testing.expectEqual(Error.UnexpectedStatus, apiError(418, "not json"));
}
