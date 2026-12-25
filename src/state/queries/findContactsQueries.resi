type syncStatus = {syncedAt: string, matchesCount: int}
type status = {syncStatus: Nullable.t<syncStatus>}
type matchesPage = {cursor: option<string>, matches: array<Bindings.ProfileModeration.view>}
type getMatchesInput = {limit?: int, cursor: option<string>}

type matchedContact = {
  profile: Bindings.ProfileModeration.view,
  contact?: Bindings.ExpoContacts.contact,
}

@unboxed type passthroughKey = Prefix(string) | Dids(array<string>)
let findContactsStatusQueryKey: array<string>
let findContactsGetMatchesQueryKey: array<string>
let getMatches: RescriptAtproto.Client.method<getMatchesInput, matchesPage>
let useContactsSyncStatusQuery: unit => Bindings.ReactQuery.fullQueryResult<status>
let useContactsMatchesQuery: unit => Bindings.ReactQuery.infiniteQueryResult<matchesPage>
let optimisticRemoveMatch: (Bindings.ReactQuery.client, string) => unit
let findContactsMatchesPassthroughQueryKey: array<string> => array<passthroughKey>
let useMatchesPassthroughQuery: array<matchedContact> => array<matchedContact>

let findAllProfilesInQueryData: (
  Bindings.ReactQuery.client,
  string,
) => IterableIterator.t<Bindings.ProfileModeration.view, unit, unit>
