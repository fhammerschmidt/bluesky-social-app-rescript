// JS slice coerces a numeric endpoint at the native boundary.
@send external sliceFrom: (string, float) => string = "slice"
@send external slice: (string, float, float) => string = "slice"

// Keep the native single-locale overload instead of constructing a locale array.
@send external localeCompareWithLocale: (string, string, string) => float = "localeCompare"

// A JS number length retains padEnd's native length coercion.
@send external padEnd: (string, float, string) => string = "padEnd"

// Native parseInt can produce NaN and need not fit a ReScript int.
@val external parseIntRadix: (string, int) => float = "parseInt"

// Native ToString coercion, including rejection of Symbol values, for JS template interpolation.
@send external concatReason: (string, JsPromise.reason) => string = "concat"
