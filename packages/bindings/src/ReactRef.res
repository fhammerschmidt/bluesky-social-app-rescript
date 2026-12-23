type callback<'a> = Nullable.t<'a> => option<unit => unit>

@unboxed
type t<'a> =
  | Object(React.ref<Nullable.t<'a>>)
  | Callback(callback<'a>)
  | @as(null) Null
  | @as(undefined) Undefined
