type t
type parseResult = {success: bool}
@send external safeParse: (t, 'value) => parseResult = "safeParse"
@send external parse: (t, 'value) => unknown = "parse"

@module("zod") @scope("z") external string: unit => t = "string"
@module("zod") @scope("z") external boolean: unit => t = "boolean"
@module("zod") @scope("z") external enum_: array<string> => t = "enum"
@module("zod") @scope("z") external object_: dict<t> => t = "object"
@module("zod") @scope("z") external array: t => t = "array"
@send external optional: t => t = "optional"
@send external extend: (t, dict<t>) => t = "extend"

module RefinedString: {
  let make: (string => bool) => t
} = {
  @send external refine: (t, string => bool) => t = "refine"
  let make = predicate => refine(string(), predicate)
}

type issue = {code: string, expected: unknown, path: option<array<unknown>>}
type validationError = {errors: option<array<issue>>}

@tag("success")
type detailedResult =
  | @as(true) Valid({data: unknown}) | @as(false) Invalid({error: option<validationError>})

@send external safeParseDetailed: (t, unknown) => detailedResult = "safeParse"

@module("zod") @scope("z") external number: unit => t = "number"
@send external min: (t, float) => t = "min"
@send external finite: t => t = "finite"
@send external catchValue: (t, option<'a>) => t = "catch"

@module("zod") @scope("z") external unknown: unit => t = "unknown"
@module("zod") @scope("z") external record: t => t = "record"
@module("zod") @scope("z") external union: array<t> => t = "union"
@module("zod") @scope("z") external literal: 'a => t = "literal"
@send external passthrough: t => t = "passthrough"
