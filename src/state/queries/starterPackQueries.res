type pack = StarterPackQueryContext.pack
type keyArgs = {uri: option<string>, did: option<string>, rkey: option<string>}
let rqkeyRoot = "starter-pack"

let rqkey = ({uri, did, rkey}: keyArgs) =>
  switch uri {
  | Some(uri) if uri->String.startsWith("https://") || uri->String.startsWith("at://") =>
    switch StarterPack.parseStarterPackUri(Nullable.make(uri)) {
    | Null.Value(parsed) => (rqkeyRoot, Some(parsed.name), Some(parsed.rkey))
    | Null.Null => (rqkeyRoot, None, None)
    }
  | _ => (rqkeyRoot, did, rkey)
  }

@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

let useStarterPackQuery = ({uri, did, rkey}: keyArgs) => {
  let client = ListQueryContext.useAppviewClient()
  Bindings.ReactQuery.useEnabledStaleQuery({
    queryKey: rqkey(
      Bindings.JsValue.isTruthy(uri) ? {uri, did: None, rkey: None} : {uri: None, did, rkey},
    ),
    queryFn: async () => {
      let atUri = switch uri {
      | Some(atUri) if Bindings.JsValue.isTruthy(atUri) =>
        if atUri->String.startsWith("at://") {
          Nullable.make(atUri)
        } else {
          switch StarterPack.httpStarterPackUriToAtUri(Nullable.make(atUri)) {
          | Null.Value(value) => Nullable.make(value)
          | Null.Null => Nullable.null
          }
        }
      | _ =>
        Nullable.make(`at://${String.make(did)}/app.bsky.graph.starterpack/${String.make(rkey)}`)
      }
      let result = await client->RescriptAtproto.Client.call(
        StarterPackQueryContext.getStarterPack,
        {starterPack: atUri},
      )
      result.starterPack
    },
    enabled: Bindings.JsValue.isTruthy(uri) ||
    (Bindings.JsValue.isTruthy(did) && Bindings.JsValue.isTruthy(rkey)),
    staleTime: fiveMinutes,
  })
}

type invalidation = {queryClient: Bindings.ReactQuery.client, did: string, rkey: string}

let invalidateStarterPack = async ({queryClient, did, rkey}: invalidation) => {
  let _ = await queryClient->Bindings.ReactQuery.invalidateQueries({
    queryKey: rqkey({uri: None, did: Some(did), rkey: Some(rkey)}),
  })
}

@get external requiredParsedName: Null.t<StarterPack.parsed> => string = "name"
@get external requiredParsedRkey: Null.t<StarterPack.parsed> => string = "rkey"
@get external requiredList: pack => RescriptAtproto.Graph.listView = "list"

