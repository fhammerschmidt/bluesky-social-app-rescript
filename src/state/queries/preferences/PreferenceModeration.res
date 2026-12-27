module Profile = ProfileModeration
module Client = RescriptAtproto.Client

type options = {excludeNonConfigurableLabelers?: bool}

type labelersQuery = {
  isLoading: bool,
  error: Nullable.t<JsPromise.reason>,
  data: Nullable.t<array<Profile.labeler>>,
  refetch: unit => promise<unknown>,
}

let useMyLabelersQuery = (options: option<options>) => {
  let excludeNonConfigurableLabelers =
    options->Option.flatMap(options => options.excludeNonConfigurableLabelers)->Option.getOr(false)
  let prefs = PreferenceQueries.usePreferencesQuery()
  let userDids = switch ReactQuery.fullDataObserved(prefs) {
  | Nullable.Value(data) => data.moderationPrefs.labelers->Array.map(labeler => labeler.did)
  | _ => []
  }
  let dids =
    Client.appLabelers->Array.concat(userDids)->Set.fromArray->Set.asIterable->Array.fromIterable
  let dids = excludeNonConfigurableLabelers
    ? dids->Array.filter(did => !ModerationAuthorities.isNonConfigurableModerationAuthority(did))
    : dids
  let labelers = Labeler.useLabelersDetailedInfoQuery({dids: dids})
  let isLoading = ReactQuery.fullLoadingObserved(prefs) || ReactQuery.fullLoadingObserved(labelers)
  let prefsError = ReactQuery.fullNullableReasonObserved(prefs)
  let error = JsValue.isTruthy(prefsError)
    ? prefsError
    : ReactQuery.fullNullableReasonObserved(labelers)
  React.useMemo3((): labelersQuery => {
    isLoading,
    error,
    data: ReactQuery.fullDataObserved(labelers),
    refetch: ReactQuery.fullRefetchObserved(labelers),
  }, (labelers, isLoading, error))
}

type definitions = {
  labelDefs: dict<array<SdkModerationTypes.interpretedLabelDefinition>>,
  labelers: array<Profile.labeler>,
}

let useLabelDefinitionsQuery = () => {
  let labelers = useMyLabelersQuery(None)
  React.useMemo1((): definitions => {
    labelDefs: labelers.data
    ->Nullable.getOr([])
    ->Array.map(labeler => (
      Profile.did(Profile.labelerCreator(labeler)),
      SdkModeration.interpretLabelValueDefinitions(labeler),
    ))
    ->JsObject.fromEntries,
    labelers: labelers.data->Nullable.getOr([]),
  }, [labelers])
}
