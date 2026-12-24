type listView = RescriptAtproto.Graph.listView
type getListResult = FeedSourceInfo.listResult

@module("#/lib/async/until")
external until: (
  int,
  float,
  (Nullable.t<'result>, Bindings.JsPromise.reason) => bool,
  unit => promise<'result>,
) => promise<bool> = "until"

// Retain the native until boundary: its callback receives the original rejection.
let whenAppViewReady = async (client, uri, fn) => {
  let _ = await until(5, 1000.0, fn, () =>
    client->RescriptAtproto.Client.call(FeedSourceInfo.getList, {list: uri, limit: 1})
  )
}

let \"RQKEY_ROOT" = ListQueryKeys.root
let \"RQKEY" = ListQueryKeys.key

let useListQuery = uri => {
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useEnabledStaleQuery({
    staleTime: ListQueryContext.oneMinute,
    queryKey: \"RQKEY"(
      switch uri {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) => uri
      | _ => ""
      },
    ),
    queryFn: async () => {
      let uri = switch uri {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) => uri
      | _ => JsError.throwWithMessage("URI not provided")
      }
      let {list} = await client->RescriptAtproto.Client.call(
        FeedSourceInfo.getList,
        {list: uri, limit: 1},
      )
      list
    },
    enabled: Bindings.JsValue.isTruthy(uri),
  })
}

