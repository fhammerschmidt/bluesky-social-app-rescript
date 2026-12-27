// Native byte range arguments are JS numbers, not truncated 32-bit integers.
@new external viewRange: (ArrayBuffer.t, float, float) => Uint8Array.t = "Uint8Array"

// Uint8Array implements the native iterable protocol; alpha.8 does not
// expose this subtype view. This is the same object and Symbol.iterator.
external asIterable: Uint8Array.t => Iterable.t<int> = "%identity"

// Host UTF-8 bytes and the native fromCharCode argument-list operation.
type textEncoder
@new external makeTextEncoder: unit => textEncoder = "TextEncoder"
@send external encodeUtf8: (textEncoder, string) => Uint8Array.t = "encode"
type stringConstructor
type fromCharCodeFunction
@val external stringConstructor: stringConstructor = "String"
@val @scope("String") external rawFromCharCode: fromCharCodeFunction = "fromCharCode"

@val @scope("Reflect")
external applyFromCharCode: (fromCharCodeFunction, stringConstructor, Uint8Array.t) => string =
  "apply"

let toBinaryString = bytes => applyFromCharCode(rawFromCharCode, stringConstructor, bytes)
