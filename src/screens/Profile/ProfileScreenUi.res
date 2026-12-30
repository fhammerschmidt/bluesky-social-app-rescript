module Profile = ProfileModeration

type params = {name: string}
type route = {params: params}
type props = {route: route}

type resolved = {data: option<string>, isLoading: bool, isError: bool, error: Nullable.t<unknown>}

@module("#/state/queries/resolveUri")
external useResolveDidQuery: string => resolved = "useResolveDidQuery"

let displayName = profile => {
  let name = switch profile->Profile.displayName {
  | Some(name) if JsValue.isTruthy(name) => name
  | _ => profile->Profile.handle
  }
  DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
}

let count = n => n->Nullable.toOption->Option.getOr(0.)
