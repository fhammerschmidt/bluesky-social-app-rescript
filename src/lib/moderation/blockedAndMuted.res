module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type list = {uri: string}

@unboxed
type muteValue = Muted(bool) | ByList(list)

type viewer = {
  blockedBy: Nullable.t<bool>,
  blocking: Nullable.t<string>,
  muted: Nullable.t<bool>,
  mutedByList: Nullable.t<list>,
}

@get external viewer: Profile.view => Nullable.t<viewer> = "viewer"

let isBlockedOrBlocking = profile =>
  switch profile->viewer {
  | Nullable.Value(viewer) if JsValue.isTruthy(viewer.blockedBy) => true
  | _ =>
    profile
    ->viewer
    ->Nullable.toOption
    ->Option.map(v => JsValue.isTruthy(v.blocking))
    ->Option.getOr(false)
  }

let mutedByList = profile =>
  switch profile->viewer {
  | Nullable.Value(viewer) =>
    switch viewer.mutedByList {
    | Nullable.Value(list) => Nullable.make(ByList(list))
    | Nullable.Null => Nullable.null
    | Nullable.Undefined => Nullable.undefined
    }
  | _ => Nullable.undefined
  }

let isMuted = profile =>
  switch profile->viewer {
  | Nullable.Value(viewer) =>
    switch viewer.muted {
    | Nullable.Value(muted) if JsValue.isTruthy(muted) => Nullable.make(Muted(muted))
    | _ => mutedByList(profile)
    }
  | _ => mutedByList(profile)
  }
