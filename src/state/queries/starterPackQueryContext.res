type pack = RescriptAtproto.StarterPackView.t<Bindings.ProfileModeration.view>
type getPackParams = {starterPack: Nullable.t<string>}
type getPackResult = {starterPack: pack}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getStarterPack: RescriptAtproto.Client.method<getPackParams, getPackResult> =
  "getStarterPack"

@module("#/lib/async/until")
external until: (
  int,
  float,
  (Nullable.t<'result>, Bindings.JsPromise.reason) => bool,
  unit => promise<'result>,
) => promise<bool> = "until"

let whenAppViewReady = async (client, uri, fn) => {
  let _ = await until(5, 1000.0, fn, () =>
    client->RescriptAtproto.Client.call(getStarterPack, {starterPack: Nullable.make(uri)})
  )
}

let hasPackUri = (value: Nullable.t<getPackResult>, _error) =>
  switch value {
  | Nullable.Value({starterPack}) =>
    typeof(RescriptAtproto.StarterPackView.uri(starterPack)) == #string
  | _ => false
  }
