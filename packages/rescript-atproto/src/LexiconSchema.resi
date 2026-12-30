type schema<'input, 'output>
@unboxed type propertyKey = Name(string) | Index(float) | Symbol(Symbol.t)
type options = {path?: array<propertyKey>, strict?: bool}
@module("@atproto/lex") @instanceOf("LexValidationError") type validationError
@get external errorMessage: validationError => string = "message"

@tag("success")
type parseResult<'output> =
  | @as(true) Valid({value: 'output})
  | @as(false) Invalid({reason: validationError})

let isType: (schema<'input, 'output>, 'value) => bool
let matches: (schema<'input, 'output>, 'value, option<options>) => bool
let parse: (schema<'input, 'output>, 'value, option<options>) => 'output
let safeParse: (schema<'input, 'output>, 'value, option<options>) => parseResult<'output>
let asType: (schema<'input, 'output>, 'value) => Nullable.t<'input>
let asMatch: (schema<'input, 'output>, 'value, option<options>) => Nullable.t<'input>
let findType: (schema<'input, 'output>, array<'value>) => Nullable.t<'input>
