type member = {
  list: RescriptAtproto.Graph.listView,
  listItem: Nullable.t<RescriptAtproto.Graph.listItemView>,
}

type page = {listsWithMembership: array<member>, cursor: option<string>}
@get external pageCursor: page => option<string> = "cursor"
@get external members: page => array<member> = "listsWithMembership"
@get external list: member => RescriptAtproto.Graph.listView = "list"
external memberFields: member => dict<unknown> = "%identity"
external memberFromFields: dict<unknown> => member = "%identity"
external pageFields: page => dict<unknown> = "%identity"
external pageFromFields: dict<unknown> => page = "%identity"
external dataFields: Bindings.ReactQuery.infiniteData<page> => dict<unknown> = "%identity"
external dataFromFields: dict<unknown> => Bindings.ReactQuery.infiniteData<page> = "%identity"
type keyArgs = {actor: string}

@module("#/state/queries/util")
external createKey: (string, keyArgs) => (string, keyArgs, dict<unknown>) = "createQueryKey"

let createListsWithMembershipQueryKey = args => createKey("lists-with-membership", args)
type queryProps = {actor: Nullable.t<string>, enabled?: bool}
type params = {actor: Nullable.t<string>, limit: int, cursor: option<string>}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external getListsWithMembership: RescriptAtproto.Client.method<params, page> =
  "getListsWithMembership"

let useListsWithMembershipQuery = (props: queryProps) => {
  let actor = props.actor
  let enabled = props.enabled->Option.getOr(true)
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useInfiniteQuery({
    queryKey: createListsWithMembershipQueryKey({
      actor: actor->Nullable.toOption->Option.getOr(""),
    }),
    queryFn: async ({pageParam}) =>
      await client->RescriptAtproto.Client.call(
        getListsWithMembership,
        {actor, limit: 50, cursor: pageParam},
      ),
    enabled: Bindings.JsValue.isTruthy(actor) && enabled,
    initialPageParam: None,
    getNextPageParam: pageCursor,
  })
}

let updateMembership = (queryClient, actor, listUri, listItem) => {
  queryClient
  ->Bindings.ReactQuery.updateQueryData(createListsWithMembershipQueryKey({actor: actor}), old =>
    switch old {
    | Nullable.Value(data) =>
      Nullable.make(
        dataFromFields(
          dict{
            ...dataFields(data),
            "pages": Bindings.JsValue.toUnknown(
              data.pages->Array.map(page =>
                pageFromFields(
                  dict{
                    ...pageFields(page),
                    "listsWithMembership": Bindings.JsValue.toUnknown(
                      members(page)->Array.map(
                        member =>
                          RescriptAtproto.Graph.listUri(list(member)) == listUri
                            ? memberFromFields(
                                dict{
                                  ...memberFields(member),
                                  "listItem": Bindings.JsValue.toUnknown(listItem),
                                },
                              )
                            : member,
                      ),
                    ),
                  },
                )
              ),
            ),
          },
        ),
      )
    | _ => old
    }
  )
  ->ignore
}

type partialSubject = {did: string, handle: string, displayName: Nullable.t<string>}

type updateProps = {
  queryClient: Bindings.ReactQuery.client,
  actor: string,
  listUri: string,
  membershipUri: string,
  subject: partialSubject,
}

let updateListMembershipOptimistically = (
  {queryClient, actor, listUri, membershipUri, subject}: updateProps,
) =>
  updateMembership(
    queryClient,
    actor,
    listUri,
    Nullable.make({RescriptAtproto.StarterPackView.uri: membershipUri, subject}),
  )

type removeProps = {queryClient: Bindings.ReactQuery.client, actor: string, listUri: string}

let removeListMembershipOptimistically = ({queryClient, actor, listUri}: removeProps) =>
  updateMembership(queryClient, actor, listUri, Nullable.undefined)
