module Profile = Bindings.ProfileModeration

type params = {name: string}
type route = {params: params}
type props = {route: route}

type resolved = {data: option<string>}

@module("#/state/queries/resolve-uri")
external useResolveDidQuery: string => resolved = "useResolveDidQuery"

type profileOptions = {did: option<string>}

@module("#/state/queries/profile")
external useProfileQuery: profileOptions => PostUi.profileQuery = "useProfileQuery"

module Followers = {
  type props = {name: string}

  @module("#/view/com/profile/ProfileFollowers")
  external make: React.component<props> = "ProfileFollowers"
}

module Follows = {
  type props = {name: string}

  @module("#/view/com/profile/ProfileFollows")
  external make: React.component<props> = "ProfileFollows"
}

module LikedByList = {
  type props = {uri: RescriptAtproto.AtUri.uriString}
  @module("#/components/LikedByList") external make: React.component<props> = "LikedByList"
}

let displayName = profile => {
  let name = switch profile->Profile.displayName {
  | Some(name) if Bindings.JsValue.isTruthy(name) => name
  | _ => profile->Profile.handle
  }
  DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
}

let count = n => n->Nullable.toOption->Option.getOr(0.)
