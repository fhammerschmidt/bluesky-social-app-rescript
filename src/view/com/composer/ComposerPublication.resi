type errorReason = Bindings.JsPromise.reason
let hasPendingVideo: array<ComposerDraftTypes.post> => bool
let publishedTopicValues: array<ComposerDraftTypes.post> => array<string>
let reportPublishedVideos: array<ComposerDraftTypes.post> => unit

let publishErrorMessage: (
  errorReason,
  array<ComposerDraftTypes.post>,
  Bindings.Lingui.i18n,
) => string

let reportPublishMetrics: (
  ComposerClose.analytics,
  option<string>,
  array<ComposerDraftTypes.post>,
  option<unknown>,
  array<string>,
  array<ComposerLinkValidation.queryResult>,
) => unit

type cleanup = {draftId: string, originalLocalRefs: Set.t<string>}
type languagePrefs

let finishPublishing: (
  ComposerClose.analytics,
  option<string>,
  option<unknown>,
  ComposerDraftTypes.state,
  Nullable.t<string>,
  cleanup => unknown,
  languagePrefs,
  array<string>,
) => unit
