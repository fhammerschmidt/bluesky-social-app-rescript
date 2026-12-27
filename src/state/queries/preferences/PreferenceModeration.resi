type options = {excludeNonConfigurableLabelers?: bool}

type labelersQuery = {
  isLoading: bool,
  error: Nullable.t<JsPromise.reason>,
  data: Nullable.t<array<ProfileModeration.labeler>>,
  refetch: unit => promise<unknown>,
}

type definitions = {
  labelDefs: dict<array<SdkModerationTypes.interpretedLabelDefinition>>,
  labelers: array<ProfileModeration.labeler>,
}

let useMyLabelersQuery: option<options> => labelersQuery
let useLabelDefinitionsQuery: unit => definitions
