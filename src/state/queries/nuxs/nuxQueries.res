type nux = NuxUtil.appNux
type status = [#ready | #error | #loading]
type state = {nuxs: Nullable.t<array<nux>>, status: status}
type single = {nux: Nullable.t<nux>, status: status}
type appState = {nuxs: Nullable.t<array<NuxUtil.raw>>}
type preferences = {bskyAppState: Nullable.t<appState>}
type query = {data: Nullable.t<preferences>, isSuccess: bool, isError: bool}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/state/queries/preferences")
external preferencesQueryKey: ReactQuery.queryKey = "preferencesQueryKey"

let \"Nux" = Definitions.\"Nux"
let saveNuxMutationKey = ["saveNux"]

let useNuxs = () => {
  let query = usePreferencesQuery()
  let data = query.data
  let isSuccess = query.isSuccess
  let isError = query.isError
  let status = isSuccess ? #ready : isError ? #error : #loading
  switch status {
  | #ready =>
    let rawNuxs = switch data {
    | Nullable.Value(data) =>
      switch data.bskyAppState {
      | Nullable.Value(appState) => appState.nuxs
      | _ => Nullable.undefined
      }
    | _ => Nullable.undefined
    }
    let nuxs = NuxUtil.parseNuxs(rawNuxs)
    if JsValue.isTruthy(nuxs) {
      {nuxs, status}
    } else {
      {nuxs: Nullable.make([]), status}
    }
  | #error | #loading => {nuxs: Nullable.undefined, status}
  }
}

let useNux = id => {
  let result = useNuxs()
  let nuxs = result.nuxs
  let status = result.status
  switch status {
  | #ready =>
    let nux = JsArray.findRaw(Nullable.getUnsafe(nuxs), nux => nux.id == id)
    if JsValue.isTruthy(nux) {
      {nux, status}
    } else {
      {nux: Nullable.undefined, status}
    }
  | #error | #loading => {nux: Nullable.undefined, status}
  }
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
