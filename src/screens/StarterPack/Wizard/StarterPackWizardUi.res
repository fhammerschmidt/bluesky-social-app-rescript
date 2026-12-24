type profileQueryOptions = {did: option<string>, staleTime: float}
type profileQuery = {data: Nullable.t<Bindings.ProfileModeration.view>}

@module("#/state/queries/profile")
external useProfileQuery: profileQueryOptions => profileQuery = "useProfileQuery"
