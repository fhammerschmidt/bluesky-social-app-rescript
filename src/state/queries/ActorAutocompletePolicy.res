module Profile = ProfileModeration
module Client = RescriptAtproto.Client

type response = {actors: array<Profile.view>}
type params = {q: string, limit: float}
type loggedOut = {moderationPrefs: SdkModerationTypes.fullPrefs}

@module("#/state/queries/preferences")
external loggedOut: loggedOut = "DEFAULT_LOGGED_OUT_PREFERENCES"

let defaultModerationOpts: Profile.options = {userDid: None, prefs: loggedOut.moderationPrefs}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external search: Client.method<params, response> = "searchActorsTypeahead"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"

let actorsOf = data =>
  switch Nullable.make(data) {
  | Nullable.Value(data) => Nullable.make(data.actors)->Nullable.toOption->Option.getOr([])
  | _ => []
  }

let normalizedPrefix = prefix =>
  prefix->String.toLowerCase->String.trim->String.replaceRegExp(/\.$/, "")

let allowProfile = (profile, query, options) => {
  let modui = Profile.moderate(profile, options)->Profile.ui("profileList")
  let exact = JsValue.isTruthy(query) && Profile.handle(profile)->String.toLowerCase === query
  (exact && !Moderation.moduiContainsHideableOffense(modui)) ||
  !Profile.filter(modui) ||
  Moderation.isJustAMute(modui)
}

let computeSuggestions = (searched, query, options) => {
  let unique = []
  for profile of searched->Array.asIterable {
    if !(unique->Array.some(other => Profile.handle(other) === Profile.handle(profile))) {
      unique->Array.push(profile)->ignore
    }
  }
  unique->Array.filter(profile => allowProfile(profile, query, options))
}
