type errorReason = JsPromise.reason
let hasPendingVideo: array<ComposerDraftTypes.post> => bool
let publishedTopicValues: array<ComposerDraftTypes.post> => array<string>
let reportPublishedVideos: array<ComposerDraftTypes.post> => unit

let publishErrorMessage: (errorReason, array<ComposerDraftTypes.post>, Lingui.i18n) => string

let reportPublishMetrics: (
  ComposerClose.analytics,
  option<string>,
  array<ComposerDraftTypes.post>,
  option<ComposerDraftTypes.postRef>,
  array<string>,
  array<ComposerLinkValidation.queryResult>,
) => unit

type cleanup = DraftQueries.cleanupInput
type languagePrefs = LanguagePreferences.api

let finishPublishing: (
  ComposerClose.analytics,
  option<string>,
  option<ComposerDraftTypes.postRef>,
  ComposerDraftTypes.state,
  Nullable.t<string>,
  cleanup => unit,
  languagePrefs,
  array<string>,
) => unit