type optOutRecord = {subject: string, createdAt: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external referenceOptOut: RescriptAtproto.Client.recordSchema<optOutRecord> = "referencelistoptout"

type optOutProps = {
  list: listView,
  onError: Bindings.JsPromise.reason => unit,
  onSuccess?: [#optOut | #undo] => unit,
}

type optOutVariables = {referenceListOptOut: Nullable.t<string>}
type optOutResult = {referenceListOptOut: Nullable.t<string>, didObserveRequestedState: bool}
type optOutContext = {previous: Nullable.t<listView>}

// Keep the existing open native object-spread semantics; no SDK fields discarded.
external listFields: listView => dict<unknown> = "%identity"
external viewerFields: RescriptAtproto.Graph.listViewer => dict<unknown> = "%identity"
external listFromFields: dict<unknown> => listView = "%identity"

let updateOptOut = (current, next) => {
  switch current {
  | Nullable.Value(list) =>
    let viewer = switch RescriptAtproto.Graph.listViewer(list) {
    | Nullable.Value(viewer) => viewerFields(viewer)
    | _ => dict{}
    }
    Nullable.make(
      listFromFields(
        dict{
          ...listFields(list),
          "viewer": Bindings.JsValue.toUnknown(
            dict{
              ...viewer,
              "referenceListOptOut": Bindings.JsValue.toUnknown(next),
            },
          ),
        },
      ),
    )
  | _ => current
  }
}

let rawViewer = (result: Nullable.t<getListResult>) =>
  switch result {
  | Nullable.Value({list}) => RescriptAtproto.Graph.listViewer(list)
  | _ => Nullable.undefined
  }

let observedOptOut = result =>
  switch rawViewer(result) {
  | Nullable.Value(viewer) => viewer.referenceListOptOut
  | _ => Nullable.undefined
  }

let useReferenceListOptOutMutation = (props: optOutProps) => {
  let {list, onError} = props
  let onSuccess = props.onSuccess
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  Bindings.ReactQuery.useOptimisticMutation({
    mutationFn: async (variables: optOutVariables) => {
      let reference = variables.referenceListOptOut
      let nextOptOut = ref(Nullable.undefined)
      switch reference {
      | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) =>
        let _ = await pdsClient->RescriptAtproto.Client.delete(
          referenceOptOut,
          {
            repo: RescriptAtproto.Client.assertDid(pdsClient),
            rkey: uri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkeySafe,
          },
        )
      | _ =>
        let result = await pdsClient->RescriptAtproto.Client.createDefault(
          referenceOptOut,
          {
            subject: RescriptAtproto.Graph.listUri(list),
            createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
          },
        )
        nextOptOut := Nullable.make(RescriptAtproto.AtUri.uriStringToString(result.uri))
      }
      let didObserveRequestedState = await until(
        5,
        1000.0,
        (value, error) => {
          if Bindings.JsValue.isTruthy(error) {
            false
          } else {
            let observed = observedOptOut(value)
            let observedState = Bindings.JsValue.isTruthy(reference)
              ? !Bindings.JsValue.isTruthy(observed)
              : Bindings.JsValue.isTruthy(observed)
            if observedState {
              nextOptOut := observed
            }
            observedState
          }
        },
        async () =>
          await appviewClient->RescriptAtproto.Client.call(
            FeedSourceInfo.getList,
            {list: RescriptAtproto.Graph.listUri(list), limit: 1},
          ),
      )
      {referenceListOptOut: nextOptOut.contents, didObserveRequestedState}
    },
    onMutate: async (variables: optOutVariables) => {
      let queryKey = \"RQKEY"(RescriptAtproto.Graph.listUri(list))
      await queryClient->Bindings.ReactQuery.cancelQueries({queryKey: queryKey})
      let previous = queryClient->Bindings.ReactQuery.getQueryData(queryKey)
      queryClient
      ->Bindings.ReactQuery.updateQueryData(queryKey, current =>
        updateOptOut(
          current,
          Bindings.JsValue.isTruthy(variables.referenceListOptOut)
            ? Nullable.undefined
            : Nullable.make(
                `at://${RescriptAtproto.Client.assertDid(
                    pdsClient,
                  )}/app.bsky.graph.referencelistoptout/pending`,
              ),
        )
      )
      ->ignore
      {previous: previous}
    },
    onSuccess: (result: optOutResult, variables: optOutVariables) => {
      queryClient
      ->Bindings.ReactQuery.updateQueryData(
        \"RQKEY"(RescriptAtproto.Graph.listUri(list)),
        current => updateOptOut(current, result.referenceListOptOut),
      )
      ->ignore
      switch onSuccess {
      | Some(cb) =>
        cb(Bindings.JsValue.isTruthy(variables.referenceListOptOut) ? #undo : #optOut)->ignore
      | None => ()
      }
    },
    onError: (error, _, context: Nullable.t<optOutContext>) => {
      switch context {
      | Nullable.Value({previous: Nullable.Value(previous)}) =>
        queryClient
        ->Bindings.ReactQuery.setQueryData(\"RQKEY"(RescriptAtproto.Graph.listUri(list)), previous)
        ->ignore
      | _ => ()
      }
      onError(error)
    },
    onSettled: data =>
      queryClient
      ->Bindings.ReactQuery.invalidateWithRefetchType({
        queryKey: \"RQKEY"(RescriptAtproto.Graph.listUri(list)),
        refetchType: switch data {
        | Nullable.Value(result) if !result.didObserveRequestedState => #none
        | _ => #active
        },
      })
      ->ignore,
  })
}

type imageMeta = {path: string, mime: string}
type blobRef = RescriptAtproto.BlobRef.t
type uploadResult = {blob: blobRef}

@module("#/lib/api")
external uploadBlob: (RescriptAtproto.Client.t, string, string) => promise<uploadResult> =
  "uploadBlob"

type listRecord = {
  purpose: string,
  mutable name: string,
  mutable description: string,
  mutable descriptionFacets: option<array<Bindings.RichText.facet>>,
  mutable avatar: Nullable.t<blobRef>,
  createdAt: string,
}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external listSchema: RescriptAtproto.Client.recordSchema<listRecord> = "list"

type createParams = {
  purpose: string,
  name: string,
  description: string,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  avatar: Nullable.t<imageMeta>,
}

@get external requiredAccountDid: Nullable.t<ListQueryContext.account> => string = "did"

let accountOrThrow = account =>
  switch account {
  | Nullable.Value(account) => account
  | _ => JsError.throwWithMessage("Not signed in")
  }

let invalidateOwnedLists = (queryClient, currentAccount) => {
  MyListsQueries.invalidate(queryClient, None)
  queryClient
  ->Bindings.ReactQuery.invalidateQueries({
    queryKey: ProfileListsQueries.\"RQKEY"(requiredAccountDid(currentAccount)),
  })
  ->ignore
}

let useListCreateMutation = () => {
  let {currentAccount} = ListQueryContext.useSession()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  Bindings.ReactQuery.useSuccessMutation({
    mutationFn: async (params: createParams) => {
      let _ = accountOrThrow(currentAccount)
      if (
        params.purpose != "app.bsky.graph.defs#curatelist" &&
          params.purpose != "app.bsky.graph.defs#modlist"
      ) {
        JsError.throwWithMessage("Invalid list purpose: must be curatelist or modlist")
      }
      let record: listRecord = {
        purpose: params.purpose,
        name: params.name,
        description: params.description,
        descriptionFacets: params.descriptionFacets,
        avatar: Nullable.undefined,
        createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
      }
      switch params.avatar {
      | Nullable.Value(avatar) =>
        let {blob} = await uploadBlob(pdsClient, avatar.path, avatar.mime)
        record.avatar = Nullable.make(blob)
      | _ => ()
      }
      let res = await pdsClient->RescriptAtproto.Client.createDefault(listSchema, record)
      await whenAppViewReady(appviewClient, RescriptAtproto.AtUri.uriStringToString(res.uri), (
        value,
        _,
      ) =>
        switch value {
        | Nullable.Value({list}) => typeof(RescriptAtproto.Graph.listUri(list)) == #string
        | _ => false
        }
      )
      res
    },
    onSuccess: (_, _) => invalidateOwnedLists(queryClient, currentAccount),
  })
}

type metadataParams = {
  uri: string,
  name: string,
  description: string,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  avatar: Nullable.t<imageMeta>,
}

type putParams = {repo: string, collection: string, rkey: string, record: listRecord}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: RescriptAtproto.Client.method<putParams, RescriptAtproto.Client.writeRef> =
  "putRecord"

let useListMetadataMutation = () => {
  let {currentAccount} = ListQueryContext.useSession()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  Bindings.ReactQuery.useSuccessMutation({
    mutationFn: async (params: metadataParams) => {
      let parsed = RescriptAtproto.AtUri.make(params.uri)
      let hostname = RescriptAtproto.AtUri.hostname(parsed)
      let rkey = RescriptAtproto.AtUri.rkey(parsed)
      let account = accountOrThrow(currentAccount)
      if account.did != hostname {
        JsError.throwWithMessage("You do not own this list")
      }
      let {value: record} = await pdsClient->RescriptAtproto.Client.get(
        listSchema,
        {repo: account.did, rkey},
      )
      record.name = params.name
      record.description = params.description
      record.descriptionFacets = params.descriptionFacets
      switch params.avatar {
      | Nullable.Value(avatar) =>
        let {blob} = await uploadBlob(pdsClient, avatar.path, avatar.mime)
        record.avatar = Nullable.make(blob)
      | Null => record.avatar = Nullable.undefined
      | Undefined => ()
      }
      let res = await pdsClient->RescriptAtproto.Client.call(
        putRecord,
        {repo: account.did, collection: "app.bsky.graph.list", rkey, record},
      )
      await whenAppViewReady(appviewClient, RescriptAtproto.AtUri.uriStringToString(res.uri), (
        value,
        _,
      ) =>
        switch value {
        | Nullable.Value({list}) =>
          RescriptAtproto.Graph.listName(list) == record.name &&
            RescriptAtproto.Graph.listDescription(list) === Nullable.make(record.description)
        | _ => false
        }
      )
      res
    },
    onSuccess: (_, variables) => {
      invalidateOwnedLists(queryClient, currentAccount)
      queryClient
      ->Bindings.ReactQuery.invalidateQueries({queryKey: \"RQKEY"(variables.uri)})
      ->ignore
      queryClient
      ->Bindings.ReactQuery.invalidateQueries({queryKey: [FeedQueries.\"FEED_INFO_RQKEY_ROOT"]})
      ->ignore
    },
  })
}

type listItemRecord = {list: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external listItemSchema: RescriptAtproto.Client.recordSchema<listItemRecord> = "listitem"

type deleteWrite = {
  @as("$type") tag: [#"com.atproto.repo.applyWrites#delete"],
  collection: string,
  rkey: string,
}

type applyWritesParams = {repo: string, writes: array<deleteWrite>}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external applyWrites: RescriptAtproto.Client.method<applyWritesParams, unknown> = "applyWrites"

type uriProps = {uri: string}

let useListDeleteMutation = () => {
  let {currentAccount} = ListQueryContext.useSession()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  Bindings.ReactQuery.useSuccessMutation({
    mutationFn: async ({uri}: uriProps) =>
      switch currentAccount {
      | Nullable.Value(account) =>
        let cursor = ref(None)
        let listItemUris = ref([])
        for _i in 0 to 99 {
          let res = await pdsClient->RescriptAtproto.Client.list(
            listItemSchema,
            {repo: account.did, cursor: cursor.contents, limit: 100},
          )
          listItemUris :=
            listItemUris.contents->Array.concat(
              res.records
              ->Array.filter(record => record.value.list == uri)
              ->Array.map(record => RescriptAtproto.AtUri.uriStringToString(record.uri)),
            )
          cursor := res.cursor
          if !Bindings.JsValue.isTruthy(cursor.contents) {
            break
          }
        }
        let createDel = uri => {
          let parsed = RescriptAtproto.AtUri.make(uri)
          {
            tag: #"com.atproto.repo.applyWrites#delete",
            collection: RescriptAtproto.AtUri.collectionSafe(parsed),
            rkey: RescriptAtproto.AtUri.rkeySafe(parsed),
          }
        }
        let writes = listItemUris.contents->Array.map(createDel)->Array.concat([createDel(uri)])
        let chunks = Array.fromInitializer(~length=(writes->Array.length + 9) / 10, i =>
          writes->Array.slice(~start=i * 10, ~end=(i + 1) * 10)
        )
        for writes of chunks {
          let _ = await pdsClient->RescriptAtproto.Client.call(
            applyWrites,
            {repo: account.did, writes},
          )
        }
        await whenAppViewReady(appviewClient, uri, (value, _) => !Bindings.JsValue.isTruthy(value))
      | _ => ()
      },
    onSuccess: (_, _) => invalidateOwnedLists(queryClient, currentAccount),
  })
}

type muteProps = {uri: string, mute: bool}

let useListMuteMutation = () => {
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useSuccessMutation({
    mutationFn: async ({uri, mute}: muteProps) => {
      let _ = await appviewClient->RescriptAtproto.Client.call(
        mute ? Bindings.GraphActions.muteActorList : Bindings.GraphActions.unmuteActorList,
        {list: uri},
      )
      await whenAppViewReady(appviewClient, uri, (value, _) => {
        let muted = switch rawViewer(value) {
        | Nullable.Value(viewer) => Bindings.JsValue.isTruthy(viewer.muted)
        | _ => false
        }
        muted == mute
      })
    },
    onSuccess: (_, {uri}) =>
      queryClient->Bindings.ReactQuery.invalidateQueries({queryKey: \"RQKEY"(uri)})->ignore,
  })
}

type blockProps = {uri: string, block: bool}

let useListBlockMutation = () => {
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  Bindings.ReactQuery.useSuccessMutation({
    mutationFn: async ({uri, block}: blockProps) => {
      let _ = await pdsClient->RescriptAtproto.Client.call(
        block ? Bindings.GraphActions.blockActorList : Bindings.GraphActions.unblockActorList,
        {list: uri},
      )
      await whenAppViewReady(appviewClient, uri, (value, _) => {
        let blocked = switch rawViewer(value) {
        | Nullable.Value(viewer) => viewer.blocked
        | _ => Nullable.undefined
        }
        block ? typeof(blocked) == #string : !Bindings.JsValue.isTruthy(blocked)
      })
    },
    onSuccess: (_, {uri}) =>
      queryClient->Bindings.ReactQuery.invalidateQueries({queryKey: \"RQKEY"(uri)})->ignore,
  })
}
