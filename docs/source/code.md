# IP2Location.io Zig API

## Client Class

```{py:function} Client.init(allocator, io, options)
Initialize the IP2Location.io client.

:param allocator: (Required) The allocator used by the client, the HTTP connection pool and each lookup.
:param io: (Required) The Zig `std.Io` implementation the client runs on.
:param options: (Optional) The `Options` with an optional `api_key`. A client without a key is keyless.
:return: Returns the client.
```

```{py:function} Client.deinit()
Release the client, its authorization header and its HTTP connection pool.
```

```{py:function} Client.lookup(ip, options)
Retrieve geolocation information for an IP address.

:param string ip: (Required) The IP address (IPv4 or IPv6).
:param object options: (Optional) The `CallOptions`, including a translation language.
:::{note}
The `lang` option is only available on the Plus and Security plans.
:::
:return: Returns a `Lookup` with the geolocation information. Refer below table for the fields available in `result.value`.
```

## CallOptions

`CallOptions` is the second argument to `Client.lookup`.

| Parameter | Type | Description |
| --- | --- | --- |
| lang | enum | Translation language (ISO 639-1). Applies to continent, country, region and city names. Available on the Plus and Security plans only. |

## Lookup

```{py:function} Lookup.deinit()
Release the lookup's arena, including the parsed strings and the raw response body.
```

| Field | Type | Description |
| --- | --- | --- |
| value | Answer | The parsed response fields. |
| raw | string | The response body exactly as received. |

## Answer fields

Every field is optional except `ip`, because the API plan and the queried address decide which fields are sent.

