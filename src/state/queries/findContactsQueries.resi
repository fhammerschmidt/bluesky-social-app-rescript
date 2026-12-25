type syncStatus = {syncedAt: string, matchesCount: int}
type status = {syncStatus: Nullable.t<syncStatus>}
type matchesPage = {cursor: option<string>, matches: array<ProfileModeration.view>}
type getMatchesInput = {limit?: int, cursor: option<string>}

type matchedContact = ContactsFlowState.matched

@unboxed type passthroughKey = Prefix(string) | Dids(array<string>)
let findContactsStatusQueryKey: array<string>
let findContactsGetMatchesQueryKey: array<string>
let getMatches: RescriptAtproto.Client.method<getMatchesInput, matchesPage>
let useContactsSyncStatusQuery: unit => ReactQuery.fullQueryResult<status>
let useContactsMatchesQuery: unit => ReactQuery.infiniteQueryResult<matchesPage>
let optimisticRemoveMatch: (ReactQuery.client, string) => unit
let findContactsMatchesPassthroughQueryKey: array<string> => array<passthroughKey>
let useMatchesPassthroughQuery: array<matchedContact> => array<matchedContact>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>
