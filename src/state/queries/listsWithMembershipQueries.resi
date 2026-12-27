type member = {
  list: RescriptAtproto.Graph.listView,
  listItem: Nullable.t<RescriptAtproto.Graph.listItemView>,
}

type page = {listsWithMembership: array<member>, cursor: option<string>}
type keyArgs = {actor: string}
let createListsWithMembershipQueryKey: keyArgs => StructuredQueryKey.structured<keyArgs>
type queryProps = {actor: Nullable.t<string>, enabled?: bool}
let useListsWithMembershipQuery: queryProps => ReactQuery.infiniteQueryResult<page>
type partialSubject = {did: string, handle: string, displayName: Nullable.t<string>}

type updateProps = {
  queryClient: ReactQuery.client,
  actor: string,
  listUri: string,
  membershipUri: string,
  subject: partialSubject,
}

let updateListMembershipOptimistically: updateProps => unit
type removeProps = {queryClient: ReactQuery.client, actor: string, listUri: string}
let removeListMembershipOptimistically: removeProps => unit
