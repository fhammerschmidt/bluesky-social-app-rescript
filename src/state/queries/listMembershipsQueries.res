type profile = Bindings.ProfileModeration.view
type starterPack = RescriptAtproto.StarterPackView.t<profile>
type member
type page
@get external pageMembers: page => array<member> = "starterPacksWithMembership"
@get external memberPack: member => starterPack = "starterPack"
external memberFields: member => dict<unknown> = "%identity"
external memberFromFields: dict<unknown> => member = "%identity"
external pageFields: page => dict<unknown> = "%identity"
external pageFromFields: dict<unknown> => page = "%identity"
external packFields: starterPack => dict<unknown> = "%identity"
external listFields: RescriptAtproto.Graph.listView => dict<unknown> = "%identity"
external dataFields: Bindings.ReactQuery.infiniteData<page> => dict<unknown> = "%identity"
external dataFromFields: dict<unknown> => Bindings.ReactQuery.infiniteData<page> = "%identity"

@module("#/state/queries/actor-starter-packs")
external starterMembershipKey: string => array<string> = "RQKEY_WITH_MEMBERSHIP"

let updateStarterMembership = (queryClient, actorDid, listUri, update) => {
  queryClient
  ->Bindings.ReactQuery.updateQueryData(starterMembershipKey(actorDid), old =>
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
                    "starterPacksWithMembership": Bindings.JsValue.toUnknown(
                      pageMembers(page)->Array.map(
                        member => {
                          let pack = memberPack(member)
                          switch RescriptAtproto.StarterPackView.listView(pack) {
                          | Nullable.Value(list)
                            if RescriptAtproto.Graph.listUri(list) == listUri =>
                            update(member, pack, list)
                          | _ => member
                          }
                        },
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

let otherSamples = (pack, actorDid) =>
  RescriptAtproto.StarterPackView.listItemsSample(pack)
  ->Nullable.toOption
  ->Option.map(samples =>
    samples->Array.filter(item => Bindings.ProfileModeration.did(item.subject) != actorDid)
  )

let addStarterMember = (queryClient, actorDid, listUri, subject, uri) =>
  updateStarterMembership(queryClient, actorDid, listUri, (member, pack, list) => {
    let samples = [
      {RescriptAtproto.StarterPackView.uri, subject},
      ...otherSamples(pack, actorDid)->Option.getOr([]),
    ]
    let count =
      RescriptAtproto.Graph.listItemCount(list)->Nullable.toOption->Option.getOr(0.0) + 1.0
    memberFromFields(
      dict{
        ...memberFields(member),
        "starterPack": Bindings.JsValue.toUnknown(
          dict{
            ...packFields(pack),
            "listItemsSample": Bindings.JsValue.toUnknown(samples),
            "list": Bindings.JsValue.toUnknown(
              dict{...listFields(list), "listItemCount": Bindings.JsValue.toUnknown(count)},
            ),
          },
        ),
        // The original creates a separate listItem object from the sample head.
        "listItem": Bindings.JsValue.toUnknown({RescriptAtproto.StarterPackView.uri, subject}),
      },
    )
  })

let removeStarterMember = (queryClient, actorDid, listUri) =>
  updateStarterMembership(queryClient, actorDid, listUri, (member, pack, list) => {
    let count = Math.max(
      0.0,
      RescriptAtproto.Graph.listItemCount(list)->Nullable.toOption->Option.getOr(1.0) - 1.0,
    )
    memberFromFields(
      dict{
        ...memberFields(member),
        "starterPack": Bindings.JsValue.toUnknown(
          dict{
            ...packFields(pack),
            "listItemsSample": Bindings.JsValue.toUnknown(otherSamples(pack, actorDid)),
            "list": Bindings.JsValue.toUnknown(
              dict{...listFields(list), "listItemCount": Bindings.JsValue.toUnknown(count)},
            ),
          },
        ),
        "listItem": Bindings.JsValue.toUnknown(Nullable.undefined),
      },
    )
  })

let delayedInvalidate = (queryClient, listUri) => Bindings.Timer.setTimeout(() => {
    queryClient
    ->Bindings.ReactQuery.invalidateQueries({queryKey: ListMembersQueries.\"RQKEY"(listUri)})
    ->ignore
    queryClient
    ->Bindings.ReactQuery.invalidateQueries({queryKey: ListMembersQueries.\"RQKEY_ALL"(listUri)})
    ->ignore
  }, 1000.0)->ignore

type record = {subject: string, list: string, createdAt: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external listItemSchema: RescriptAtproto.Client.recordSchema<record> = "listitem"

type addOptions = {
  subject?: profile,
  onSuccess?: RescriptAtproto.Client.writeRef => unit,
  onError?: Bindings.JsPromise.reason => unit,
}

type addVariables = {listUri: string, actorDid: string}

let useListMembershipAddMutation = (options: option<addOptions>) => {
  let options = options->Option.getOr({})
  let subject = options.subject
  let onSuccess = options.onSuccess
  let onError = options.onError
  let {currentAccount} = ListQueryContext.useSession()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  Bindings.ReactQuery.useSuccessErrorMutation({
    mutationFn: async ({listUri, actorDid}: addVariables) => {
      if !Bindings.JsValue.isTruthy(currentAccount) {
        JsError.throwWithMessage("Not signed in")
      }
      await pdsClient->RescriptAtproto.Client.createDefault(
        listItemSchema,
        {
          subject: actorDid,
          list: listUri,
          createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
        },
      )
    },
    onSuccess: (data, variables) => {
      delayedInvalidate(queryClient, variables.listUri)
      switch subject {
      | Some(subject) if Bindings.JsValue.isTruthy(subject) =>
        addStarterMember(
          queryClient,
          variables.actorDid,
          variables.listUri,
          subject,
          RescriptAtproto.AtUri.uriStringToString(data.uri),
        )
      | _ => ()
      }
      switch onSuccess {
      | Some(cb) => cb(data)->ignore
      | None => ()
      }
    },
    onError,
  })
}

type removeOptions = {
  onSuccess?: Nullable.t<unit> => unit,
  onError?: Bindings.JsPromise.reason => unit,
}

type removeVariables = {listUri: string, actorDid: string, membershipUri: string}

let useListMembershipRemoveMutation = (options: option<removeOptions>) => {
  let options = options->Option.getOr({})
  let onSuccess = options.onSuccess
  let onError = options.onError
  let {currentAccount} = ListQueryContext.useSession()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  Bindings.ReactQuery.useSuccessErrorMutation({
    mutationFn: async ({membershipUri}: removeVariables) => {
      let account = switch currentAccount {
      | Nullable.Value(account) => account
      | _ => JsError.throwWithMessage("Not signed in")
      }
      let _ = await pdsClient->RescriptAtproto.Client.delete(
        listItemSchema,
        {
          repo: account.did,
          rkey: membershipUri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkeySafe,
        },
      )
    },
    onSuccess: (_, variables) => {
      delayedInvalidate(queryClient, variables.listUri)
      removeStarterMember(queryClient, variables.actorDid, variables.listUri)
      switch onSuccess {
      | Some(cb) => cb(Nullable.undefined)->ignore
      | None => ()
      }
    },
    onError,
  })
}
