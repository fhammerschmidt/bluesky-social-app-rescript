type actorInput = {actor: string}
type actorsInput = {actors: array<string>}
type profiles = {profiles: array<ProfileModeration.view>}

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfile: RescriptAtproto.Client.method<actorInput, ProfileModeration.view> =
  "getProfile"

@module("#/lexicons") @scope(("app", "bsky", "actor"))
external getProfiles: RescriptAtproto.Client.method<actorsInput, profiles> = "getProfiles"

let precacheProfile: (ReactQuery.client, ProfileModeration.view) => unit
let \"RQKEY": string => array<string>
let profilesQueryKeyRoot: string
let profilesQueryKey: array<string> => (string, array<string>)
type profileOptions = {did: option<string>, staleTime?: float}
let useProfileQuery: profileOptions => ReactQuery.fullQueryResult<ProfileModeration.view>
type profilesOptions = {handles: array<string>, maintainData?: bool}
let useProfilesQuery: profilesOptions => ReactQuery.fullQueryResult<profiles>
let usePrefetchProfileQuery: unit => string => promise<unit>
let findAllProfilesInQueryData: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
let findProfileQueryData: (ReactQuery.client, string) => Nullable.t<ProfileModeration.view>
