// Native byte range arguments are JS numbers, not truncated 32-bit integers.
@new external viewRange: (ArrayBuffer.t, float, float) => Uint8Array.t = "Uint8Array"

// Uint8Array implements the native iterable protocol; alpha.8 does not
// expose this subtype view. This is the same object and Symbol.iterator.
external asIterable: Uint8Array.t => Iterable.t<int> = "%identity"
