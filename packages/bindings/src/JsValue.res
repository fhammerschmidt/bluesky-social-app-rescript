// Native JavaScript truthiness, including undefined, null, empty strings and NaN.
@val external isTruthy: 'a => bool = "Boolean"
@val external toNumber: string => float = "Number"
// A representation-preserving widening; no assumption about the JS value.
external toUnknown: 'a => unknown = "%identity"
