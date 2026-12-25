// Mutable fixed-size matrix, constructed by createTransform and mutated in place.
type matrix
type position = {x: float, y: float}
let createTransform: unit => matrix
let applyRounding: matrix => unit
let readTransform: matrix => (float, float, float)
let prependTranslate: (matrix, float, float) => unit
let prependScale: (matrix, float) => unit
let prependTransform: (matrix, matrix) => unit
let prependPan: (matrix, position) => unit
let prependPinch: (matrix, float, position, position) => unit