| Parameter | Type | Description |
| --- | --- | --- |
| ip | string | IP address. |
| message | string | Informational text, sent to keyless requests. |
| country_code | string | Two-character country code based on ISO 3166. |
| country_name | string | Country name based on ISO 3166. |
| region_name | string | Region or state name. |
| district | string | District or county name. |
| city_name | string | City name. |
| latitude | double | City latitude. Defaults to capital city latitude if city is unknown. |
| longitude | double | City longitude. Defaults to capital city longitude if city is unknown. |
| zip_code | string | ZIP/Postal code. |
| time_zone | string | UTC time zone (with DST supported). |
| asn | string | Autonomous system number (ASN). |
| as | string | Autonomous system (AS) name. |
| as_info.as_name | string | Autonomous system (AS) name. |
| as_info.as_number | string | Autonomous system number (ASN). |
| as_info.as_domain | string | Domain name of the AS registrant. |
| as_info.as_usage_type | string | Usage type of the AS registrant. |
| as_info.as_cidr | string | CIDR range for the whole AS. |
| isp | string | Internet Service Provider or company's name. |
| domain | string | Internet domain name associated with IP address range. |
| net_speed | string | Internet connection type. DIAL = dial-up, DSL = broadband/cable/fiber/mobile, COMP = company/T1. |
| idd_code | string | The IDD prefix to call the city from another country. |
| area_code | string | A varying length number assigned to geographic areas for calls between cities. |
| weather_station_code | string | The special code to identify the nearest weather observation station. |
| weather_station_name | string | The name of the nearest weather observation station. |
| mcc | string | Mobile Country Codes (MCC) as defined in ITU E.212. |
| mnc | string | Mobile Network Code (MNC) used with the MCC to identify a mobile operator or carrier. |
| mobile_brand | string | Commercial brand associated with the mobile carrier. |
| elevation | double | Average height of city above sea level in metres. |
| usage_type | string | Usage type classification of ISP or company. |
| address_type | string | IP address types as defined in IPv4 and IPv6. |
| ads_category | string | The domain category code based on IAB Tech Lab Content Taxonomy. |
| ads_category_name | string | The domain category based on IAB Tech Lab Content Taxonomy. |
| continent.name | string | Continent name. |
| continent.code | string | Two-character continent code. |
| continent.hemisphere | array | The hemisphere of where the country is located; first item north/south, second east/west. |
| continent.translation | object | Translation data based on the given lang code. |
| country.name | string | Country name based on ISO 3166. |
| country.alpha3_code | string | Three-character country code based on ISO 3166. |
| country.numeric_code | integer | ISO 3166-1 numeric country code. |
| country.demonym | string | Native of the country. |
| country.flag | string | URL of the country flag image. |
| country.capital | string | Capital of the country. |
| country.total_area | double | Total area in square kilometres. |
| country.population | integer | Population of the country. |
| country.currency | object | Currency of the country. |
| country.language | object | Language of the country. |
| country.tld | string | Country-Code Top-Level Domain. |
| country.translation | object | Translation data based on the given lang code. |
| region.name | string | Region or state name. |
| region.code | string | ISO 3166-2 code. |
| region.translation | object | Translation data based on the given lang code. |
| city.name | string | City name. |
| city.translation | object | Translation data based on the given lang code. |
| time_zone_info.olson | string | Time zone in Olson format. |
| time_zone_info.current_time | string | Current time in ISO 8601 format. |
| time_zone_info.gmt_offset | integer | GMT offset value in seconds. |
| time_zone_info.is_dst | boolean | Whether the time zone is currently observing daylight saving time. |
| time_zone_info.abbreviation | string | The time zone abbreviation, for example EST or PDT. |
| time_zone_info.dst_start_date | string | The date on which daylight saving time begins. |
| time_zone_info.dst_end_date | string | The date on which daylight saving time ends. |
| time_zone_info.sunrise | string | Time of sunrise in local time (hh:mm). |
| time_zone_info.sunset | string | Time of sunset in local time (hh:mm). |
| geotargeting.metro | string | Metro code based on ZIP or postal code. |
| is_proxy | boolean | Whether the address belongs to a known proxy, VPN, Tor exit node or similar. |
| fraud_score | integer | IP2Proxy fraud score from 0 to 99. |
| proxy.last_seen | integer | Number of days since the proxy was last seen. |
| proxy.proxy_type | string | Type of proxy. |
| proxy.threat | string | Security threat reported. |
| proxy.provider | string | Name of the VPN provider if available. |
| proxy.is_vpn | boolean | Anonymising VPN service. |
| proxy.is_tor | boolean | Tor exit node. |
| proxy.is_data_center | boolean | Hosting provider, data centre or content delivery network. |
| proxy.is_public_proxy | boolean | Public proxy. |
| proxy.is_web_proxy | boolean | Web proxy. |
| proxy.is_web_crawler | boolean | Search engine robot. |
| proxy.is_ai_crawler | boolean | Crawler operated by an AI company. |
| proxy.is_residential_proxy | boolean | Residential proxy. |
| proxy.is_spammer | boolean | Email or forum spammer. |
| proxy.is_scanner | boolean | Network security scanner. |
| proxy.is_botnet | boolean | Malware-infected device. |
| proxy.is_bogon | boolean | Unassigned or illegitimate address announced via BGP. |
| proxy.is_consumer_privacy_network | boolean | Consumer privacy network. |
| proxy.is_enterprise_private_network | boolean | Enterprise private network. |

## Errors

| Error | Meaning |
| --- | --- |
| `error.InvalidApiKey` | The API rejected the key, or the allowance is exhausted (API code 10000). |
| `error.InvalidApiKeyFormat` | The key holds whitespace or a control character. |
| `error.InvalidIpAddress` | The text is not an IPv4 or IPv6 address (API code 10001). |
| `error.InvalidLanguage` | The language code is not supported (API code 10003). |
| `error.TranslationUnavailable` | Translation is not in your plan (API code 10004). |
| `error.ServerError` | The API reported an internal error (API code 10002). |
| `error.ApiError` | An API error code this client does not know. |
| `error.UnexpectedStatus` | An HTTP status this client does not know. |
| `error.BadResponse` | The body is not the JSON the API documents. |
| `error.Network` | The request did not reach the API, or the connection failed. |
