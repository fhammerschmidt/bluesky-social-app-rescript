type t
type parseResult = {success: bool}
@send external safeParse: (t, 'value) => parseResult = "safeParse"
@send external parse: (t, 'value) => unknown = "parse"
