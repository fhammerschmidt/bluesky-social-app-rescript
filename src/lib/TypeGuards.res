let isObj = value => JsValue.isTruthy(value) && Type.typeof(value) === #object
let hasProp = JsObject.hasPropertyKey

// Array.isArray is the narrowing predicate; Array.every preserves sparse and
// custom native array semantics, and only accepts string elements.
external narrowedArray: unknown => array<unknown> = "%identity"

let isStrArray = value =>
  JsObject.isArray(value) &&
  narrowedArray(value)->Array.every(item => Type.typeof(item) === #string)
