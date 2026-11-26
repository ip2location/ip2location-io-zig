//! The IP geolocation answer, one optional member per field the API can send.
//! A null means the field is not in your plan or has no value for the address.

pub const Translation = struct {
    lang: ?[]const u8 = null,
    value: ?[]const u8 = null,
};

pub const Continent = struct {
    name: ?[]const u8 = null,
    code: ?[]const u8 = null,
    /// [north/south, east/west]
    hemisphere: ?[]const []const u8 = null,
    translation: ?Translation = null,
};

pub const Currency = struct {
    code: ?[]const u8 = null,
    name: ?[]const u8 = null,
    symbol: ?[]const u8 = null,
};

pub const CountryLanguage = struct {
    code: ?[]const u8 = null,
    name: ?[]const u8 = null,
};

pub const Country = struct {
    name: ?[]const u8 = null,
    alpha3_code: ?[]const u8 = null,
    numeric_code: ?u32 = null,
    demonym: ?[]const u8 = null,
    flag: ?[]const u8 = null,
    capital: ?[]const u8 = null,
    total_area: ?f64 = null,
    population: ?u64 = null,
    currency: ?Currency = null,
    language: ?CountryLanguage = null,
    tld: ?[]const u8 = null,
    translation: ?Translation = null,
};

pub const Region = struct {
    name: ?[]const u8 = null,
    code: ?[]const u8 = null,
    translation: ?Translation = null,
};

pub const City = struct {
    name: ?[]const u8 = null,
    translation: ?Translation = null,
};

pub const TimeZoneInfo = struct {
    olson: ?[]const u8 = null,
    current_time: ?[]const u8 = null,
    gmt_offset: ?i32 = null,
    is_dst: ?bool = null,
    abbreviation: ?[]const u8 = null,
    dst_start_date: ?[]const u8 = null,
    dst_end_date: ?[]const u8 = null,
    sunrise: ?[]const u8 = null,
    sunset: ?[]const u8 = null,
};

pub const Geotargeting = struct {
    metro: ?[]const u8 = null,
};

pub const AsInfo = struct {
    as_number: ?[]const u8 = null,
    as_name: ?[]const u8 = null,
    as_domain: ?[]const u8 = null,
    as_usage_type: ?[]const u8 = null,
    as_cidr: ?[]const u8 = null,
};

pub const Proxy = struct {
    last_seen: ?u32 = null,
    proxy_type: ?[]const u8 = null,
    threat: ?[]const u8 = null,
    provider: ?[]const u8 = null,
    is_vpn: ?bool = null,
    is_tor: ?bool = null,
    is_data_center: ?bool = null,
    is_public_proxy: ?bool = null,
    is_web_proxy: ?bool = null,
    is_web_crawler: ?bool = null,
    is_ai_crawler: ?bool = null,
    is_residential_proxy: ?bool = null,
    is_consumer_privacy_network: ?bool = null,
    is_enterprise_private_network: ?bool = null,
    is_spammer: ?bool = null,
    is_scanner: ?bool = null,
    is_botnet: ?bool = null,
    is_bogon: ?bool = null,
};

pub const Answer = struct {
    /// The address that was looked up.
    ip: []const u8,
    /// Only sent to keyless requests, for example the remaining daily allowance.
    message: ?[]const u8 = null,
    country_code: ?[]const u8 = null,
    country_name: ?[]const u8 = null,
    region_name: ?[]const u8 = null,
    district: ?[]const u8 = null,
    city_name: ?[]const u8 = null,
    latitude: ?f64 = null,
    longitude: ?f64 = null,
    zip_code: ?[]const u8 = null,
    time_zone: ?[]const u8 = null,
    asn: ?[]const u8 = null,
    as: ?[]const u8 = null,
    as_info: ?AsInfo = null,
    isp: ?[]const u8 = null,
    domain: ?[]const u8 = null,
    net_speed: ?[]const u8 = null,
    idd_code: ?[]const u8 = null,
    area_code: ?[]const u8 = null,
    weather_station_code: ?[]const u8 = null,
    weather_station_name: ?[]const u8 = null,
    mcc: ?[]const u8 = null,
    mnc: ?[]const u8 = null,
    mobile_brand: ?[]const u8 = null,
    elevation: ?f64 = null,
    usage_type: ?[]const u8 = null,
    address_type: ?[]const u8 = null,
    ads_category: ?[]const u8 = null,
    ads_category_name: ?[]const u8 = null,
    continent: ?Continent = null,
    country: ?Country = null,
    region: ?Region = null,
    city: ?City = null,
    time_zone_info: ?TimeZoneInfo = null,
    geotargeting: ?Geotargeting = null,
    is_proxy: ?bool = null,
    fraud_score: ?u8 = null,
    proxy: ?Proxy = null,
};
