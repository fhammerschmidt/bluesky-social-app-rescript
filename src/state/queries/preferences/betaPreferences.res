type preferencesState = {isBetaUser: Nullable.t<bool>}
type preferences = {bskyAppState: Nullable.t<preferencesState>}
type query = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

let useIsBetaUser = () => {
  let {data} = usePreferencesQuery()
  data
  ->Nullable.toOption
  ->Option.flatMap(p => p.bskyAppState->Nullable.toOption)
  ->Option.flatMap(state => state.isBetaUser->Nullable.toOption)
  ->Option.getOr(false)
}
