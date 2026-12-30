type sort = HeaderDropdown.sort
type view = HeaderDropdown.view

type result = {
  isLoaded: bool,
  isSaving: bool,
  sort: sort,
  setSort: string => unit,
  view: view,
  setView: view => unit,
}

let normalizeSort = (sort: option<string>): sort =>
  switch sort {
  | Some("oldest") => #oldest
  | Some("newest") => #newest
  | _ => #top
  }

type viewInput = {treeViewEnabled: bool}
let normalizeView = ({treeViewEnabled}: viewInput): view => treeViewEnabled ? #tree : #linear

type serverPrefs = {
  sort: Nullable.t<string>,
  @as("lab_treeViewEnabled") treeViewEnabled: Nullable.t<bool>,
}

type preferences = {threadViewPrefs: Nullable.t<serverPrefs>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => ReactQuery.fullQueryResult<preferences> =
  "usePreferencesQuery"

@get external serverSort: serverPrefs => Nullable.t<string> = "sort"
@get external serverTree: serverPrefs => Nullable.t<bool> = "lab_treeViewEnabled"

@module("react")
external useServerPrefsState: Nullable.t<serverPrefs> => (
  Nullable.t<serverPrefs>,
  Nullable.t<serverPrefs> => unit,
) = "useState"

type savedPrefs = {sort: sort, @as("lab_treeViewEnabled") treeViewEnabled: bool}

type mutationOptions = {
  onSuccess: (unit, savedPrefs) => unit,
  onError: JsPromise.reason => unit,
}

@module("#/state/queries/preferences")
external useSetThreadViewPreferencesMutation: mutationOptions => ReactQuery.variableMutationResult<
  savedPrefs,
  unit,
> = "useSetThreadViewPreferencesMutation"

type options = {save: Nullable.t<bool>}
@get external saveOption: options => Nullable.t<bool> = "save"

let useThreadPreferences = (options: option<options>) => {
  let save = switch options {
  | Some(options) => saveOption(options)
  | None => Nullable.undefined
  }
  let analytics = PostUi.useAnalytics()
  let preferences = ReactQuery.fullDataObserved(usePreferencesQuery())
  let serverPrefs = switch preferences {
  | Nullable.Value(preferences) => preferences.threadViewPrefs
  | _ => Nullable.undefined
  }
  let once = Once.useCallOnce(None)

  let initialSort = switch serverPrefs {
  | Nullable.Value(prefs) =>
    let sort = serverSort(prefs)
    JsValue.isTruthy(sort) ? Nullable.getUnsafe(sort) : "top"
  | _ => "top"
  }
  let sortState = ReactState.useVariantState(normalizeSort(Some(initialSort)))
  let sort = JsArray.pairFirst(sortState)
  let setSort = JsArray.pairSecond(sortState)
  let initialTree = switch serverPrefs {
  | Nullable.Value(prefs) => JsValue.isTruthy(serverTree(prefs))
  | _ => false
  }
  let viewState = ReactState.useVariantState(normalizeView({treeViewEnabled: initialTree}))
  let view = JsArray.pairFirst(viewState)
  let setView = JsArray.pairSecond(viewState)

  let serverState = useServerPrefsState(serverPrefs)
  let previousServerPrefs = JsArray.pairFirst(serverState)
  let setPreviousServerPrefs = JsArray.pairSecond(serverState)
  let isLoaded = JsValue.isTruthy(previousServerPrefs)
  if JsValue.isTruthy(serverPrefs) && previousServerPrefs !== serverPrefs {
    setPreviousServerPrefs(serverPrefs)
    let prefs = Nullable.getUnsafe(serverPrefs)
    setSort(normalizeSort(Nullable.toOption(serverSort(prefs))))
    setView(normalizeView({treeViewEnabled: JsValue.isTruthy(serverTree(prefs))}))
    once(
      Some(
        () =>
          PostUi.metricEvent(
            analytics,
            MetricEvent.threadPreferencesLoad,
            dict{
              "sort": JsValue.toUnknown(serverSort(prefs)),
              "view": JsValue.toUnknown(JsValue.isTruthy(serverTree(prefs)) ? #tree : #linear),
            },
          )->ignore,
      ),
    )
  }

  let userUpdatedPrefs = React.useRef(false)
  let mutation = useSetThreadViewPreferencesMutation({
    onSuccess: (_, prefs) =>
      PostUi.metricEvent(
        analytics,
        MetricEvent.threadPreferencesUpdate,
        dict{
          "sort": JsValue.toUnknown(prefs.sort),
          "view": JsValue.toUnknown(prefs.treeViewEnabled ? #tree : #linear),
        },
      )->ignore,
    onError: error =>
      PostUi.loggerErrorRaw(
        PostUi.logger(analytics),
        "useThreadPreferences failed to save",
        dict{
          "safeMessage": JsValue.toUnknown(error),
        },
      )->ignore,
  })
  let mutate = ReactQuery.variableMutateRawObserved(mutation)
  let isSaving = ReactQuery.variablePendingObserved(mutation)
  let savePrefs = React.useMemo1(
    () =>
      Debounce.effectWithOptions(
        prefs => mutate(prefs)->ignore,
        2000.0,
        {leading: true, trailing: true},
      ),
    [mutate],
  )

  ReactNavigation.useFocusEffectCleanup(
    React.useCallback1(() => () => Debounce.flushEffect(savePrefs)->ignore, [savePrefs]),
  )
  if JsValue.isTruthy(save) && userUpdatedPrefs.current {
    savePrefs({sort, treeViewEnabled: view === #tree})->ignore
    userUpdatedPrefs.current = false
  }

  let setSortWrapped = React.useCallback1(next => {
    userUpdatedPrefs.current = true
    setSort(normalizeSort(Some(next)))
  }, [setSort])
  let setViewWrapped = React.useCallback1(next => {
    userUpdatedPrefs.current = true
    setView(next)
  }, [setView])
  React.useMemo6(
    () => {isLoaded, isSaving, sort, setSort: setSortWrapped, view, setView: setViewWrapped},
    (isLoaded, isSaving, sort, setSortWrapped, view, setViewWrapped),
  )
}
