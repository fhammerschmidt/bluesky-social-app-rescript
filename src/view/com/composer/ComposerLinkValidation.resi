@module("#/lib/api/resolve") @instanceOf("EmbeddingDisabledError")
type embeddingDisabledError = private JsError.t

type resolved = ResolveLink.resolvedLink
let isEmbeddingDisabled: JsPromise.reason => bool

let useQuoteValidation: (
  option<string>,
  Nullable.t<resolved>,
  Nullable.t<JsPromise.reason>,
  ComposerDraftTypes.thread,
  ComposerDraftTypes.action => unit,
) => unit

type queryResult = ReactQuery.observedQueryResult<resolved>
let hasUnavailableChatInvite: array<queryResult> => bool
let useDraftSaveError: unit => unknown => string
let reportDraftSaved: (ComposerClose.analytics, array<ComposerDraftTypes.post>, bool) => unit

let validatePublishPolls: (
  array<ComposerDraftTypes.post>,
  ComposerDraftTypes.action => unit,
  (float => float) => unit,
) => bool

let forEachShareableInvite: (array<queryResult>, string => unit) => unit
