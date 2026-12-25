type page = {
  list: RescriptAtproto.Graph.listView,
  items: array<RescriptAtproto.Graph.listItemView>,
  cursor: option<string>,
}

let \"RQKEY": string => array<string>
let \"RQKEY_ALL": string => array<string>

let useListMembersQuery: (Nullable.t<string>, option<float>) => ReactQuery.infiniteQueryResult<page>

let useAllListMembersQuery: Nullable.t<string> => ReactQuery.observedQueryResult<
  array<RescriptAtproto.Graph.listItemView>,
>

let getAllListMembers: (
  RescriptAtproto.Client.t,
  string,
) => promise<array<RescriptAtproto.Graph.listItemView>>

type invalidateProps = {queryClient: ReactQuery.client, uri: string}
let invalidateListMembersQuery: invalidateProps => promise<unit>

let findAllProfilesInQueryData: (
  ReactQuery.client,
  string,
) => IterableIterator.t<ProfileModeration.view, unit, unit>
