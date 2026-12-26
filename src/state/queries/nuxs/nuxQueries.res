type nux = NuxUtil.appNux

@tag("status")
type state =
  | @as("ready") Ready({nuxs: array<nux>})
  | @as("error") Error({nuxs: unit})
  | @as("loading") Loading({nuxs: unit})

@tag("status")
type single =
  | @as("ready") Resolved({nux: option<nux>})
  | @as("error") SingleError({nux: unit})
  | @as("loading") SingleLoading({nux: unit})

type appState = {nuxs: Nullable.t<array<NuxUtil.raw>>}
type preferences = {bskyAppState: Nullable.t<appState>}
type query = {data: Nullable.t<preferences>, isSuccess: bool, isError: bool}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/state/queries/preferences")
external preferencesQueryKey: ReactQuery.queryKey = "preferencesQueryKey"

let \"Nux" = Definitions.\"Nux"
let saveNuxMutationKey = ["saveNux"]

let useNuxs = (): state => {
  let query = usePreferencesQuery()
  let data = query.data
  let isSuccess = query.isSuccess
  let isError = query.isError
  switch (isSuccess, isError) {
  | (true, _) =>
    let rawNuxs = switch data {
    | Nullable.Value(data) =>
      switch data.bskyAppState {
      | Nullable.Value(appState) => appState.nuxs
      | _ => Nullable.undefined
      }
    | _ => Nullable.undefined
    }
    switch NuxUtil.parseNuxs(rawNuxs) {
    | Nullable.Value(nuxs) => Ready({nuxs: nuxs})
    | _ => Ready({nuxs: []})
    }
  | (false, true) => Error({nuxs: ()})
  | (false, false) => Loading({nuxs: ()})
  }
}

let useNux = (id): single =>
  switch useNuxs() {
  | Ready({nuxs}) =>
    switch JsArray.findRaw(nuxs, nux => nux.id == id) {
    | Nullable.Value(nux) => Resolved({nux: Some(nux)})
    | _ => Resolved({nux: None})
    }
  | Error(_) => SingleError({nux: ()})
  | Loading(_) => SingleLoading({nux: ()})
  }

let useSaveNux = () => {
  let queryClient = ReactQuery.useQueryClient()
  let pdsClient = ListQueryContext.usePdsClient()
  ReactQuery.useRetryVariableMutation({
    mutationKey: saveNuxMutationKey,
    retry: 3,
    mutationFn: async nux => {
      let _ = await RescriptAtproto.Client.call(
        pdsClient,
        BskyPreferences.upsertNux,
        NuxUtil.serializeAppNux(nux),
      )
      let _ = await ReactQuery.invalidateQueries(queryClient, {queryKey: preferencesQueryKey})
    },
  })
}

let useResetNuxs = () => {
  let queryClient = ReactQuery.useQueryClient()
  let pdsClient = ListQueryContext.usePdsClient()
  ReactQuery.useRetryVariableMutation({
    retry: 3,
    mutationFn: async ids => {
      let _ = await RescriptAtproto.Client.call(pdsClient, BskyPreferences.removeNuxs, ids)
      let _ = await ReactQuery.invalidateQueries(queryClient, {queryKey: preferencesQueryKey})
    },
  })
}
