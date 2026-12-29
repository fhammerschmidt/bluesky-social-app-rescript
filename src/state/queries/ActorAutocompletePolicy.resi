type response = {actors: array<ProfileModeration.view>}
type params = {q: string, limit: float}
let defaultModerationOpts: ProfileModeration.options

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external search: RescriptAtproto.Client.method<params, response> = "searchActorsTypeahead"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external oneMinute: float = "ONE"
let actorsOf: response => array<ProfileModeration.view>
let normalizedPrefix: string => string
let allowProfile: (ProfileModeration.view, string, ProfileModeration.options) => bool

let computeSuggestions: (
  array<ProfileModeration.view>,
  string,
  ProfileModeration.options,
) => array<ProfileModeration.view>
