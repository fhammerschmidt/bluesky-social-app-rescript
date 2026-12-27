type props = {enabled: bool}
type account = {did: string}
type session = {currentAccount: Nullable.t<account>}
@module("#/state/session") external useSession: unit => session = "useSession"
type profileOptions = {did: Nullable.t<string>}

@module("#/state/queries/profile")
external useProfileQuery: profileOptions => PostUi.profileQuery = "useProfileQuery"

let useInstalledSharePlatforms = ({enabled}: props) => {
  let {currentAccount} = useSession()
  let profile = useProfileQuery({
    did: switch currentAccount {
    | Nullable.Value(account) => Nullable.make(account.did)
    | _ => Nullable.undefined
    },
  }).data
  let associated = switch profile {
  | Nullable.Value(profile) => ShareCatalogUi.associated(profile)
  | _ => Nullable.undefined
  }
  let result = ReactQuery.useStoredQuery(
    ReactQuery.storedOptions(
      ~queryKey=StructuredQueryKey.createQueryKey(
        "useInstalledSharePlatforms",
        ({associated: associated}: Detect.options),
        None,
      )->StructuredQueryKey.asQueryKey,
      ~queryFn=() =>
        Detect.getInstalledSharePlatforms(Nullable.make({Detect.associated: associated})),
      ~staleTime=0.0,
      ~gcTime=0.0,
      ~enabled,
    ),
  )
  ReactQuery.fullDataObserved(result)
}