type optOutProps = {
  starterPack: pack,
  onError: Bindings.JsPromise.reason => unit,
  onSuccess: Nullable.t<[#optOut | #undo] => unit>,
}

type optOutVariables = {referenceListOptOut: Nullable.t<string>}
type optOutResult = {referenceListOptOut: Nullable.t<string>, didObserveRequestedState: bool}
type optOutContext = {previous: Nullable.t<pack>}
external packFields: pack => dict<unknown> = "%identity"
external packFromFields: dict<unknown> => pack = "%identity"

let updateOptOut = (current, next) =>
  switch current {
  | Nullable.Value(pack) =>
    switch RescriptAtproto.StarterPackView.listView(pack) {
    | Nullable.Value(_) =>
      Nullable.make(
        packFromFields(
          dict{
            ...packFields(pack),
            "list": Bindings.JsValue.toUnknown(
              ReferenceListOptOutCache.updateWith(
                RescriptAtproto.StarterPackView.listView(pack),
                next,
              ),
            ),
          },
        ),
      )
    | _ => current
    }
  | _ => current
  }

let observedOptOut = (value: Nullable.t<StarterPackQueryContext.getPackResult>) =>
  switch value {
  | Nullable.Value(result) =>
    switch RescriptAtproto.StarterPackView.listView(result.starterPack) {
    | Nullable.Value(list) =>
      switch RescriptAtproto.Graph.listViewer(list) {
      | Nullable.Value(viewer) => viewer.referenceListOptOut
      | _ => Nullable.undefined
      }
    | _ => Nullable.undefined
    }
  | _ => Nullable.undefined
  }

let useReferenceListOptOutMutation = (props: optOutProps) => {
  let {starterPack, onError} = props
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let parsed = StarterPack.parseStarterPackUri(
    Nullable.make(RescriptAtproto.StarterPackView.uri(starterPack)),
  )
  let queryKey = rqkey({
    uri: None,
    did: Some(requiredParsedName(parsed)),
    rkey: Some(requiredParsedRkey(parsed)),
  })
  Bindings.ReactQuery.useOptimisticMutation({
    mutationFn: async (variables: optOutVariables) => {
      let list = switch RescriptAtproto.StarterPackView.listView(starterPack) {
      | Nullable.Value(list) => list
      | _ => JsError.throwWithMessage("Starter Pack does not have a reference list")
      }
      let reference = variables.referenceListOptOut
      let nextOptOut = ref(Nullable.undefined)
      switch reference {
      | Nullable.Value(uri) if Bindings.JsValue.isTruthy(uri) =>
        let _ = await pdsClient->RescriptAtproto.Client.delete(
          ReferenceListOptOutCache.recordSchema,
          {
            repo: RescriptAtproto.Client.assertDid(pdsClient),
            rkey: uri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkeySafe,
          },
        )
      | _ =>
        let result = await pdsClient->RescriptAtproto.Client.createDefault(
          ReferenceListOptOutCache.recordSchema,
          {
            subject: RescriptAtproto.Graph.listUri(list),
            createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
          },
        )
        nextOptOut := Nullable.make(RescriptAtproto.AtUri.uriStringToString(result.uri))
      }
      let didObserveRequestedState = await StarterPackQueryContext.until(
        5,
        1000.0,
        (value, error) => {
          if Bindings.JsValue.isTruthy(error) {
            false
          } else {
            let observed = observedOptOut(value)
            // AppView ignores duplicate records. Trust the indexed viewer state.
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
            StarterPackQueryContext.getStarterPack,
            {starterPack: Nullable.make(RescriptAtproto.StarterPackView.uri(starterPack))},
          ),
      )
      {referenceListOptOut: nextOptOut.contents, didObserveRequestedState}
    },
    onMutate: async (variables: optOutVariables) => {
      await queryClient->Bindings.ReactQuery.cancelQueries({queryKey: queryKey})
      let previous = queryClient->Bindings.ReactQuery.getQueryData(queryKey)
      queryClient
      ->Bindings.ReactQuery.updateQueryData(queryKey, current =>
        updateOptOut(current, () =>
          Bindings.JsValue.isTruthy(variables.referenceListOptOut)
            ? Nullable.undefined
            : Nullable.make(
                `at://${RescriptAtproto.Client.assertDid(
                    pdsClient,
                  )}/app.bsky.graph.referencelistoptout/pending`,
              )
        )
      )
      ->ignore
      {previous: previous}
    },
    onSuccess: (result: optOutResult, variables: optOutVariables) => {
      queryClient
      ->Bindings.ReactQuery.updateQueryData(queryKey, current =>
        updateOptOut(current, () => result.referenceListOptOut)
      )
      ->ignore
      ListMembersQueries.invalidateListMembersQuery({
        queryClient,
        uri: requiredList(starterPack)->RescriptAtproto.Graph.listUri,
      })->ignore
      switch props.onSuccess {
      | Nullable.Value(cb) =>
        cb(Bindings.JsValue.isTruthy(variables.referenceListOptOut) ? #undo : #optOut)->ignore
      | _ => ()
      }
    },
    onError: (error, _, context: Nullable.t<optOutContext>) => {
      switch context {
      | Nullable.Value({previous: Nullable.Value(previous)}) =>
        queryClient->Bindings.ReactQuery.setQueryData(queryKey, previous)->ignore
      | _ => ()
      }
      onError(error)->ignore
    },
    onSettled: data =>
      queryClient
      ->Bindings.ReactQuery.invalidateWithRefetchType({
        queryKey,
        refetchType: switch data {
        | Nullable.Value(result) if !result.didObserveRequestedState => #none
        | _ => #active
        },
      })
      ->ignore,
  })
}

type basicList = {
  uri: string,
  cid: string,
  name: string,
  purpose: [#"app.bsky.graph.defs#referencelist"],
}

let precacheStarterPack = (queryClient, starterPack: pack) => {
  switch LexiconBindings.asType(
    LexiconBindings.starterPack,
    RescriptAtproto.StarterPackView.record(starterPack),
  ) {
  | Nullable.Value(record) =>
    let view = switch LexiconBindings.isType(LexiconBindings.starterPackView, starterPack) {
    | true => Some(starterPack)
    | false
      if LexiconBindings.isType(LexiconBindings.starterPackViewBasic, starterPack) &&
      LexiconBindings.matches(LexiconBindings.starterPack, record) =>
      let feeds = switch record.feeds {
      | Nullable.Value(feeds) =>
        Some(
          feeds->Array.filterMap(value =>
            LexiconBindings.asMatch(LexiconBindings.generatorView, value)->Nullable.toOption
          ),
        )
      | _ => None
      }
      let list: basicList = {
        uri: record.list,
        cid: "",
        name: record.name,
        purpose: #"app.bsky.graph.defs#referencelist",
      }
      Some(
        packFromFields(
          dict{
            ...packFields(starterPack),
            "$type": Bindings.JsValue.toUnknown("app.bsky.graph.defs#starterPackView"),
            "list": Bindings.JsValue.toUnknown(list),
            "feeds": Bindings.JsValue.toUnknown(feeds),
          },
        ),
      )
    | false => None
    }
    switch view {
    | Some(view) =>
      queryClient
      ->Bindings.ReactQuery.setQueryData(
        rqkey({uri: Some(RescriptAtproto.StarterPackView.uri(starterPack)), did: None, rkey: None}),
        view,
      )
      ->ignore
    | None => ()
    }
  | _ => ()
  }
}

type profile = Bindings.ProfileModeration.view
type feed = RescriptAtproto.FeedView.t

type createParams = {
  name: string,
  description: option<string>,
  profiles: array<profile>,
  feeds: Nullable.t<array<feed>>,
}

type editParams = {
  name: string,
  description: option<string>,
  profiles: array<profile>,
  feeds: Nullable.t<array<feed>>,
  currentStarterPack: pack,
  currentListItems: array<RescriptAtproto.Graph.listItemView>,
}

type createCallbacks = {
  onSuccess: RescriptAtproto.Client.writeRef => unit,
  onError: Bindings.JsPromise.reason => unit,
}

type completionCallbacks = {onSuccess: unit => unit, onError: Bindings.JsPromise.reason => unit}
type feedRef = {uri: string}

type createRecord = {
  name: string,
  description: option<string>,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  list: option<string>,
  feeds: option<array<feedRef>>,
  createdAt: string,
}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external starterPackSchema: RescriptAtproto.Client.recordSchema<createRecord> = "starterpack"

let invalidateActorStarterPacks = (queryClient, pdsClient) =>
  ActorStarterPacksQueries.invalidateActorStarterPacksQuery({
    queryClient,
    did: RescriptAtproto.Client.assertDid(pdsClient),
  })

let useCreateStarterPackMutation = ({onSuccess, onError}: createCallbacks) => {
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  Bindings.ReactQuery.useAsyncSuccessErrorMutation({
    mutationFn: async ({name, description, feeds, profiles}: createParams) => {
      // The appview resolves mentions; the public fallback works while logged out.
      let descriptionFacets = switch description {
      | Some(description) if Bindings.JsValue.isTruthy(description) =>
        let rt = Bindings.RichText.makeText({text: description})
        let _ = await rt->Bindings.RichText.detectFacets(appviewClient)
        Bindings.RichText.facets(rt)
      | _ => None
      }
      let listRes = await GenerateStarterPack.createStarterPackList({
        name,
        ?description,
        profiles,
        ?descriptionFacets,
        client: pdsClient,
      })
      let list = switch Nullable.make(listRes) {
      | Nullable.Value(value) => Some(RescriptAtproto.AtUri.uriStringToString(value.uri))
      | _ => None
      }
      await pdsClient->RescriptAtproto.Client.createDefault(
        starterPackSchema,
        {
          name,
          description,
          descriptionFacets,
          list,
          feeds: feeds
          ->Nullable.toOption
          ->Option.map(views =>
            views->Array.map(view => {uri: RescriptAtproto.FeedView.uri(view)})
          ),
          createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
        },
      )
    },
    onSuccess: async (data, _) => {
      await StarterPackQueryContext.whenAppViewReady(
        appviewClient,
        RescriptAtproto.AtUri.uriStringToString(data.uri),
        StarterPackQueryContext.hasPackUri,
      )
      await invalidateActorStarterPacks(queryClient, pdsClient)
      onSuccess(data)->ignore
    },
    onError: error => onError(error)->ignore,
  })
}

type removeListItem = {
  @as("$type") tag: [#"com.atproto.repo.applyWrites#delete"],
  collection: [#"app.bsky.graph.listitem"],
  rkey: string,
}

type newListItem = {
  @as("$type") tag: [#"app.bsky.graph.listitem"],
  subject: string,
  list: option<string>,
  createdAt: string,
}

type addListItem = {
  @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
  collection: [#"app.bsky.graph.listitem"],
  value: newListItem,
}

type writes<'write> = {repo: string, writes: array<'write>}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external applyWrites: RescriptAtproto.Client.method<writes<'write>, unknown> = "applyWrites"

type editedRecord = {
  @as("$type") tag: [#"app.bsky.graph.starterpack"],
  name: string,
  description: option<string>,
  descriptionFacets: option<array<Bindings.RichText.facet>>,
  list: option<string>,
  feeds: Nullable.t<array<feed>>,
  createdAt: string,
  updatedAt: string,
}

type putParams = {
  repo: string,
  collection: [#"app.bsky.graph.starterpack"],
  rkey: string,
  record: editedRecord,
}

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: RescriptAtproto.Client.method<putParams, unknown> = "putRecord"

let subjectDid = item =>
  item->RescriptAtproto.Graph.listItemSubject->RescriptAtproto.Graph.subjectDid

let listUri = pack =>
  RescriptAtproto.StarterPackView.listView(pack)
  ->Nullable.toOption
  ->Option.map(RescriptAtproto.Graph.listUri)

let chunks50 = items =>
  Array.fromInitializer(~length=(items->Array.length + 49) / 50, i =>
    items->Array.slice(~start=i * 50, ~end=(i + 1) * 50)
  )

let useEditStarterPackMutation = ({onSuccess, onError}: completionCallbacks) => {
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  Bindings.ReactQuery.useAsyncSuccessErrorMutation({
    mutationFn: async (
      {name, description, feeds, profiles, currentStarterPack, currentListItems}: editParams,
    ) => {
      let descriptionFacets = switch description {
      | Some(description) if Bindings.JsValue.isTruthy(description) =>
        let rt = Bindings.RichText.makeText({text: description})
        let _ = await rt->Bindings.RichText.detectFacets(appviewClient)
        Bindings.RichText.facets(rt)
      | _ => None
      }
      let record = switch LexiconBindings.asType(
        LexiconBindings.starterPack,
        RescriptAtproto.StarterPackView.record(currentStarterPack),
      ) {
      | Nullable.Value(record) => record
      | _ => JsError.throwWithMessage("Invalid Starter Pack")
      }
      let removedItems =
        currentListItems->Array.filter(item =>
          Nullable.make(subjectDid(item)) !== RescriptAtproto.Client.did(pdsClient) &&
            !(
              profiles->Array.some(profile =>
                Bindings.ProfileModeration.did(profile) == subjectDid(item) &&
                  Bindings.JsValue.isTruthy(Bindings.ProfileModeration.did(profile))
              )
            )
        )
      if removedItems->Array.length != 0 {
        for chunk of chunks50(removedItems) {
          let _ = await pdsClient->RescriptAtproto.Client.call(
            applyWrites,
            {
              repo: RescriptAtproto.Client.assertDid(pdsClient),
              writes: chunk->Array.map((item): removeListItem => {
                tag: #"com.atproto.repo.applyWrites#delete",
                collection: #"app.bsky.graph.listitem",
                rkey: item
                ->RescriptAtproto.Graph.listItemUri
                ->RescriptAtproto.AtUri.make
                ->RescriptAtproto.AtUri.rkeySafe,
              }),
            },
          )
        }
      }
      let addedProfiles =
        profiles->Array.filter(profile =>
          !(
            currentListItems->Array.some(item =>
              subjectDid(item) == Bindings.ProfileModeration.did(profile)
            )
          )
        )
      if addedProfiles->Array.length > 0 {
        for chunk of chunks50(addedProfiles) {
          let _ = await pdsClient->RescriptAtproto.Client.call(
            applyWrites,
            {
              repo: RescriptAtproto.Client.assertDid(pdsClient),
              writes: chunk->Array.map((profile): addListItem => {
                tag: #"com.atproto.repo.applyWrites#create",
                collection: #"app.bsky.graph.listitem",
                value: {
                  tag: #"app.bsky.graph.listitem",
                  subject: Bindings.ProfileModeration.did(profile),
                  list: listUri(currentStarterPack),
                  createdAt: Date.make()->Date.toISOString,
                },
              }),
            },
          )
        }
      }
      let rkey = requiredParsedRkey(
        StarterPack.parseStarterPackUri(
          Nullable.make(RescriptAtproto.StarterPackView.uri(currentStarterPack)),
        ),
      )
      let _ = await pdsClient->RescriptAtproto.Client.call(
        putRecord,
        {
          repo: RescriptAtproto.Client.assertDid(pdsClient),
          collection: #"app.bsky.graph.starterpack",
          rkey,
          record: {
            tag: #"app.bsky.graph.starterpack",
            name,
            description,
            descriptionFacets,
            list: listUri(currentStarterPack),
            // Preserve the original edit path's whole GeneratorViews, not feedItem refs.
            feeds,
            createdAt: record.createdAt,
            updatedAt: Date.make()->Date.toISOString,
          },
        },
      )
    },
    onSuccess: async (_, params: editParams) => {
      let pack = params.currentStarterPack
      let uri = RescriptAtproto.StarterPackView.uri(pack)
      let parsed = StarterPack.parseStarterPackUri(Nullable.make(uri))
      await StarterPackQueryContext.whenAppViewReady(appviewClient, uri, (value, _) => {
        let cid = switch value {
        | Nullable.Value(value) => Some(RescriptAtproto.StarterPackView.cid(value.starterPack))
        | _ => None
        }
        Some(RescriptAtproto.StarterPackView.cid(pack)) !== cid
      })
      await invalidateActorStarterPacks(queryClient, pdsClient)
      switch RescriptAtproto.StarterPackView.listView(pack) {
      | Nullable.Value(list) =>
        await ListMembersQueries.invalidateListMembersQuery({
          queryClient,
          uri: RescriptAtproto.Graph.listUri(list),
        })
      | _ => ()
      }
      await invalidateStarterPack({
        queryClient,
        did: RescriptAtproto.Client.assertDid(pdsClient),
        rkey: requiredParsedRkey(parsed),
      })
      onSuccess()->ignore
    },
    onError: error => onError(error)->ignore,
  })
}

type deleteParams = {listUri: option<string>, rkey: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external listSchema: RescriptAtproto.Client.recordSchema<unknown> = "list"

let useDeleteStarterPackMutation = ({onSuccess, onError}: completionCallbacks) => {
  let appviewClient = ListQueryContext.useAppviewClient()
  let pdsClient = ListQueryContext.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  Bindings.ReactQuery.useAsyncSuccessErrorMutation({
    mutationFn: async ({listUri, rkey}: deleteParams) => {
      let did = RescriptAtproto.Client.assertDid(pdsClient)
      switch listUri {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
        let _ = await pdsClient->RescriptAtproto.Client.delete(
          listSchema,
          {repo: did, rkey: uri->RescriptAtproto.AtUri.make->RescriptAtproto.AtUri.rkeySafe},
        )
      | _ => ()
      }
      let _ = await pdsClient->RescriptAtproto.Client.delete(starterPackSchema, {repo: did, rkey})
    },
    onSuccess: async (_, {listUri, rkey}: deleteParams) => {
      let uri = StarterPack.createStarterPackUri({
        did: RescriptAtproto.Client.assertDid(pdsClient),
        rkey,
      })->RescriptAtproto.AtUri.uriStringToString
      if Bindings.JsValue.isTruthy(uri) {
        await StarterPackQueryContext.whenAppViewReady(appviewClient, uri, (value, _) =>
          switch value {
          | Nullable.Value(result) => !Bindings.JsValue.isTruthy(result.starterPack)
          | _ => true
          }
        )
      }
      switch listUri {
      | Some(uri) if Bindings.JsValue.isTruthy(uri) =>
        await ListMembersQueries.invalidateListMembersQuery({queryClient, uri})
      | _ => ()
      }
      await invalidateActorStarterPacks(queryClient, pdsClient)
      await invalidateStarterPack({
        queryClient,
        did: RescriptAtproto.Client.assertDid(pdsClient),
        rkey,
      })
      onSuccess()->ignore
    },
    onError: error => onError(error)->ignore,
  })
}
