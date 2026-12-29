@val @scope("Object") external freeze: 'a => 'a = "freeze"

@val @scope("Array") external isArray: unknown => bool = "isArray"
@get_index external get: (unknown, string) => unknown = ""
@val @scope("JSON") external stringify: unknown => string = "stringify"

// Preserve native object-rest semantics, including enumerable symbols and
// getters; never read excluded members a second time.
@unboxed
type key = String(string) | Symbol(Symbol.t)

type descriptor = {enumerable: bool}
type dataDescriptor = {value: unknown, enumerable: bool, configurable: bool, writable: bool}
@val @scope("Reflect") external ownKeys: 'a => array<key> = "ownKeys"

@val @scope("Object")
external ownDescriptor: ('a, key) => option<descriptor> = "getOwnPropertyDescriptor"

@val @scope("Reflect") external getOwnValue: ('a, key) => unknown = "get"

@val @scope("Object")
external defineProperty: (dict<unknown>, key, dataDescriptor) => dict<unknown> = "defineProperty"

// Copy data properties exactly as native object spread, retaining own enumerable symbols.
@val external spreadSourceObject: 'a => unknown = "Object"

let copyOwnEnumerableTo = (target, source) => {
  let source = spreadSourceObject(source)
  source
  ->ownKeys
  ->Array.forEach(key => {
    switch ownDescriptor(source, key) {
    | Some({enumerable: true}) =>
      defineProperty(
        target,
        key,
        {value: getOwnValue(source, key), enumerable: true, configurable: true, writable: true},
      )->ignore
    | _ => ()
    }
  })
}

let omitOwnEnumerable = (source, excluded) => {
  let result = dict{}
  source
  ->ownKeys
  ->Array.forEach(key => {
    let omit = switch key {
    | String(name) => excluded->Array.includes(name)
    | Symbol(_) => false
    }
    if !omit {
      switch ownDescriptor(source, key) {
      | Some({enumerable: true}) =>
        defineProperty(
          result,
          key,
          {
            value: getOwnValue(source, key),
            enumerable: true,
            configurable: true,
            writable: true,
          },
        )->ignore
      | _ => ()
      }
    }
  })
  result
}

@val @scope("Reflect") external hasProperty: ('a, string) => bool = "has"

@unboxed type propertyKey = | ...key | Index(float)
@val @scope("Reflect") external hasPropertyKey: ('a, propertyKey) => bool = "has"

// Like Reflect.deleteProperty, returns false when a descriptor prevents deletion.
@val @scope("Reflect") external deleteProperty: ('a, string) => bool = "deleteProperty"

@val @scope("JSON") external parseUnknown: string => unknown = "parse"

// A constructor obtained from a dynamically imported namespace. Reflect uses
// the same native new target and prototype, without eagerly importing it.
type constructor<'input, 'result>

@val @scope("Reflect")
external construct: (constructor<'input, 'result>, array<'input>) => 'result = "construct"

@set_index external setNumeric: (dict<'a>, int, 'a) => unit = ""
@get_index external getNullableNumeric: (dict<Null.t<'a>>, int) => Nullable.t<'a> = ""

// Native Object.assign, including target receiver/property semantics. Keep
// the source arguments separate for callers whose existing JS uses assign.
@val @scope("Object") external assignOne: ('target, 'source) => 'target = "assign"
@val @scope("Object") external assignTwo: ('target, 'first, 'second) => 'target = "assign"
@val @scope("Object") external assignThree: ('target, 'first, 'second, 'third) => 'target = "assign"

// The app's production Babel destructuring transform uses this exact runtime
// helper; retained here for boundaries forwarding open JavaScript props.
@module("@babel/runtime/helpers/objectWithoutProperties")
external omitBabelRest: ('a, array<string>) => dict<unknown> = "default"

// Native spread lowering when an already typed source is copied and overridden.
@val @scope("Object")
external copyWithOverrides: (@as(json`{}`) _, 'source, 'override) => 'source = "assign"

@val @scope("Object") external copy: (@as(json`{}`) _, 'source) => 'source = "assign"

@val @scope("Object") external values: dict<'a> => array<'a> = "values"
@val @scope("JSON") external stringifyPretty: ('a, @as(json`null`) _, int) => string = "stringify"

type typedDataDescriptor<'a> = {value: 'a, enumerable: bool, configurable: bool, writable: bool}

@val @scope("Object")
external defineTypedProperty: (dict<'a>, string, typedDataDescriptor<'a>) => dict<'a> =
  "defineProperty"

@val @scope("Object") external entries: dict<'a> => array<(string, 'a)> = "entries"
@val @scope("Object") external fromEntries: array<(string, 'a)> => dict<'a> = "fromEntries"

// Native accessor descriptor, preserving enumerable/configurable property shape.
type getterDescriptor<'a> = {get: unit => 'a, enumerable: bool, configurable: bool}

@val @scope("Object")
external defineGetter: ('target, string, getterDescriptor<'a>) => 'target = "defineProperty"

@val @scope("Object") external isSame: ('a, 'a) => bool = "is"

@val @scope("Object") external hasOwn: ('a, string) => bool = "hasOwn"

@val @scope("Object")
external fromIterableEntries: Iterable.t<(string, 'a)> => dict<'a> = "fromEntries"

@module("@babel/runtime/helpers/objectWithoutProperties")
external omitBabelRestDict: (dict<'a>, array<string>) => dict<'a> = "default"

// Native object/error introspection for unstructured logging payloads.
@val @scope(("Error", "prototype")) external isError: unknown => bool = "isPrototypeOf"
@val @scope("Object") external ownEnumerableKeys: 'a => array<string> = "keys"
@get external constructorOf: unknown => unknown = "constructor"
@val external objectConstructor: unknown = "Object"

@val @scope("Object") external getPrototypeOf: 'a => Null.t<unknown> = "getPrototypeOf"
@val @scope("Object") external objectPrototype: unknown = "prototype"

// Native unstructured object access used by structural sharing. The assignment
// intentionally retains JS property setter/prototype semantics.
@set_index external setRaw: (unknown, string, unknown) => unit = ""

@val @scope(("Object", "prototype", "toString"))
external objectTag: unknown => string = "call"

@send external rawHasOwnProperty: (unknown, string) => bool = "hasOwnProperty"
@get external rawArrayLength: unknown => int = "length"

// Native Date instance discrimination for unstructured external values.
@instanceOf("Date")
type dateInstance = private Date.t

@unboxed
type dateValue =
  | DateValue(dateInstance)
  | Object(dict<unknown>)
  | String(string)
  | Number(float)
  | Boolean(bool)
  | BigInt(bigint)
  | Symbol(Symbol.t)
  | Function(unit => unknown)
  | @as(null) Null
  | @as(undefined) Undefined

external dateValue: unknown => dateValue = "%identity"
