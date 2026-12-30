// Generated namespaces expose a main schema, while defs are schemas directly.
type schema<'input, 'output>
type resolvedSchema<'input, 'output>

@module("@atproto/lex")
external getMain: schema<'input, 'output> => resolvedSchema<'input, 'output> = "getMain"

@unboxed type propertyKey = Name(string) | Index(float) | Symbol(Symbol.t)
type options = {path?: array<propertyKey>, strict?: bool}

@module("@atproto/lex") @instanceOf("LexValidationError") type validationError
@get external errorMessage: validationError => string = "message"

@tag("success")
type parseResult<'output> =
  | @as(true) Valid({value: 'output})
  | @as(false) Invalid({reason: validationError})

@val external truthy: 'a => bool = "Boolean"
@get external valueType: 'a => unknown = "$type"
@get external schemaType: resolvedSchema<'input, 'output> => unknown = "$type"

// Unlike TypedObjectSchema.isTypeOf, this requires a present $type. It does
// not validate the rest of the value. Preserve native typeof semantics for
// arrays, boxed primitives and objects with Symbol.toStringTag.
let isType = (schema, value) =>
  truthy(value) &&
  Type.typeof(value) === #object &&
  valueType(value) === schemaType(getMain(schema))

@send
external matchesResolved: (resolvedSchema<'input, 'output>, 'value, option<options>) => bool =
  "matches"

@send
external parseResolved: (resolvedSchema<'input, 'output>, 'value, option<options>) => 'output =
  "parse"

@send
external safeParseResolved: (
  resolvedSchema<'input, 'output>,
  'value,
  option<options>,
) => parseResult<'output> = "safeParse"

let matches = (schema, value, options) => matchesResolved(getMain(schema), value, options)
let parse = (schema, value, options) => parseResolved(getMain(schema), value, options)
let safeParse = (schema, value, options) => safeParseResolved(getMain(schema), value, options)

// A successful schema predicate is required before narrowing an existing JS value.
external narrowed: 'a => 'b = "%identity"

let asType = (schema: schema<'input, 'output>, value): Nullable.t<'input> =>
  isType(schema, value) ? Nullable.make(narrowed(value)) : Nullable.undefined

let asMatch = (schema: schema<'input, 'output>, value, options): Nullable.t<'input> =>
  matches(schema, value, options) ? Nullable.make(narrowed(value)) : Nullable.undefined

@send external findRaw: (array<'value>, 'value => bool) => Nullable.t<'value> = "find"

let findType = (schema: schema<'input, 'output>, values): Nullable.t<'input> =>
  switch values->findRaw(value => isType(schema, value)) {
  | Nullable.Value(value) => Nullable.make(narrowed(value))
  | _ => Nullable.undefined
  }
