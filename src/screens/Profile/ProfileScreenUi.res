module Profile = Bindings.ProfileModeration

type params = {name: string}
type route = {params: params}
type props = {route: route}

type resolved = {data: option<string>, isLoading: bool, isError: bool, error: Nullable.t<unknown>}

@module("#/state/queries/resolve-uri")
external useResolveDidQuery: string => resolved = "useResolveDidQuery"

type profileOptions = {did: option<string>}

@module("#/state/queries/profile")
external useProfileQuery: profileOptions => PostUi.profileQuery = "useProfileQuery"

let displayName = profile => {
  let name = switch profile->Profile.displayName {
  | Some(name) if Bindings.JsValue.isTruthy(name) => name
  | _ => profile->Profile.handle
  }
  DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
}

let count = n => n->Nullable.toOption->Option.getOr(0.)
