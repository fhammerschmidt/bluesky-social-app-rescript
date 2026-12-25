// Native Map values may be null or undefined; in absence-only reads both
// are treated alike, without re-reading the original key/getter.
@send @return(nullable) external getOptional: (Map.t<'k, 'v>, 'k) => option<'v> = "get"
