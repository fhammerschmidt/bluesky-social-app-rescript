// Native Map values may be null or undefined; in absence-only reads both
// are treated alike, without re-reading the original key/getter.
@send @return(nullable) external getOptional: (Map.t<'k, 'v>, 'k) => option<'v> = "get"

// Native WeakMap.get returns the raw value or undefined, without Option
// sentinel inspection on open SDK-owned objects.
@send external weakGetRaw: (WeakMap.t<'key, 'value>, 'key) => Nullable.t<'value> = "get"

@send external getRaw: (Map.t<'k, 'v>, 'k) => Nullable.t<'v> = "get"
