# IP2Location.io Zig SDK — IP Geolocation

**IP2Location.io Zig SDK** is a Zig package for retrieving **IPv4 and IPv6 geolocation, network and IP intelligence data** through the [IP2Location.io API](https://www.ip2location.io/). It works without an API key, and accepts a key to raise the query allowance and unlock the fields your plan carries. Use `Client.lookup` to integrate IP intelligence into Zig applications without building HTTP requests manually.

**Quick links:** [Get an API key](https://www.ip2location.io/pricing) · [Developer documentation](https://ip2location-io-zig.readthedocs.io/en/latest/index.html) · [API reference](https://ip2location-io-zig.readthedocs.io/en/latest/code.html) · [GitHub repository](https://github.com/ip2location/ip2location-io-zig)

## Features

- **IPv4 and IPv6 geolocation:** Retrieve available country, region, district, city, coordinates, postal-code and time-zone information.
- **Network and ASN information:** Look up ASN, autonomous system name and domain, ISP, associated domains, connection and usage type, and related data where included in your plan.
- **Time zone and localization data:** Access time zone and available daylight saving information; request translated continent, country, region and city names on Plus and Security plans.
- **Proxy and security signals:** Check available proxy, VPN, Tor, data center, web crawler, AI crawler and other indicators, including the fraud score where provided by your plan.
- **Additional IP intelligence:** Access available mobile operator (MCC/MNC), mobile brand, country metadata, weather and elevation data, address type and advertising category fields.
- **Keyless and keyed access:** Query without an API key at 1,000 requests per day, or use a key for a higher allowance and the fields your plan carries.

> **Plan availability:** Fields and security signals vary by API plan and queried IP address. Optional fields may be absent or have no value. See [plan details](https://www.ip2location.io/pricing) and the [Zig API response field reference](https://ip2location-io-zig.readthedocs.io/en/latest/code.html).

## SDK types

The [Zig SDK API reference](https://ip2location-io-zig.readthedocs.io/en/latest/code.html) documents these types:

| Type | Description |
| --- | --- |
| [`Client`](https://ip2location-io-zig.readthedocs.io/en/latest/code.html#client-class) | Performs IPv4 and IPv6 geolocation lookups, keyless or with an API key. |
| [`CallOptions`](https://ip2location-io-zig.readthedocs.io/en/latest/code.html#calloptions) | Holds per-call settings: a translation language. |
| [`Lookup`](https://ip2location-io-zig.readthedocs.io/en/latest/code.html#lookup) | Owns one parsed response and its raw JSON; call `deinit` when done. |
| [`Answer`](https://ip2location-io-zig.readthedocs.io/en/latest/code.html#answer-fields) | The response fields, one optional member per field. |

## API access and query limits

IP2Location.io offers keyless IP geolocation requests and a Free plan with an API key:

| API service | Keyless (no API key) | Free plan (with API key) |
| --- | --- | --- |
| IP Geolocation API | **1,000 queries/day** | **50,000 queries/month** |

- **Keyless access:** No registration is required for keyless IP geolocation requests. The quota resets daily at **00:00 UTC**, and keyless responses carry an informational `message` field.
- **Free plan:** Register for a free API key to use the monthly allowance above.
- **Attribution:** Keyless and Free-plan usage requires attribution; follow the [pricing page](https://www.ip2location.io/pricing) for the applicable requirements.
- **Paid plans:** Refer to the [pricing page](https://www.ip2location.io/pricing) for current paid-plan query limits, features and pricing.

For keyless requests, authentication and rate limiting, see the [IP Geolocation REST API documentation](https://www.ip2location.io/ip2location-documentation).

## Requirements

- Zig **0.16.0**.
- Network access to `api.ip2location.io`.
- An [IP2Location.io API key](https://www.ip2location.io/pricing) only if you want more than the keyless allowance; keyless use needs no registration.

The package has no third-party dependencies. TLS is handled by Zig's standard library.

## Installation

```sh
zig fetch --save git+https://github.com/ip2location/ip2location-io-zig
```

Then add the module in `build.zig`:

```zig
const ip2location_io = b.dependency("ip2location_io", .{ .target = target, .optimize = optimize });
exe.root_module.addImport("ip2location_io", ip2location_io.module("ip2location_io"));
```

Keep your API key in your environment or deployment configuration rather than in source code, and pass it to `Client.init`. A keyless client omits it.

## Quickstart: IP geolocation lookup

```zig
const std = @import("std");
const ip2location_io = @import("ip2location_io");

pub fn main(init: std.process.Init) !void {
    var client = try ip2location_io.Client.init(init.gpa, init.io, .{});
    defer client.deinit();

    var result = try client.lookup("8.8.8.8", .{});
    defer result.deinit();

    std.debug.print("Country: {s}\n", .{result.value.country_name orelse "N/A"});
    std.debug.print("City: {s}\n", .{result.value.city_name orelse "N/A"});
    std.debug.print("ASN: {s}\n", .{result.value.asn orelse "N/A"});
}
```

To use a key, pass it at initialization:

```zig
var client = try ip2location_io.Client.init(init.gpa, init.io, .{ .api_key = api_key });
defer client.deinit();
```

A key is sent as `Authorization: Bearer <key>`, which keeps it out of URLs, logs and browser history. A key of blanks alone is treated as no key. A key holding any other whitespace or control character is refused with `error.InvalidApiKeyFormat` before anything leaves the client.

`zig build example` builds `zig-out/bin/lookup`, which takes an address and an optional API key:

```sh
./zig-out/bin/lookup 8.8.8.8
./zig-out/bin/lookup 8.8.8.8 YOUR_API_KEY
```

## Lookup results and optional fields

A lookup returns a `Lookup` whose `value` is an `Answer`. Every member is optional except `ip`, because your plan and the queried address decide which fields are sent. Access a member with `result.value.country_code` and unwrap with `.?` only when you know your plan provides it; otherwise handle null.

Strings in an `Answer` point into the lookup's arena, so keep the `Lookup` alive while you use them and call `result.deinit()` when done. `result.raw` holds the response body exactly as received.

A `Client` is not thread-safe. Use one client per thread, or serialize access to a shared client with a mutex.

## More usage examples

### Request translated location names

The `lang` member of `CallOptions` accepts a `Language`. Translated continent, country, region and city names are available on **Plus and Security** plans only.

```zig
var result = try client.lookup("8.8.8.8", .{ .lang = .ja });
defer result.deinit();

if (result.value.country.?.translation) |t| {
    std.debug.print("{s}\n", .{t.value orelse "N/A"});
}
```

### Inspect available proxy indicators

Security signals depend on your plan. Check whether the nested `proxy` object exists before reading its fields.

```zig
var result = try client.lookup("8.8.8.8", .{});
defer result.deinit();

if (result.value.proxy) |proxy| {
    std.debug.print("VPN indicator: {}\n", .{proxy.is_vpn orelse false});
    std.debug.print("Tor indicator: {}\n", .{proxy.is_tor orelse false});
} else {
    std.debug.print("Proxy details unavailable for this response.\n", .{});
}
if (result.value.fraud_score) |score| {
    std.debug.print("Fraud score: {d}\n", .{score});
}
```

### Read nested location objects

On plans that include comprehensive geolocation, `continent`, `country`, `region`, `city` and `time_zone_info` carry the detailed objects.

```zig
var result = try client.lookup("8.8.8.8", .{});
defer result.deinit();

if (result.value.continent) |continent| {
    std.debug.print("Continent: {s}\n", .{continent.name orelse "N/A"});
}
if (result.value.time_zone_info) |zone| {
    std.debug.print("Time zone: {s}, offset {?d}\n", .{ zone.olson orelse "N/A", zone.gmt_offset });
}
```

## Common use cases

- **Backend localization:** Suggest region-appropriate language, content or currency from approximate IP location.
- **Traffic analytics and enrichment:** Add country, ASN and network attributes to application events.
- **Security review:** Supplement other risk signals with proxy, VPN, Tor, crawler or fraud indicators where available.
- **Network and hosting research:** Explore autonomous systems, ISPs and usage types associated with an address.

## Documentation and support

- [Zig SDK quickstart and examples](https://ip2location-io-zig.readthedocs.io/en/latest/quickstart.html)
- [Zig API reference for the client and response fields](https://ip2location-io-zig.readthedocs.io/en/latest/code.html)
- [IP2Location.io API plans and query limits](https://www.ip2location.io/pricing)
- [IP Geolocation API rate limits and authentication](https://www.ip2location.io/ip2location-documentation)
- [API and account support](https://www.ip2location.io/contact-us)

## License

Licensed under the **MIT License**. See [LICENSE](./LICENSE).
